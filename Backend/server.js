const path = require('path');
const express = require('express');
const cors = require('cors');
const pool = require('./db');

const app = express();
const PORT = Number(process.env.PORT || 3000);

app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, '..', 'frontend')));

app.get('/api/health', async (_req, res) => {
  try {
    await pool.query('SELECT 1');
    res.json({ ok: true, database: process.env.DB_NAME || 'personal_finance_db' });
  } catch (err) {
    res.status(500).json({ ok: false, error: err.message });
  }
});

app.get('/api/users', async (_req, res) => {
  try {
    const [rows] = await pool.query(
      'SELECT user_id, username, email, full_name, currency_code, status FROM users ORDER BY user_id'
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.get('/api/dashboard/:userId', async (req, res) => {
  const userId = Number(req.params.userId);
  try {
    const [accounts] = await pool.query(
      'SELECT * FROM view_account_balances WHERE user_id = ? ORDER BY account_id',
      [userId]
    );
    const [budgets] = await pool.query(
      'SELECT * FROM view_budget_utilization WHERE user_id = ? ORDER BY utilization_pct DESC',
      [userId]
    );
    const [cashflow] = await pool.query(
      'SELECT * FROM view_monthly_cashflow WHERE user_id = ? ORDER BY cashflow_month',
      [userId]
    );
    const [goals] = await pool.query(
      'SELECT * FROM view_goal_progress WHERE user_id = ? ORDER BY goal_id',
      [userId]
    );
    const [recurrences] = await pool.query(
      'SELECT * FROM view_upcoming_recurrences WHERE user_id = ? ORDER BY next_due_date',
      [userId]
    );
    const [transactions] = await pool.query(
      `SELECT t.transaction_id, t.account_id, a.account_name, t.category_id, c.category_name, c.category_type,
              t.amount, t.entry_type, DATE_FORMAT(t.transaction_date, '%Y-%m-%d') AS transaction_date,
              t.description, t.linked_transfer_id, t.is_deleted
       FROM transactions AS t
       JOIN accounts AS a ON a.account_id = t.account_id
       JOIN categories AS c ON c.category_id = t.category_id
       WHERE a.user_id = ?
       ORDER BY t.transaction_date DESC, t.transaction_id DESC`,
      [userId]
    );
    const [categories] = await pool.query(
      'SELECT category_id, category_name, category_type FROM categories ORDER BY category_type, category_name'
    );
    const [auditLog] = await pool.query(
      `SELECT al.audit_id, al.table_name, al.record_id, al.action_type, al.old_values, al.new_values,
              al.reason, al.changed_by_user_id, u.username, al.changed_at
       FROM audit_log AS al
       LEFT JOIN users AS u ON u.user_id = al.changed_by_user_id
       WHERE al.changed_by_user_id = ? OR al.changed_by_user_id IS NULL
       ORDER BY al.audit_id DESC`,
      [userId]
    );

    res.json({
      accounts,
      budgets,
      cashflow,
      goals,
      recurrences,
      transactions,
      categories,
      auditLog
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post('/api/accounts', async (req, res) => {
  const { user_id, account_name, account_type, opening_balance } = req.body;
  try {
    const [result] = await pool.query(
      'INSERT INTO accounts (user_id, account_name, account_type, opening_balance) VALUES (?, ?, ?, ?)',
      [user_id, account_name, account_type, Number(opening_balance || 0)]
    );
    res.status(201).json({ account_id: result.insertId });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

app.post('/api/transactions', async (req, res) => {
  const { account_id, category_id, amount, entry_type, transaction_date, description } = req.body;
  try {
    const [result] = await pool.query(
      `INSERT INTO transactions (account_id, category_id, amount, entry_type, transaction_date, description)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [account_id, category_id, Number(amount), entry_type, transaction_date, description || null]
    );
    res.status(201).json({ transaction_id: result.insertId });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

app.post('/api/transfers', async (req, res) => {
  const { from_account_id, to_account_id, transfer_category_id, amount, transaction_date, description } = req.body;
  try {
    await pool.query(
      'CALL sp_create_transfer(?, ?, ?, ?, ?, ?)',
      [from_account_id, to_account_id, transfer_category_id, Number(amount), transaction_date, description || 'Account transfer']
    );
    res.status(201).json({ message: 'Balanced double-entry transfer committed.' });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

app.post('/api/transactions/:id/correct', async (req, res) => {
  const oldTxId = Number(req.params.id);
  const { category_id, amount, entry_type, transaction_date, description, reason, changed_by_user_id } = req.body;
  try {
    await pool.query(
      'CALL sp_correct_transaction(?, ?, ?, ?, ?, ?, ?, ?)',
      [oldTxId, category_id, Number(amount), entry_type, transaction_date, description || null, reason, changed_by_user_id]
    );
    res.json({ message: 'Transaction soft-deleted, replaced, and recorded in audit_log.' });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

app.delete('/api/transactions/:id', async (req, res) => {
  try {
    await pool.query('DELETE FROM transactions WHERE transaction_id = ?', [Number(req.params.id)]);
    res.json({ message: 'Deleted' });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

app.post('/api/budgets', async (req, res) => {
  const { user_id, category_id, period_start, period_end, target_amount } = req.body;
  try {
    const [result] = await pool.query(
      'INSERT INTO budgets (user_id, category_id, period_start, period_end, target_amount) VALUES (?, ?, ?, ?, ?)',
      [user_id, category_id, period_start, period_end, Number(target_amount)]
    );
    res.status(201).json({ budget_id: result.insertId });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

app.post('/api/goals', async (req, res) => {
  const { user_id, goal_name, target_amount, current_saved, created_date, target_date } = req.body;
  try {
    const [result] = await pool.query(
      'INSERT INTO goals (user_id, goal_name, target_amount, current_saved, created_date, target_date) VALUES (?, ?, ?, ?, ?, ?)',
      [user_id, goal_name, Number(target_amount), Number(current_saved || 0), created_date, target_date]
    );
    res.status(201).json({ goal_id: result.insertId });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

app.post('/api/recurrences', async (req, res) => {
  const { account_id, category_id, title, amount, entry_type, frequency, next_due_date } = req.body;
  try {
    const [result] = await pool.query(
      'INSERT INTO recurrences (account_id, category_id, title, amount, entry_type, frequency, next_due_date) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [account_id, category_id, title, Number(amount), entry_type || 'Debit', frequency, next_due_date]
    );
    res.status(201).json({ recurrence_id: result.insertId });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

app.post('/api/recurrences/:id/post', async (req, res) => {
  const { post_date } = req.body;
  try {
    await pool.query('CALL sp_post_recurrence(?, ?)', [Number(req.params.id), post_date]);
    res.json({ message: 'Recurring entry posted and next_due_date advanced.' });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

app.listen(PORT, () => {
  console.log(`Personal Finance & Budgeting server running at http://localhost:${PORT}`);
});
