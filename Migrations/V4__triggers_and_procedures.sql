DELIMITER $$

CREATE TRIGGER trg_transactions_before_update
BEFORE UPDATE ON transactions
FOR EACH ROW
BEGIN
    IF COALESCE(@allow_tx_system_mutation, 0) <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Direct UPDATE on transactions is prohibited; use sp_correct_transaction().';
    END IF;
END$$

CREATE TRIGGER trg_transactions_before_delete
BEFORE DELETE ON transactions
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Direct DELETE on transactions is prohibited; use sp_correct_transaction().';
END$$

CREATE TRIGGER trg_recurrences_before_insert
BEFORE INSERT ON recurrences
FOR EACH ROW
BEGIN
    IF NEW.next_due_date <= CURRENT_DATE THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'next_due_date must be strictly in the future relative to CURRENT_DATE.';
    END IF;
END$$

CREATE PROCEDURE sp_create_transfer(
    IN p_from_account_id  INT,
    IN p_to_account_id    INT,
    IN p_transfer_cat_id  INT,
    IN p_amount           DECIMAL(12,2),
    IN p_tx_date          DATE,
    IN p_description      VARCHAR(255)
)
BEGIN
    DECLARE v_from_user INT;
    DECLARE v_to_user   INT;
    DECLARE v_cat_type  VARCHAR(20);
    DECLARE v_debit_id  BIGINT;
    DECLARE v_credit_id BIGINT;
    DECLARE v_first_id  INT;
    DECLARE v_second_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @allow_tx_system_mutation = 0;
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transfer amount must be strictly positive.';
    END IF;
    IF p_from_account_id = p_to_account_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Source and destination accounts must differ.';
    END IF;

    SELECT category_type INTO v_cat_type FROM categories WHERE category_id = p_transfer_cat_id;
    IF v_cat_type IS NULL OR v_cat_type <> 'Transfer' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transfer must reference a Transfer category.';
    END IF;

    SET v_first_id  = LEAST(p_from_account_id, p_to_account_id);
    SET v_second_id = GREATEST(p_from_account_id, p_to_account_id);

    START TRANSACTION;

    SELECT user_id INTO v_from_user FROM accounts WHERE account_id = v_first_id FOR UPDATE;
    SELECT user_id INTO v_to_user   FROM accounts WHERE account_id = v_second_id FOR UPDATE;

    SELECT user_id INTO v_from_user FROM accounts WHERE account_id = p_from_account_id AND is_active = 1;
    SELECT user_id INTO v_to_user   FROM accounts WHERE account_id = p_to_account_id   AND is_active = 1;

    IF v_from_user IS NULL OR v_to_user IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Both accounts must exist and be active.';
    END IF;
    IF v_from_user <> v_to_user THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Internal transfers must belong to the same user.';
    END IF;

    INSERT INTO transactions (account_id, category_id, amount, entry_type, transaction_date, description)
    VALUES (p_from_account_id, p_transfer_cat_id, p_amount, 'Debit', p_tx_date, p_description);
    SET v_debit_id = LAST_INSERT_ID();

    INSERT INTO transactions (account_id, category_id, amount, entry_type, transaction_date, description, linked_transfer_id)
    VALUES (p_to_account_id, p_transfer_cat_id, p_amount, 'Credit', p_tx_date, p_description, v_debit_id);
    SET v_credit_id = LAST_INSERT_ID();

    SET @allow_tx_system_mutation = 1;
    UPDATE transactions SET linked_transfer_id = v_credit_id WHERE transaction_id = v_debit_id;
    SET @allow_tx_system_mutation = 0;

    COMMIT;
END$$

CREATE PROCEDURE sp_correct_transaction(
    IN p_old_transaction_id BIGINT,
    IN p_new_category_id    INT,
    IN p_new_amount         DECIMAL(12,2),
    IN p_new_entry_type     ENUM('Debit', 'Credit'),
    IN p_new_date           DATE,
    IN p_new_description    VARCHAR(255),
    IN p_reason             VARCHAR(255),
    IN p_changed_by_user_id INT
)
BEGIN
    DECLARE v_account_id INT;
    DECLARE v_old_cat    INT;
    DECLARE v_old_amt    DECIMAL(12,2);
    DECLARE v_old_type   VARCHAR(10);
    DECLARE v_old_date   DATE;
    DECLARE v_old_desc   VARCHAR(255);
    DECLARE v_old_del    TINYINT(1);
    DECLARE v_old_link   BIGINT;
    DECLARE v_new_tx_id  BIGINT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @allow_tx_system_mutation = 0;
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_reason IS NULL OR CHAR_LENGTH(TRIM(p_reason)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Audit correction reason is mandatory.';
    END IF;

    START TRANSACTION;

    SELECT account_id, category_id, amount, entry_type, transaction_date, description, is_deleted, linked_transfer_id
    INTO   v_account_id, v_old_cat, v_old_amt, v_old_type, v_old_date, v_old_desc, v_old_del, v_old_link
    FROM transactions WHERE transaction_id = p_old_transaction_id FOR UPDATE;

    IF v_account_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Target transaction not found.';
    END IF;
    IF v_old_del = 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transaction is already soft-deleted/reversed.';
    END IF;
    IF v_old_link IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Linked transfers must be reversed as a pair rather than single-entry corrected.';
    END IF;

    SET @allow_tx_system_mutation = 1;
    UPDATE transactions SET is_deleted = 1, deleted_at = NOW() WHERE transaction_id = p_old_transaction_id;
    SET @allow_tx_system_mutation = 0;

    INSERT INTO transactions (account_id, category_id, amount, entry_type, transaction_date, description)
    VALUES (v_account_id, p_new_category_id, p_new_amount, p_new_entry_type, p_new_date, p_new_description);
    SET v_new_tx_id = LAST_INSERT_ID();

    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, reason, changed_by_user_id)
    VALUES (
        'transactions', p_old_transaction_id, 'CORRECT',
        JSON_OBJECT('transaction_id', p_old_transaction_id, 'account_id', v_account_id, 'category_id', v_old_cat, 'amount', v_old_amt, 'entry_type', v_old_type, 'transaction_date', v_old_date, 'description', v_old_desc),
        JSON_OBJECT('replacement_transaction_id', v_new_tx_id, 'account_id', v_account_id, 'category_id', p_new_category_id, 'amount', p_new_amount, 'entry_type', p_new_entry_type, 'transaction_date', p_new_date, 'description', p_new_description),
        p_reason, p_changed_by_user_id
    );

    COMMIT;
END$$

CREATE PROCEDURE sp_post_recurrence(
    IN p_recurrence_id INT,
    IN p_post_date     DATE
)
BEGIN
    DECLARE v_account_id INT;
    DECLARE v_cat_id     INT;
    DECLARE v_title      VARCHAR(100);
    DECLARE v_amount     DECIMAL(12,2);
    DECLARE v_entry_type ENUM('Debit', 'Credit');
    DECLARE v_freq       ENUM('Weekly', 'Monthly', 'Quarterly', 'Yearly');
    DECLARE v_due_date   DATE;
    DECLARE v_active     TINYINT(1);
    DECLARE v_next_date  DATE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT account_id, category_id, title, amount, entry_type, frequency, next_due_date, is_active
    INTO   v_account_id, v_cat_id, v_title, v_amount, v_entry_type, v_freq, v_due_date, v_active
    FROM recurrences WHERE recurrence_id = p_recurrence_id FOR UPDATE;

    IF v_account_id IS NULL OR v_active = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Recurrence not found or inactive.';
    END IF;

    INSERT INTO transactions (account_id, category_id, amount, entry_type, transaction_date, description)
    VALUES (v_account_id, v_cat_id, v_amount, v_entry_type, p_post_date, CONCAT('Recurring: ', v_title));

    SET v_next_date = CASE v_freq
        WHEN 'Weekly'    THEN DATE_ADD(v_due_date, INTERVAL 7 DAY)
        WHEN 'Monthly'   THEN DATE_ADD(v_due_date, INTERVAL 1 MONTH)
        WHEN 'Quarterly' THEN DATE_ADD(v_due_date, INTERVAL 3 MONTH)
        WHEN 'Yearly'    THEN DATE_ADD(v_due_date, INTERVAL 1 YEAR)
    END;

    UPDATE recurrences SET next_due_date = v_next_date WHERE recurrence_id = p_recurrence_id;

    COMMIT;
END$$

DELIMITER ;
