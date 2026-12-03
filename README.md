# Personal Finance & Budgeting System (CSL0311)

Relational database design and MySQL 8.0+ implementation for the **Database Management Systems (CSL0311)** Problem-Based Learning (PBL) project at **ITM University, Gwalior** (Department of CSA).

- **Faculty Guide:** Mr. Suraj Sharma, Assistant Professor, Dept. of CSA
- **Team Members:**
  - Ishant Khare (`BETN1AI25014`)
  - Ritik Goswami (`BETN1AI25005`)
  - Ayush Raj (`BETN1AI25013`)
- **Final PBL Report:** [`report/Personal_Finance_Budgeting_Report.pdf`](report/Personal_Finance_Budgeting_Report.pdf)

---

## Architecture & Database Inventory

| Component | Count | Source |
|---|---|---|
| Conceptual Entities | 7 | `Users`, `Accounts`, `Categories`, `Transactions`, `Budgets`, `Goals`, `Recurrences` |
| Physical Base Tables | 8 | 7 core tables + `audit_log` (`database/personal_finance.sql`) |
| Foreign Keys | 10 | Referential integrity across user, account, category, transfer, and audit links |
| Named `CHECK` Constraints | 10 | Positive amounts, valid date windows, boolean flags, non-negative budgets |
| SQL Views | 5 | `view_account_balances`, `view_budget_utilization`, `view_monthly_cashflow`, `view_upcoming_recurrences`, `view_goal_progress` |
| Triggers | 3 | Immutability guards (`BEFORE UPDATE` / `BEFORE DELETE` on `transactions`) + future due-date guard on `recurrences` |
| Stored Procedures | 3 | `sp_create_transfer`, `sp_correct_transaction`, `sp_post_recurrence` |
| Versioned Migrations | 5 | `migrations/V1__core_tables.sql` through `V5__indexes.sql` |
| Analytical Queries | 16 | `database/demo_queries.sql` (views, joins, `SUM() OVER`, `LAG()`, `DENSE_RANK()`) |
| SQL Unit Tests | 11 | `tests/run_tests.sql` (`T01`–`T11` covering Business Rules 1–10) |

---

## ER Diagrams

### Conceptual ER Model (7 Core Entities, Chen Notation)
![Conceptual ER Model](report/fig_3_1_chen_er.svg)

### Physical ER Model (`personal_finance_db`, 8 Base Tables)
![Physical ER Model](report/fig_3_2_physical_er.svg)

---

## Ten Mandatory Business Rules Enforced

1. **Unique User Account Names:** Composite `UNIQUE (user_id, account_name)` on `accounts`.
2. **Mandatory Transaction Context:** `NOT NULL` + `ON DELETE RESTRICT` FKs to `accounts` and `categories`.
3. **Positive Amounts & Separated Direction:** `CHECK (amount > 0)` and `entry_type ENUM('Debit', 'Credit')`.
4. **Balanced Double-Entry Transfers:** `sp_create_transfer` locks accounts in ascending ID order (`FOR UPDATE`), inserts paired debit/credit entries, and links them via `linked_transfer_id`.
5. **Derived Account Balances:** Computed dynamically via `view_account_balances` (never stored as mutable columns).
6. **Valid Budgets & Date Windows:** `CHECK (target_amount >= 0)` and `CHECK (period_end > period_start)`.
7. **Transfer-Excluded Budget Usage:** `view_budget_utilization` filters `is_deleted = 0`, `linked_transfer_id IS NULL`, and `category_type <> 'Transfer'`.
8. **Recurring Bill Schedules:** `recurrences` table + `trg_recurrences_before_insert` ensuring future `next_due_date` + `sp_post_recurrence`.
9. **Valid Savings Goals:** `CHECK (target_amount > 0)` and `CHECK (target_date > created_date)`.
10. **Immutable History & Audit Trail:** Raw `UPDATE`/`DELETE` on `transactions` are blocked by triggers; `sp_correct_transaction` soft-deletes, inserts a replacement entry, and logs `old_values`/`new_values` JSON snapshots to `audit_log`.

---

## Repository Structure

```text
personal-finance-budgeting/
├── .gitignore
├── LICENSE
├── README.md
├── database/
│   ├── personal_finance.sql          # Unified MySQL 8.0+ DDL, views, triggers, procedures
│   ├── seed_data.sql                 # 54-tuple demonstration dataset
│   └── demo_queries.sql              # 16 labelled analytical & window-function queries
├── migrations/
│   ├── V1__core_tables.sql           # Base table definitions
│   ├── V2__constraints_and_fk.sql    # Unique keys, foreign keys, CHECK constraints
│   ├── V3__views.sql                 # Derived SQL views
│   ├── V4__triggers_and_procedures.sql
│   └── V5__indexes.sql               # Workload-oriented secondary indexes
├── tests/
│   └── run_tests.sql                 # 11-case SQL unit test suite (T01-T11)
├── scripts/
│   ├── setup_db.ps1                  # Windows MySQL deployment + test runner
│   └── setup_migrations.ps1          # Incremental V1-V5 migration runner
├── backend/
│   ├── package.json                  # Express + mysql2 API dependencies
│   ├── .env.example                  # Database connection template
│   ├── db.js                         # MySQL 8.0 connection pool
│   └── server.js                     # REST API calling views & stored procedures
├── frontend/
│   ├── index.html                    # Interactive Personal Finance web dashboard
│   ├── styles.css                    # Responsive UI styles
│   └── app.js                        # Live API + offline seed demo mode
└── report/
    ├── Personal_Finance_Budgeting_Report.pdf   # Final PBL Report
    ├── Personal_Finance_Budgeting_Report.html
    ├── fig_3_1_chen_er.svg
    └── fig_3_2_physical_er.svg
```

---

## Quick Local Setup

### 1. Preview the Web Portal Immediately (No Setup Needed)
Open [`frontend/index.html`](frontend/index.html) directly in Chrome or Edge to explore the interactive dashboard pre-loaded with the 54-tuple seed dataset and all 10 business rules.

### 2. Deploy the MySQL 8.0+ Database
Create an empty target database (`personal_finance_db`), then execute the scripts in order:

```sql
SOURCE database/personal_finance.sql;
SOURCE database/seed_data.sql;
SOURCE database/demo_queries.sql;
SOURCE tests/run_tests.sql;
```

Or run the PowerShell helper on Windows:
```powershell
.\scripts\setup_db.ps1 -MysqlExe "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -User root -Database personal_finance_db
```

### 3. Run the Full-Stack Backend + Frontend (Optional, Node.js 18+)
```bash
cd backend
cp .env.example .env   # set your MySQL password
npm install
npm start
# Open http://localhost:3000
```
