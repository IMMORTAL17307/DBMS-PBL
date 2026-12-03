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
            THEN t.amount ELSE 0.00
        END
    ), 0.00) AS spent_amount,
    b.target_amount - COALESCE(SUM(
        CASE
            WHEN t.is_deleted = 0
             AND t.entry_type = 'Debit'
             AND t.linked_transfer_id IS NULL
             AND c.category_type <> 'Transfer'
             AND t.transaction_date BETWEEN b.period_start AND b.period_end
            THEN t.amount ELSE 0.00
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
                    THEN t.amount ELSE 0.00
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
