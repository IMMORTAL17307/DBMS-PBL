CREATE INDEX idx_tx_account_date     ON transactions (account_id, transaction_date, is_deleted);
CREATE INDEX idx_tx_category_date    ON transactions (category_id, transaction_date, is_deleted);
CREATE INDEX idx_budgets_user_period ON budgets (user_id, period_start, period_end);
CREATE INDEX idx_goals_user_status   ON goals (user_id, status);
CREATE INDEX idx_rec_due_active      ON recurrences (next_due_date, is_active);
CREATE INDEX idx_audit_table_record  ON audit_log (table_name, record_id);
CREATE INDEX idx_audit_changed_at    ON audit_log (changed_at);
