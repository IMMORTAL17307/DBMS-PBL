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
    PRIMARY KEY (user_id)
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
    PRIMARY KEY (account_id)
) ENGINE=InnoDB;

CREATE TABLE categories (
    category_id   INT          NOT NULL AUTO_INCREMENT,
    category_name VARCHAR(60)  NOT NULL,
    category_type ENUM('Income', 'Expense', 'Transfer') NOT NULL,
    description   VARCHAR(255) NULL,
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (category_id)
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
    PRIMARY KEY (transaction_id)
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
    PRIMARY KEY (budget_id)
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
    PRIMARY KEY (goal_id)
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
    PRIMARY KEY (recurrence_id)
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
    PRIMARY KEY (audit_id)
) ENGINE=InnoDB;
