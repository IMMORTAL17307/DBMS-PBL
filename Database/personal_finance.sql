CREATE TABLE users (
    user_id       INT          NOT NULL AUTO_INCREMENT,
    username      VARCHAR(50)  NOT NULL,
    email         VARCHAR(120) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name     VARCHAR(100) NOT NULL,
    currency_code CHAR(3)      NOT NULL DEFAULT 'INR',
    status        ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active',
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_users_username (username),
    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB;

CREATE TABLE accounts (
    account_id      INT           NOT NULL AUTO_INCREMENT,
    user_id         INT           NOT NULL,
    account_name    VARCHAR(80)   NOT NULL,
    account_type    ENUM('Bank', 'Credit', 'Cash') NOT NULL,
    opening_balance DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    is_active       TINYINT(1)    NOT NULL DEFAULT 1,
    created_at      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (account_id),
    UNIQUE KEY uq_user_account_name (user_id, account_name),
    CONSTRAINT fk_accounts_user
        FOREIGN KEY (user_id) REFERENCES users (user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_accounts_is_active CHECK (is_active IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE categories (
    category_id   INT          NOT NULL AUTO_INCREMENT,
    category_name VARCHAR(60)  NOT NULL,
    category_type ENUM('Income', 'Expense', 'Transfer') NOT NULL,
    description   VARCHAR(255) NULL,
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (category_id),
    UNIQUE KEY uq_category_name_type (category_name, category_type)
) ENGINE=InnoDB;

CREATE TABLE transactions (
    transaction_id     BIGINT        NOT NULL AUTO_INCREMENT,
    account_id         INT           NOT NULL,
    category_id        INT           NOT NULL,
    amount             DECIMAL(12,2) NOT NULL,
    entry_type         ENUM('Debit', 'Credit') NOT NULL,
    transaction_date   DATE          NOT NULL,
    description        VARCHAR(255)  NULL,
    linked_transfer_id BIGINT        NULL,
    is_deleted         TINYINT(1)    NOT NULL DEFAULT 0,
    deleted_at         DATETIME      NULL,
    created_at         TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (transaction_id),
    UNIQUE KEY uq_linked_transfer (linked_transfer_id),
    KEY idx_tx_account_date (account_id, transaction_date, is_deleted),
    KEY idx_tx_category_date (category_id, transaction_date, is_deleted),
    CONSTRAINT fk_tx_account
        FOREIGN KEY (account_id) REFERENCES accounts (account_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_tx_category
        FOREIGN KEY (category_id) REFERENCES categories (category_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_tx_linked_transfer
        FOREIGN KEY (linked_transfer_id) REFERENCES transactions (transaction_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_tx_amount_pos CHECK (amount > 0),
    CONSTRAINT chk_tx_is_deleted CHECK (is_deleted IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE budgets (
    budget_id     INT           NOT NULL AUTO_INCREMENT,
    user_id       INT           NOT NULL,
    category_id   INT           NOT NULL,
    period_start  DATE          NOT NULL,
    period_end    DATE          NOT NULL,
    target_amount DECIMAL(12,2) NOT NULL,
    created_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (budget_id),
    UNIQUE KEY uq_user_cat_period (user_id, category_id, period_start, period_end),
    KEY idx_budgets_user_period (user_id, period_start, period_end),
    CONSTRAINT fk_budgets_user
        FOREIGN KEY (user_id) REFERENCES users (user_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_budgets_category
        FOREIGN KEY (category_id) REFERENCES categories (category_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_budget_target_nonneg CHECK (target_amount >= 0),
    CONSTRAINT chk_budget_period CHECK (period_end > period_start)
) ENGINE=InnoDB;

CREATE TABLE goals (
    goal_id       INT           NOT NULL AUTO_INCREMENT,
    user_id       INT           NOT NULL,
    goal_name     VARCHAR(100)  NOT NULL,
    target_amount DECIMAL(12,2) NOT NULL,
    current_saved DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    created_date  DATE          NOT NULL,
    target_date   DATE          NOT NULL,
    status        ENUM('Active', 'Achieved', 'Cancelled') NOT NULL DEFAULT 'Active',
    created_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (goal_id),
    KEY idx_goals_user_status (user_id, status),
    CONSTRAINT fk_goals_user
        FOREIGN KEY (user_id) REFERENCES users (user_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_goal_target_pos CHECK (target_amount > 0),
    CONSTRAINT chk_goal_saved_nonneg CHECK (current_saved >= 0),
    CONSTRAINT chk_goal_dates CHECK (target_date > created_date)
) ENGINE=InnoDB;

CREATE TABLE recurrences (
    recurrence_id INT           NOT NULL AUTO_INCREMENT,
    account_id    INT           NOT NULL,
    category_id   INT           NOT NULL,
    title         VARCHAR(100)  NOT NULL,
    amount        DECIMAL(12,2) NOT NULL,
    entry_type    ENUM('Debit', 'Credit') NOT NULL DEFAULT 'Debit',
    frequency     ENUM('Weekly', 'Monthly', 'Quarterly', 'Yearly') NOT NULL,
    next_due_date DATE          NOT NULL,
    is_active     TINYINT(1)    NOT NULL DEFAULT 1,
    created_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (recurrence_id),
    KEY idx_rec_due_active (next_due_date, is_active),
    CONSTRAINT fk_rec_account
        FOREIGN KEY (account_id) REFERENCES accounts (account_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_rec_category
        FOREIGN KEY (category_id) REFERENCES categories (category_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_rec_amount_pos CHECK (amount > 0),
    CONSTRAINT chk_rec_is_active CHECK (is_active IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE audit_log (
    audit_id           BIGINT       NOT NULL AUTO_INCREMENT,
    table_name         VARCHAR(64)  NOT NULL,
    record_id          BIGINT       NOT NULL,
    action_type        ENUM('INSERT', 'CORRECT', 'SOFT_DELETE', 'REVERSE') NOT NULL,
    old_values         JSON         NULL,
    new_values         JSON         NULL,
    reason             VARCHAR(255) NOT NULL,
    changed_by_user_id INT          NULL,
    changed_at         TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (audit_id),
    KEY idx_audit_table_record (table_name, record_id),
    KEY idx_audit_changed_at (changed_at),
    CONSTRAINT fk_audit_user
        FOREIGN KEY (changed_by_user_id) REFERENCES users (user_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE VIEW view_account_balances AS
SELECT
    a.account_id,
    a.user_id,
    u.username,
    a.account_name,
    a.account_type,
    a.opening_balance,
    COALESCE(SUM(CASE WHEN t.is_deleted = 0 AND t.entry_type = 'Credit' THEN t.amount ELSE 0 END), 0.00) AS total_credits,
    COALESCE(SUM(CASE WHEN t.is_deleted = 0 AND t.entry_type = 'Debit'  THEN t.amount ELSE 0 END), 0.00) AS total_debits,
    a.opening_balance
      + COALESCE(SUM(CASE WHEN t.is_deleted = 0 AND t.entry_type = 'Credit' THEN t.amount ELSE 0 END), 0.00)
      - COALESCE(SUM(CASE WHEN t.is_deleted = 0 AND t.entry_type = 'Debit'  THEN t.amount ELSE 0 END), 0.00) AS current_balance
FROM accounts AS a
JOIN users AS u ON u.user_id = a.user_id
LEFT JOIN transactions AS t ON t.account_id = a.account_id
GROUP BY a.account_id, a.user_id, u.username, a.account_name, a.account_type, a.opening_balance;

CREATE VIEW view_budget_utilization AS
SELECT
    b.budget_id,
    b.user_id,
    u.username,
    b.category_id,
    c.category_name,
    b.period_start,
    b.period_end,
    b.target_amount,
    COALESCE(SUM(
        CASE
            WHEN t.is_deleted = 0
             AND t.entry_type = 'Debit'
             AND t.linked_transfer_id IS NULL
             AND c.category_type <> 'Transfer'
             AND t.transaction_date BETWEEN b.period_start AND b.period_end
            THEN t.amount
            ELSE 0.00
        END
    ), 0.00) AS spent_amount,
    b.target_amount - COALESCE(SUM(
        CASE
            WHEN t.is_deleted = 0
             AND t.entry_type = 'Debit'
             AND t.linked_transfer_id IS NULL
             AND c.category_type <> 'Transfer'
             AND t.transaction_date BETWEEN b.period_start AND b.period_end
            THEN t.amount
            ELSE 0.00
        END
    ), 0.00) AS remaining_amount,
    CASE
        WHEN b.target_amount = 0 THEN 0.00
        ELSE ROUND(
            (COALESCE(SUM(
                CASE
                    WHEN t.is_deleted = 0
                     AND t.entry_type = 'Debit'
                     AND t.linked_transfer_id IS NULL
                     AND c.category_type <> 'Transfer'
                     AND t.transaction_date BETWEEN b.period_start AND b.period_end
                    THEN t.amount
                    ELSE 0.00
                END
            ), 0.00) / b.target_amount) * 100, 2)
    END AS utilization_pct
FROM budgets AS b
JOIN users AS u ON u.user_id = b.user_id
JOIN categories AS c ON c.category_id = b.category_id
LEFT JOIN accounts AS a ON a.user_id = b.user_id
LEFT JOIN transactions AS t ON t.account_id = a.account_id AND t.category_id = b.category_id
GROUP BY b.budget_id, b.user_id, u.username, b.category_id, c.category_name, b.period_start, b.period_end, b.target_amount;

CREATE VIEW view_monthly_cashflow AS
SELECT
    a.user_id,
    DATE_FORMAT(t.transaction_date, '%Y-%m') AS cashflow_month,
    COALESCE(SUM(CASE WHEN t.entry_type = 'Credit' AND t.linked_transfer_id IS NULL AND c.category_type = 'Income'  THEN t.amount ELSE 0 END), 0.00) AS total_income,
    COALESCE(SUM(CASE WHEN t.entry_type = 'Debit'  AND t.linked_transfer_id IS NULL AND c.category_type = 'Expense' THEN t.amount ELSE 0 END), 0.00) AS total_expense,
    COALESCE(SUM(CASE WHEN t.entry_type = 'Credit' AND t.linked_transfer_id IS NULL AND c.category_type = 'Income'  THEN t.amount ELSE 0 END), 0.00)
      - COALESCE(SUM(CASE WHEN t.entry_type = 'Debit' AND t.linked_transfer_id IS NULL AND c.category_type = 'Expense' THEN t.amount ELSE 0 END), 0.00) AS net_savings
FROM transactions AS t
JOIN accounts AS a ON a.account_id = t.account_id
JOIN categories AS c ON c.category_id = t.category_id
WHERE t.is_deleted = 0
GROUP BY a.user_id, DATE_FORMAT(t.transaction_date, '%Y-%m');

CREATE VIEW view_upcoming_recurrences AS
SELECT
    r.recurrence_id,
    a.user_id,
    a.account_name,
    c.category_name,
    r.title,
    r.amount,
    r.entry_type,
    r.frequency,
    r.next_due_date,
    DATEDIFF(r.next_due_date, CURRENT_DATE) AS days_until_due
FROM recurrences AS r
JOIN accounts AS a ON a.account_id = r.account_id
JOIN categories AS c ON c.category_id = r.category_id
WHERE r.is_active = 1;

CREATE VIEW view_goal_progress AS
SELECT
    g.goal_id,
    g.user_id,
    u.username,
    g.goal_name,
    g.target_amount,
    g.current_saved,
    (g.target_amount - g.current_saved) AS amount_remaining,
    ROUND((g.current_saved / g.target_amount) * 100, 2) AS completion_pct,
    g.created_date,
    g.target_date,
    DATEDIFF(g.target_date, CURRENT_DATE) AS days_remaining,
    g.status
FROM goals AS g
JOIN users AS u ON u.user_id = g.user_id;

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

    SELECT category_type INTO v_cat_type
    FROM categories WHERE category_id = p_transfer_cat_id;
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
    UPDATE transactions
    SET linked_transfer_id = v_credit_id
    WHERE transaction_id = v_debit_id;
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
    FROM transactions
    WHERE transaction_id = p_old_transaction_id
    FOR UPDATE;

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
    UPDATE transactions
    SET is_deleted = 1,
        deleted_at = NOW()
    WHERE transaction_id = p_old_transaction_id;
    SET @allow_tx_system_mutation = 0;

    INSERT INTO transactions (account_id, category_id, amount, entry_type, transaction_date, description)
    VALUES (v_account_id, p_new_category_id, p_new_amount, p_new_entry_type, p_new_date, p_new_description);
    SET v_new_tx_id = LAST_INSERT_ID();

    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, reason, changed_by_user_id)
    VALUES (
        'transactions',
        p_old_transaction_id,
        'CORRECT',
        JSON_OBJECT(
            'transaction_id', p_old_transaction_id,
            'account_id', v_account_id,
            'category_id', v_old_cat,
            'amount', v_old_amt,
            'entry_type', v_old_type,
            'transaction_date', v_old_date,
            'description', v_old_desc
        ),
        JSON_OBJECT(
            'replacement_transaction_id', v_new_tx_id,
            'account_id', v_account_id,
            'category_id', p_new_category_id,
            'amount', p_new_amount,
            'entry_type', p_new_entry_type,
            'transaction_date', p_new_date,
            'description', p_new_description
        ),
        p_reason,
        p_changed_by_user_id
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
    FROM recurrences
    WHERE recurrence_id = p_recurrence_id
    FOR UPDATE;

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

    UPDATE recurrences
    SET next_due_date = v_next_date
    WHERE recurrence_id = p_recurrence_id;

    COMMIT;
END$$

DELIMITER ;
