ALTER TABLE users
    ADD CONSTRAINT uq_users_username UNIQUE (username),
    ADD CONSTRAINT uq_users_email UNIQUE (email);

ALTER TABLE accounts
    ADD CONSTRAINT uq_user_account_name UNIQUE (user_id, account_name),
    ADD CONSTRAINT fk_accounts_user FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT chk_accounts_is_active CHECK (is_active IN (0, 1));

ALTER TABLE categories
    ADD CONSTRAINT uq_category_name_type UNIQUE (category_name, category_type);

ALTER TABLE transactions
    ADD CONSTRAINT uq_linked_transfer UNIQUE (linked_transfer_id),
    ADD CONSTRAINT fk_tx_account FOREIGN KEY (account_id) REFERENCES accounts (account_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_tx_category FOREIGN KEY (category_id) REFERENCES categories (category_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_tx_linked_transfer FOREIGN KEY (linked_transfer_id) REFERENCES transactions (transaction_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT chk_tx_amount_pos CHECK (amount > 0),
    ADD CONSTRAINT chk_tx_is_deleted CHECK (is_deleted IN (0, 1));

ALTER TABLE budgets
    ADD CONSTRAINT uq_user_cat_period UNIQUE (user_id, category_id, period_start, period_end),
    ADD CONSTRAINT fk_budgets_user FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT fk_budgets_category FOREIGN KEY (category_id) REFERENCES categories (category_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT chk_budget_target_nonneg CHECK (target_amount >= 0),
    ADD CONSTRAINT chk_budget_period CHECK (period_end > period_start);

ALTER TABLE goals
    ADD CONSTRAINT fk_goals_user FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT chk_goal_target_pos CHECK (target_amount > 0),
    ADD CONSTRAINT chk_goal_saved_nonneg CHECK (current_saved >= 0),
    ADD CONSTRAINT chk_goal_dates CHECK (target_date > created_date);

ALTER TABLE recurrences
    ADD CONSTRAINT fk_rec_account FOREIGN KEY (account_id) REFERENCES accounts (account_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_rec_category FOREIGN KEY (category_id) REFERENCES categories (category_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT chk_rec_amount_pos CHECK (amount > 0),
    ADD CONSTRAINT chk_rec_is_active CHECK (is_active IN (0, 1));

ALTER TABLE audit_log
    ADD CONSTRAINT fk_audit_user FOREIGN KEY (changed_by_user_id) REFERENCES users (user_id) ON DELETE SET NULL ON UPDATE CASCADE;
