INSERT INTO users (username, email, password_hash, full_name, currency_code, status) VALUES
('arjun_demo', 'arjun.demo@example.edu', '$2b$12$DEMO_HASH_PLACEHOLDER_ONLY_1', 'Arjun Mehta', 'INR', 'Active'),
('meera_demo', 'meera.demo@example.edu', '$2b$12$DEMO_HASH_PLACEHOLDER_ONLY_2', 'Meera Sharma', 'INR', 'Active'),
('rohan_demo', 'rohan.demo@example.edu', '$2b$12$DEMO_HASH_PLACEHOLDER_ONLY_3', 'Rohan Verma', 'INR', 'Active');

INSERT INTO accounts (user_id, account_name, account_type, opening_balance, is_active) VALUES
(1, 'HDFC Salary Account', 'Bank',   45000.00, 1),
(1, 'SBI Savings',         'Bank',   25000.00, 1),
(1, 'Cash Wallet',         'Cash',    3500.00, 1),
(1, 'ICICI Coral Card',    'Credit',     0.00, 1),
(2, 'Axis Savings',        'Bank',   60000.00, 1),
(2, 'Daily Cash',          'Cash',    2000.00, 1),
(3, 'Kotak 811 Bank',      'Bank',   18000.00, 1);

INSERT INTO categories (category_name, category_type, description) VALUES
('Monthly Salary',    'Income',   'Primary monthly payroll credit'),
('Freelance Income',  'Income',   'Project or consulting income'),
('Groceries',         'Expense',  'Household food and daily essentials'),
('Rent & Housing',    'Expense',  'Monthly apartment rent and maintenance'),
('Utilities & Bills', 'Expense',  'Electricity, internet, and mobile bills'),
('Dining Out',        'Expense',  'Restaurants, cafes, and food delivery'),
('Transport & Fuel',  'Expense',  'Commute, metro, cab, and fuel charges'),
('Subscriptions',     'Expense',  'Recurring digital and media plans'),
('Healthcare',        'Expense',  'Pharmacy and medical consultations'),
('Internal Transfer', 'Transfer', 'Balanced transfer between own accounts');

INSERT INTO transactions (account_id, category_id, amount, entry_type, transaction_date, description) VALUES
(1, 1, 75000.00, 'Credit', '2026-10-01', 'October salary credit'),
(1, 4, 18000.00, 'Debit',  '2026-10-03', 'October apartment rent'),
(1, 3,  4200.00, 'Debit',  '2026-10-06', 'Supermarket monthly groceries'),
(3, 6,   850.00, 'Debit',  '2026-10-08', 'Lunch with colleagues'),
(4, 8,   649.00, 'Debit',  '2026-10-10', 'Cloud & streaming bundle'),
(1, 5,  2450.00, 'Debit',  '2026-10-14', 'Electricity and fiber internet'),
(2, 2, 12000.00, 'Credit', '2026-10-18', 'Weekend web consulting'),
(4, 7,  1950.00, 'Debit',  '2026-10-22', 'Fuel refill'),
(1, 1, 75000.00, 'Credit', '2026-11-01', 'November salary credit'),
(1, 4, 18000.00, 'Debit',  '2026-11-03', 'November apartment rent'),
(1, 3,  5600.00, 'Debit',  '2026-11-07', 'November groceries'),
(3, 6,  1400.00, 'Debit',  '2026-11-11', 'Family dinner (typo amount to correct)'),
(4, 9,  1200.00, 'Debit',  '2026-11-15', 'Pharmacy bill'),
(5, 1, 82000.00, 'Credit', '2026-11-01', 'Meera November salary'),
(5, 3,  6100.00, 'Debit',  '2026-11-09', 'Meera monthly groceries');

CALL sp_create_transfer(1, 2, 10, 10000.00, '2026-11-05', 'Monthly savings sweep to SBI');

CALL sp_correct_transaction(
    12,
    6,
    1150.00,
    'Debit',
    '2026-11-11',
    'Family dinner (corrected receipt amount)',
    'Receipt verification corrected total from 1400.00 to 1150.00',
    1
);

INSERT INTO budgets (user_id, category_id, period_start, period_end, target_amount) VALUES
(1, 3, '2026-11-01', '2026-11-30',  6000.00),
(1, 4, '2026-11-01', '2026-11-30', 18000.00),
(1, 6, '2026-11-01', '2026-11-30',  3000.00),
(1, 7, '2026-11-01', '2026-11-30',  2500.00),
(1, 9, '2026-11-01', '2026-11-30',  1000.00),
(2, 3, '2026-11-01', '2026-11-30',  7500.00);

INSERT INTO goals (user_id, goal_name, target_amount, current_saved, created_date, target_date, status) VALUES
(1, 'Emergency Fund (6 Months)', 300000.00, 115000.00, CURRENT_DATE, DATE_ADD(CURRENT_DATE, INTERVAL 365 DAY), 'Active'),
(1, 'Laptop Upgrade',             95000.00,  42000.00, CURRENT_DATE, DATE_ADD(CURRENT_DATE, INTERVAL 180 DAY), 'Active'),
(2, 'Home Renovation Reserve',   250000.00,  90000.00, CURRENT_DATE, DATE_ADD(CURRENT_DATE, INTERVAL 270 DAY), 'Active'),
(3, 'Certification Exam Fee',     15000.00,  15000.00, DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY), DATE_ADD(CURRENT_DATE, INTERVAL 30 DAY), 'Achieved');

INSERT INTO recurrences (account_id, category_id, title, amount, entry_type, frequency, next_due_date, is_active) VALUES
(1, 4, 'Apartment Monthly Rent',   18000.00, 'Debit', 'Monthly', DATE_ADD(CURRENT_DATE, INTERVAL 5 DAY),  1),
(1, 5, 'Fiber Broadband Bill',       999.00, 'Debit', 'Monthly', DATE_ADD(CURRENT_DATE, INTERVAL 12 DAY), 1),
(4, 8, 'Cloud Backup Subscription',  649.00, 'Debit', 'Monthly', DATE_ADD(CURRENT_DATE, INTERVAL 18 DAY), 1),
(5, 5, 'Electricity Utility Bill',  2200.00, 'Debit', 'Monthly', DATE_ADD(CURRENT_DATE, INTERVAL 9 DAY),  1),
(1, 8, 'Annual Domain Renewal',     1499.00, 'Debit', 'Yearly',  DATE_ADD(CURRENT_DATE, INTERVAL 90 DAY), 1);
