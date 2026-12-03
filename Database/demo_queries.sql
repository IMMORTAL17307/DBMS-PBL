SHOW FULL TABLES;

DESCRIBE transactions;

SELECT u.user_id, u.username, u.full_name, COUNT(a.account_id) AS account_count
FROM users AS u
LEFT JOIN accounts AS a ON a.user_id = u.user_id AND a.is_active = 1
GROUP BY u.user_id, u.username, u.full_name;

SELECT username, account_name, account_type, opening_balance, total_credits, total_debits, current_balance
FROM view_account_balances
ORDER BY username, account_id;

SELECT user_id, username, SUM(current_balance) AS total_net_worth
FROM view_account_balances
GROUP BY user_id, username;

SELECT username, category_name, period_start, period_end, target_amount, spent_amount, remaining_amount, utilization_pct
FROM view_budget_utilization
ORDER BY utilization_pct DESC;

SELECT username, category_name, target_amount, spent_amount, utilization_pct
FROM view_budget_utilization
WHERE utilization_pct >= 80.00
ORDER BY utilization_pct DESC;

SELECT user_id, cashflow_month, total_income, total_expense, net_savings
FROM view_monthly_cashflow
ORDER BY user_id, cashflow_month;

SELECT
    d.transaction_id AS debit_tx_id,
    a_src.account_name AS source_account,
    c.transaction_id AS credit_tx_id,
    a_dst.account_name AS destination_account,
    d.amount,
    d.transaction_date,
    d.description
FROM transactions AS d
JOIN transactions AS c ON d.linked_transfer_id = c.transaction_id
JOIN accounts AS a_src ON a_src.account_id = d.account_id
JOIN accounts AS a_dst ON a_dst.account_id = c.account_id
WHERE d.entry_type = 'Debit' AND d.is_deleted = 0 AND c.is_deleted = 0;

SELECT
    t.transaction_id,
    a.account_name,
    t.transaction_date,
    t.entry_type,
    t.amount,
    a.opening_balance + SUM(
        CASE WHEN t.entry_type = 'Credit' THEN t.amount ELSE -t.amount END
    ) OVER (PARTITION BY t.account_id ORDER BY t.transaction_date, t.transaction_id) AS running_balance
FROM transactions AS t
JOIN accounts AS a ON a.account_id = t.account_id
WHERE t.is_deleted = 0
ORDER BY t.account_id, t.transaction_date, t.transaction_id;

SELECT
    user_id,
    cashflow_month,
    total_expense,
    LAG(total_expense) OVER (PARTITION BY user_id ORDER BY cashflow_month) AS prev_month_expense,
    total_expense - LAG(total_expense) OVER (PARTITION BY user_id ORDER BY cashflow_month) AS mom_expense_delta
FROM view_monthly_cashflow;

SELECT
    a.user_id,
    c.category_name,
    SUM(t.amount) AS total_spent,
    DENSE_RANK() OVER (PARTITION BY a.user_id ORDER BY SUM(t.amount) DESC) AS spend_rank
FROM transactions AS t
JOIN accounts AS a ON a.account_id = t.account_id
JOIN categories AS c ON c.category_id = t.category_id
WHERE t.is_deleted = 0 AND t.entry_type = 'Debit' AND c.category_type = 'Expense'
GROUP BY a.user_id, c.category_name;

SELECT recurrence_id, account_name, category_name, title, amount, frequency, next_due_date, days_until_due
FROM view_upcoming_recurrences
WHERE days_until_due <= 30
ORDER BY next_due_date ASC;

SELECT username, goal_name, target_amount, current_saved, amount_remaining, completion_pct, target_date, days_remaining, status
FROM view_goal_progress
ORDER BY completion_pct DESC;

SELECT
    al.audit_id,
    al.table_name,
    al.record_id,
    al.action_type,
    al.reason,
    u.username AS changed_by,
    al.old_values,
    al.new_values,
    al.changed_at
FROM audit_log AS al
LEFT JOIN users AS u ON u.user_id = al.changed_by_user_id
ORDER BY al.changed_at DESC;

SELECT
    (SELECT COUNT(*) FROM accounts WHERE user_id = 1 AND is_active = 1) AS active_accounts,
    (SELECT SUM(current_balance) FROM view_account_balances WHERE user_id = 1) AS net_worth,
    (SELECT COUNT(*) FROM budgets WHERE user_id = 1) AS active_budgets,
    (SELECT COUNT(*) FROM goals WHERE user_id = 1 AND status = 'Active') AS active_goals,
    (SELECT COUNT(*) FROM audit_log WHERE changed_by_user_id = 1) AS logged_corrections;
