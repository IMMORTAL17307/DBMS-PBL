DELIMITER $$

CREATE PROCEDURE sp_run_sql_unit_tests()
BEGIN
    DECLARE v_failed INT DEFAULT 0;
    DECLARE v_msg    VARCHAR(255);
    DECLARE v_cnt    INT;
    DECLARE v_bal1   DECIMAL(12,2);
    DECLARE v_bal2   DECIMAL(12,2);

    CREATE TEMPORARY TABLE IF NOT EXISTS test_results (
        test_id   VARCHAR(10),
        rule_ref  VARCHAR(20),
        test_name VARCHAR(100),
        outcome   ENUM('PASS', 'FAIL'),
        details   VARCHAR(255)
    );
    TRUNCATE TABLE test_results;

    BEGIN
        DECLARE CONTINUE HANDLER FOR 1062 SET v_failed = 0;
        SET v_failed = 1;
        INSERT INTO accounts (user_id, account_name, account_type, opening_balance)
        VALUES (1, 'HDFC Salary Account', 'Bank', 0.00);
        IF v_failed = 1 THEN
            INSERT INTO test_results VALUES ('T01', 'Rule 1', 'Reject duplicate account name per user', 'FAIL', 'Duplicate insert succeeded unexpectedly');
        ELSE
            INSERT INTO test_results VALUES ('T01', 'Rule 1', 'Reject duplicate account name per user', 'PASS', 'Duplicate key uq_user_account_name rejected');
        END IF;
    END;

    BEGIN
        DECLARE CONTINUE HANDLER FOR 1452 SET v_failed = 0;
        SET v_failed = 1;
        INSERT INTO transactions (account_id, category_id, amount, entry_type, transaction_date)
        VALUES (1, 99999, 100.00, 'Debit', '2026-11-20');
        IF v_failed = 1 THEN
            INSERT INTO test_results VALUES ('T02', 'Rule 2', 'Reject orphan category foreign key', 'FAIL', 'Invalid FK insert succeeded');
        ELSE
            INSERT INTO test_results VALUES ('T02', 'Rule 2', 'Reject orphan category foreign key', 'PASS', 'FK fk_tx_category rejected missing parent');
        END IF;
    END;

    BEGIN
        DECLARE CONTINUE HANDLER FOR 3819 SET v_failed = 0;
        SET v_failed = 1;
        INSERT INTO transactions (account_id, category_id, amount, entry_type, transaction_date)
        VALUES (1, 3, -50.00, 'Debit', '2026-11-20');
        IF v_failed = 1 THEN
            INSERT INTO test_results VALUES ('T03', 'Rule 3', 'Reject non-positive transaction amount', 'FAIL', 'Negative amount inserted');
        ELSE
            INSERT INTO test_results VALUES ('T03', 'Rule 3', 'Reject non-positive transaction amount', 'PASS', 'CHECK chk_tx_amount_pos rejected -50.00');
        END IF;
    END;

    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' SET v_failed = 0;
        SET v_failed = 1;
        CALL sp_create_transfer(1, 1, 10, 500.00, '2026-11-20', 'Self transfer test');
        IF v_failed = 1 THEN
            INSERT INTO test_results VALUES ('T04', 'Rule 4', 'Reject same-account transfer', 'FAIL', 'Self transfer succeeded');
        ELSE
            INSERT INTO test_results VALUES ('T04', 'Rule 4', 'Reject same-account transfer', 'PASS', 'sp_create_transfer blocked identical accounts');
        END IF;
    END;

    SELECT SUM(current_balance) INTO v_bal1 FROM view_account_balances WHERE user_id = 1;
    CALL sp_create_transfer(1, 2, 10, 2500.00, '2026-11-20', 'Unit test balanced transfer');
    SELECT SUM(current_balance) INTO v_bal2 FROM view_account_balances WHERE user_id = 1;
    IF v_bal1 = v_bal2 THEN
        INSERT INTO test_results VALUES ('T05', 'Rule 4/5', 'Transfer preserves combined user balance', 'PASS', 'Net balance unchanged across transfer');
    ELSE
        INSERT INTO test_results VALUES ('T05', 'Rule 4/5', 'Transfer preserves combined user balance', 'FAIL', 'Net balance drifted after transfer');
    END IF;

    BEGIN
        DECLARE CONTINUE HANDLER FOR 3819 SET v_failed = 0;
        SET v_failed = 1;
        INSERT INTO budgets (user_id, category_id, period_start, period_end, target_amount)
        VALUES (1, 5, '2026-12-31', '2026-12-01', 1000.00);
        IF v_failed = 1 THEN
            INSERT INTO test_results VALUES ('T06', 'Rule 6', 'Reject inverted budget period dates', 'FAIL', 'Invalid period inserted');
        ELSE
            INSERT INTO test_results VALUES ('T06', 'Rule 6', 'Reject inverted budget period dates', 'PASS', 'CHECK chk_budget_period rejected period_end <= period_start');
        END IF;
    END;

    SELECT COALESCE(SUM(spent_amount), 0) INTO v_cnt FROM view_budget_utilization WHERE category_name = 'Internal Transfer';
    IF v_cnt = 0 THEN
        INSERT INTO test_results VALUES ('T07', 'Rule 7', 'Exclude transfers from budget utilization', 'PASS', 'No transfer rows counted as budget spending');
    ELSE
        INSERT INTO test_results VALUES ('T07', 'Rule 7', 'Exclude transfers from budget utilization', 'FAIL', 'Transfer counted in budget usage');
    END IF;

    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' SET v_failed = 0;
        SET v_failed = 1;
        INSERT INTO recurrences (account_id, category_id, title, amount, entry_type, frequency, next_due_date)
        VALUES (1, 5, 'Past Bill', 500.00, 'Debit', 'Monthly', CURRENT_DATE);
        IF v_failed = 1 THEN
            INSERT INTO test_results VALUES ('T08', 'Rule 8', 'Reject non-future recurrence next_due_date', 'FAIL', 'Past/today due date inserted');
        ELSE
            INSERT INTO test_results VALUES ('T08', 'Rule 8', 'Reject non-future recurrence next_due_date', 'PASS', 'trg_recurrences_before_insert rejected non-future date');
        END IF;
    END;

    BEGIN
        DECLARE CONTINUE HANDLER FOR 3819 SET v_failed = 0;
        SET v_failed = 1;
        INSERT INTO goals (user_id, goal_name, target_amount, created_date, target_date)
        VALUES (1, 'Invalid Goal', 10000.00, '2026-11-29', '2026-11-29');
        IF v_failed = 1 THEN
            INSERT INTO test_results VALUES ('T09', 'Rule 9', 'Reject goal target_date <= created_date', 'FAIL', 'Invalid goal date inserted');
        ELSE
            INSERT INTO test_results VALUES ('T09', 'Rule 9', 'Reject goal target_date <= created_date', 'PASS', 'CHECK chk_goal_dates rejected non-future target_date');
        END IF;
    END;

    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' SET v_failed = 0;
        SET v_failed = 1;
        DELETE FROM transactions WHERE transaction_id = 1;
        IF v_failed = 1 THEN
            INSERT INTO test_results VALUES ('T10', 'Rule 10', 'Block silent DELETE on transactions', 'FAIL', 'Direct DELETE succeeded');
        ELSE
            INSERT INTO test_results VALUES ('T10', 'Rule 10', 'Block silent DELETE on transactions', 'PASS', 'trg_transactions_before_delete blocked DELETE');
        END IF;
    END;

    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' SET v_failed = 0;
        SET v_failed = 1;
        UPDATE transactions SET amount = 1.00 WHERE transaction_id = 1;
        IF v_failed = 1 THEN
            INSERT INTO test_results VALUES ('T11', 'Rule 10', 'Block silent UPDATE on transactions', 'FAIL', 'Direct UPDATE succeeded');
        ELSE
            INSERT INTO test_results VALUES ('T11', 'Rule 10', 'Block silent UPDATE on transactions', 'PASS', 'trg_transactions_before_update blocked UPDATE');
        END IF;
    END;

    SELECT * FROM test_results;
END$$

DELIMITER ;

CALL sp_run_sql_unit_tests();
