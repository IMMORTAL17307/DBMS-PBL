const SEED_STATE = {
  users: [
    { user_id: 1, username: 'arjun_demo', full_name: 'Arjun Mehta', currency_code: 'INR', status: 'Active' },
    { user_id: 2, username: 'meera_demo', full_name: 'Meera Sharma', currency_code: 'INR', status: 'Active' },
    { user_id: 3, username: 'rohan_demo', full_name: 'Rohan Verma', currency_code: 'INR', status: 'Active' }
  ],
  accounts: [
    { account_id: 1, user_id: 1, account_name: 'HDFC Salary Account', account_type: 'Bank', opening_balance: 45000, is_active: 1 },
    { account_id: 2, user_id: 1, account_name: 'SBI Savings', account_type: 'Bank', opening_balance: 25000, is_active: 1 },
    { account_id: 3, user_id: 1, account_name: 'Cash Wallet', account_type: 'Cash', opening_balance: 3500, is_active: 1 },
    { account_id: 4, user_id: 1, account_name: 'ICICI Coral Card', account_type: 'Credit', opening_balance: 0, is_active: 1 },
    { account_id: 5, user_id: 2, account_name: 'Axis Savings', account_type: 'Bank', opening_balance: 60000, is_active: 1 },
    { account_id: 6, user_id: 2, account_name: 'Daily Cash', account_type: 'Cash', opening_balance: 2000, is_active: 1 },
    { account_id: 7, user_id: 3, account_name: 'Kotak 811 Bank', account_type: 'Bank', opening_balance: 18000, is_active: 1 }
  ],
  categories: [
    { category_id: 1, category_name: 'Monthly Salary', category_type: 'Income' },
    { category_id: 2, category_name: 'Freelance Income', category_type: 'Income' },
    { category_id: 3, category_name: 'Groceries', category_type: 'Expense' },
    { category_id: 4, category_name: 'Rent & Housing', category_type: 'Expense' },
    { category_id: 5, category_name: 'Utilities & Bills', category_type: 'Expense' },
    { category_id: 6, category_name: 'Dining Out', category_type: 'Expense' },
    { category_id: 7, category_name: 'Transport & Fuel', category_type: 'Expense' },
    { category_id: 8, category_name: 'Subscriptions', category_type: 'Expense' },
    { category_id: 9, category_name: 'Healthcare', category_type: 'Expense' },
    { category_id: 10, category_name: 'Internal Transfer', category_type: 'Transfer' }
  ],
  transactions: [
    { transaction_id: 1, account_id: 1, category_id: 1, amount: 75000, entry_type: 'Credit', transaction_date: '2026-10-01', description: 'October salary credit', linked_transfer_id: null, is_deleted: 0 },
    { transaction_id: 2, account_id: 1, category_id: 4, amount: 18000, entry_type: 'Debit', transaction_date: '2026-10-03', description: 'October apartment rent', linked_transfer_id: null, is_deleted: 0 },
    { transaction_id: 3, account_id: 1, category_id: 3, amount: 4200, entry_type: 'Debit', transaction_date: '2026-10-06', description: 'Supermarket monthly groceries', linked_transfer_id: null, is_deleted: 0 },
    { transaction_id: 4, account_id: 3, category_id: 6, amount: 850, entry_type: 'Debit', transaction_date: '2026-10-08', description: 'Lunch with colleagues', linked_transfer_id: null, is_deleted: 0 },
    { transaction_id: 5, account_id: 4, category_id: 8, amount: 649, entry_type: 'Debit', transaction_date: '2026-10-10', description: 'Cloud & streaming bundle', linked_transfer_id: null, is_deleted: 0 },
    { transaction_id: 6, account_id: 1, category_id: 5, amount: 2450, entry_type: 'Debit', transaction_date: '2026-10-14', description: 'Electricity and fiber internet', linked_transfer_id: null, is_deleted: 0 },
    { transaction_id: 7, account_id: 2, category_id: 2, amount: 12000, entry_type: 'Credit', transaction_date: '2026-10-18', description: 'Weekend web consulting', linked_transfer_id: null, is_deleted: 0 },
    { transaction_id: 8, account_id: 4, category_id: 7, amount: 1950, entry_type: 'Debit', transaction_date: '2026-10-22', description: 'Fuel refill', linked_transfer_id: null, is_deleted: 0 },
    { transaction_id: 9, account_id: 1, category_id: 1, amount: 75000, entry_type: 'Credit', transaction_date: '2026-11-01', description: 'November salary credit', linked_transfer_id: null, is_deleted: 0 },
    { transaction_id: 10, account_id: 1, category_id: 4, amount: 18000, entry_type: 'Debit', transaction_date: '2026-11-03', description: 'November apartment rent', linked_transfer_id: null, is_deleted: 0 },
    { transaction_id: 11, account_id: 1, category_id: 3, amount: 5600, entry_type: 'Debit', transaction_date: '2026-11-07', description: 'November groceries', linked_transfer_id: null, is_deleted: 0 },
    { transaction_id: 12, account_id: 3, category_id: 6, amount: 1400, entry_type: 'Debit', transaction_date: '2026-11-11', description: 'Family dinner (typo amount to correct)', linked_transfer_id: null, is_deleted: 1 },
    { transaction_id: 13, account_id: 4, category_id: 9, amount: 1200, entry_type: 'Debit', transaction_date: '2026-11-15', description: 'Pharmacy bill', linked_transfer_id: null, is_deleted: 0 },
    { transaction_id: 14, account_id: 5, category_id: 1, amount: 82000, entry_type: 'Credit', transaction_date: '2026-11-01', description: 'Meera November salary', linked_transfer_id: null, is_deleted: 0 },
    { transaction_id: 15, account_id: 5, category_id: 3, amount: 6100, entry_type: 'Debit', transaction_date: '2026-11-09', description: 'Meera monthly groceries', linked_transfer_id: null, is_deleted: 0 },
    { transaction_id: 16, account_id: 1, category_id: 10, amount: 10000, entry_type: 'Debit', transaction_date: '2026-11-05', description: 'Monthly savings sweep to SBI', linked_transfer_id: 17, is_deleted: 0 },
    { transaction_id: 17, account_id: 2, category_id: 10, amount: 10000, entry_type: 'Credit', transaction_date: '2026-11-05', description: 'Monthly savings sweep to SBI', linked_transfer_id: 16, is_deleted: 0 },
    { transaction_id: 18, account_id: 3, category_id: 6, amount: 1150, entry_type: 'Debit', transaction_date: '2026-11-11', description: 'Family dinner (corrected receipt amount)', linked_transfer_id: null, is_deleted: 0 }
  ],
  budgets: [
    { budget_id: 1, user_id: 1, category_id: 3, period_start: '2026-11-01', period_end: '2026-11-30', target_amount: 6000 },
    { budget_id: 2, user_id: 1, category_id: 4, period_start: '2026-11-01', period_end: '2026-11-30', target_amount: 18000 },
    { budget_id: 3, user_id: 1, category_id: 6, period_start: '2026-11-01', period_end: '2026-11-30', target_amount: 3000 },
    { budget_id: 4, user_id: 1, category_id: 7, period_start: '2026-11-01', period_end: '2026-11-30', target_amount: 2500 },
    { budget_id: 5, user_id: 1, category_id: 9, period_start: '2026-11-01', period_end: '2026-11-30', target_amount: 1000 },
    { budget_id: 6, user_id: 2, category_id: 3, period_start: '2026-11-01', period_end: '2026-11-30', target_amount: 7500 }
  ],
  goals: [
    { goal_id: 1, user_id: 1, goal_name: 'Emergency Fund (6 Months)', target_amount: 300000, current_saved: 115000, created_date: '2026-11-29', target_date: '2027-11-29', status: 'Active' },
    { goal_id: 2, user_id: 1, goal_name: 'Laptop Upgrade', target_amount: 95000, current_saved: 42000, created_date: '2026-11-29', target_date: '2027-05-28', status: 'Active' },
    { goal_id: 3, user_id: 2, goal_name: 'Home Renovation Reserve', target_amount: 250000, current_saved: 90000, created_date: '2026-11-29', target_date: '2027-08-26', status: 'Active' },
    { goal_id: 4, user_id: 3, goal_name: 'Certification Exam Fee', target_amount: 15000, current_saved: 15000, created_date: '2026-10-30', target_date: '2026-12-29', status: 'Achieved' }
  ],
  recurrences: [
    { recurrence_id: 1, account_id: 1, category_id: 4, title: 'Apartment Monthly Rent', amount: 18000, entry_type: 'Debit', frequency: 'Monthly', next_due_date: '2026-12-08', is_active: 1 },
    { recurrence_id: 2, account_id: 1, category_id: 5, title: 'Fiber Broadband Bill', amount: 999, entry_type: 'Debit', frequency: 'Monthly', next_due_date: '2026-12-15', is_active: 1 },
    { recurrence_id: 3, account_id: 4, category_id: 8, title: 'Cloud Backup Subscription', amount: 649, entry_type: 'Debit', frequency: 'Monthly', next_due_date: '2026-12-21', is_active: 1 },
    { recurrence_id: 4, account_id: 5, category_id: 5, title: 'Electricity Utility Bill', amount: 2200, entry_type: 'Debit', frequency: 'Monthly', next_due_date: '2026-12-12', is_active: 1 },
    { recurrence_id: 5, account_id: 1, category_id: 8, title: 'Annual Domain Renewal', amount: 1499, entry_type: 'Debit', frequency: 'Yearly', next_due_date: '2027-03-03', is_active: 1 }
  ],
  auditLog: [
    {
      audit_id: 1,
      table_name: 'transactions',
      record_id: 12,
      action_type: 'CORRECT',
      old_values: { transaction_id: 12, amount: 1400, entry_type: 'Debit', transaction_date: '2026-11-11' },
      new_values: { replacement_transaction_id: 18, amount: 1150, entry_type: 'Debit', transaction_date: '2026-11-11' },
      reason: 'Receipt verification corrected total from 1400.00 to 1150.00',
      changed_by_user_id: 1,
      changed_at: '2026-11-29T18:00:00Z'
    }
  ]
};

let useLiveApi = false;
let currentUserId = 1;
let localDb = structuredClone(SEED_STATE);
let activeDashboard = null;

const fmt = (n) => '₹' + Number(n || 0).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
const todayStr = () => new Date().toISOString().slice(0, 10);

function showToast(msg, isError = false) {
  const el = document.getElementById('toast');
  el.textContent = msg;
  el.className = `toast ${isError ? 'err' : 'ok'}`;
  setTimeout(() => el.classList.add('hidden'), 4500);
}

function computeLocalDashboard(userId) {
  const userAccounts = localDb.accounts.filter((a) => a.user_id === userId);
  const accountIds = new Set(userAccounts.map((a) => a.account_id));
  const catMap = Object.fromEntries(localDb.categories.map((c) => [c.category_id, c]));
  const accMap = Object.fromEntries(localDb.accounts.map((a) => [a.account_id, a]));

  const accounts = userAccounts.map((a) => {
    const txs = localDb.transactions.filter((t) => t.account_id === a.account_id && t.is_deleted === 0);
    const total_credits = txs.filter((t) => t.entry_type === 'Credit').reduce((s, t) => s + t.amount, 0);
    const total_debits = txs.filter((t) => t.entry_type === 'Debit').reduce((s, t) => s + t.amount, 0);
    return {
      ...a,
      total_credits,
      total_debits,
      current_balance: a.opening_balance + total_credits - total_debits
    };
  });

  const budgets = localDb.budgets
    .filter((b) => b.user_id === userId)
    .map((b) => {
      const cat = catMap[b.category_id];
      const spent_amount = localDb.transactions
        .filter(
          (t) =>
            accountIds.has(t.account_id) &&
            t.category_id === b.category_id &&
            t.is_deleted === 0 &&
            t.entry_type === 'Debit' &&
            t.linked_transfer_id === null &&
            cat.category_type !== 'Transfer' &&
            t.transaction_date >= b.period_start &&
            t.transaction_date <= b.period_end
        )
        .reduce((s, t) => s + t.amount, 0);
      const remaining_amount = b.target_amount - spent_amount;
      const utilization_pct = b.target_amount === 0 ? 0 : Number(((spent_amount / b.target_amount) * 100).toFixed(2));
      return { ...b, category_name: cat.category_name, spent_amount, remaining_amount, utilization_pct };
    })
    .sort((a, b) => b.utilization_pct - a.utilization_pct);

  const monthMap = {};
  localDb.transactions
    .filter((t) => accountIds.has(t.account_id) && t.is_deleted === 0 && t.linked_transfer_id === null)
    .forEach((t) => {
      const m = t.transaction_date.slice(0, 7);
      if (!monthMap[m]) monthMap[m] = { cashflow_month: m, total_income: 0, total_expense: 0 };
      const cat = catMap[t.category_id];
      if (t.entry_type === 'Credit' && cat.category_type === 'Income') monthMap[m].total_income += t.amount;
      if (t.entry_type === 'Debit' && cat.category_type === 'Expense') monthMap[m].total_expense += t.amount;
    });
  const cashflow = Object.values(monthMap)
    .sort((a, b) => a.cashflow_month.localeCompare(b.cashflow_month))
    .map((r) => ({ ...r, net_savings: r.total_income - r.total_expense }));

  const goals = localDb.goals
    .filter((g) => g.user_id === userId)
    .map((g) => ({
      ...g,
      completion_pct: Number(((g.current_saved / g.target_amount) * 100).toFixed(2))
    }));

  const recurrences = localDb.recurrences
    .filter((r) => accountIds.has(r.account_id) && r.is_active === 1)
    .map((r) => ({
      ...r,
      account_name: accMap[r.account_id].account_name,
      category_name: catMap[r.category_id].category_name
    }))
    .sort((a, b) => a.next_due_date.localeCompare(b.next_due_date));

  const transactions = localDb.transactions
    .filter((t) => accountIds.has(t.account_id))
    .map((t) => ({
      ...t,
      account_name: accMap[t.account_id].account_name,
      category_name: catMap[t.category_id].category_name,
      category_type: catMap[t.category_id].category_type
    }))
    .sort((a, b) => b.transaction_date.localeCompare(a.transaction_date) || b.transaction_id - a.transaction_id);

  const auditLog = localDb.auditLog
    .filter((a) => a.changed_by_user_id === userId || a.changed_by_user_id === null)
    .sort((a, b) => b.audit_id - a.audit_id);

  return {
    accounts,
    budgets,
    cashflow,
    goals,
    recurrences,
    transactions,
    categories: localDb.categories,
    auditLog
  };
}

async function fetchDashboard() {
  if (useLiveApi) {
    const res = await fetch(`/api/dashboard/${currentUserId}`);
    activeDashboard = await res.json();
  } else {
    activeDashboard = computeLocalDashboard(currentUserId);
  }
  renderAll();
}

function renderAll() {
  const d = activeDashboard;
  const netWorth = d.accounts.reduce((s, a) => s + Number(a.current_balance), 0);
  document.getElementById('kpiNetWorth').textContent = fmt(netWorth);
  document.getElementById('kpiAccounts').textContent = d.accounts.length;
  document.getElementById('kpiBudgets').textContent = d.budgets.length;
  document.getElementById('kpiAudits').textContent = d.auditLog.length;

  document.getElementById('cashflowBody').innerHTML = d.cashflow
    .map((c) => `<tr><td>${c.cashflow_month}</td><td>${fmt(c.total_income)}</td><td>${fmt(c.total_expense)}</td><td><strong>${fmt(c.net_savings)}</strong></td></tr>`)
    .join('') || '<tr><td colspan="4">No cashflow entries yet.</td></tr>';

  document.getElementById('overviewAccountsBody').innerHTML = d.accounts
    .map((a) => `<tr><td>${a.account_name}</td><td>${a.account_type}</td><td>${fmt(a.opening_balance)}</td><td><strong>${fmt(a.current_balance)}</strong></td></tr>`)
    .join('');

  document.getElementById('accountsBody').innerHTML = d.accounts
    .map((a) => `<tr><td>${a.account_id}</td><td>${a.account_name}</td><td>${a.account_type}</td><td>${fmt(a.opening_balance)}</td><td>${fmt(a.total_credits)}</td><td>${fmt(a.total_debits)}</td><td><strong>${fmt(a.current_balance)}</strong></td></tr>`)
    .join('');

  const accOpts = d.accounts.map((a) => `<option value="${a.account_id}">${a.account_name} (${a.account_type})</option>`).join('');
  document.getElementById('txAccount').innerHTML = accOpts;
  document.getElementById('trFrom').innerHTML = accOpts;
  document.getElementById('trTo').innerHTML = accOpts;
  document.getElementById('recAccount').innerHTML = accOpts;
  if (d.accounts.length > 1) document.getElementById('trTo').selectedIndex = 1;

  const nonTransferCats = d.categories.filter((c) => c.category_type !== 'Transfer');
  const expenseCats = d.categories.filter((c) => c.category_type === 'Expense');
  const catOpts = nonTransferCats.map((c) => `<option value="${c.category_id}">${c.category_name} (${c.category_type})</option>`).join('');
  document.getElementById('txCategory').innerHTML = catOpts;
  document.getElementById('corrCat').innerHTML = catOpts;
  document.getElementById('recCategory').innerHTML = catOpts;
  document.getElementById('budCat').innerHTML = expenseCats.map((c) => `<option value="${c.category_id}">${c.category_name}</option>`).join('');

  document.getElementById('txBody').innerHTML = d.transactions
    .map((t) => {
      const del = t.is_deleted === 1;
      const badge = t.entry_type === 'Credit' ? 'pill-green' : 'pill-red';
      const statusBadge = del ? '<span class="pill pill-muted">Reversed</span>' : '<span class="pill pill-green">Active</span>';
      const linkLabel = t.linked_transfer_id ? `#${t.linked_transfer_id}` : '&mdash;';
      const actions = del || t.linked_transfer_id
        ? `<button class="btn-danger-sm" onclick="attemptRawDelete(${t.transaction_id})">Test Delete</button>`
        : `<button class="btn-sm" onclick="openCorrectModal(${t.transaction_id})">Correct</button><button class="btn-danger-sm" onclick="attemptRawDelete(${t.transaction_id})">Test Delete</button>`;
      return `<tr class="${del ? 'row-deleted' : ''}">
        <td>${t.transaction_id}</td><td>${t.transaction_date}</td><td>${t.account_name}</td>
        <td>${t.category_name}</td><td><span class="pill ${badge}">${t.entry_type}</span></td>
        <td>${fmt(t.amount)}</td><td>${linkLabel}</td><td>${statusBadge}</td>
        <td>${t.description || ''}</td><td>${actions}</td>
      </tr>`;
    })
    .join('');

  document.getElementById('budgetsBody').innerHTML = d.budgets
    .map((b) => {
      const over = b.utilization_pct > 100;
      const pct = Math.min(100, b.utilization_pct);
      return `<tr>
        <td>${b.category_name}</td><td>${b.period_start} &rarr; ${b.period_end}</td>
        <td>${fmt(b.target_amount)}</td><td>${fmt(b.spent_amount)}</td><td>${fmt(b.remaining_amount)}</td>
        <td>
          <div class="progress-bar"><div class="progress-fill ${over ? 'over' : ''}" style="width:${pct}%"></div></div>
          <strong>${b.utilization_pct}%</strong>
        </td>
      </tr>`;
    })
    .join('') || '<tr><td colspan="6">No budgets defined for this profile.</td></tr>';

  document.getElementById('goalsBody').innerHTML = d.goals
    .map((g) => `<tr>
      <td>${g.goal_name}</td><td>${fmt(g.current_saved)} / ${fmt(g.target_amount)}</td>
      <td><strong>${g.completion_pct}%</strong></td><td>${g.target_date}</td>
      <td><span class="pill ${g.status === 'Achieved' ? 'pill-green' : 'pill-amber'}">${g.status}</span></td>
    </tr>`)
    .join('') || '<tr><td colspan="5">No goals yet.</td></tr>';

  document.getElementById('recBody').innerHTML = d.recurrences
    .map((r) => `<tr>
      <td>${r.title}</td><td>${r.account_name}</td><td>${fmt(r.amount)}</td>
      <td>${r.frequency}</td><td>${r.next_due_date}</td>
      <td><button class="btn-sm" onclick="postRecurrence(${r.recurrence_id})">Post Now</button></td>
    </tr>`)
    .join('') || '<tr><td colspan="6">No active recurrences.</td></tr>';

  document.getElementById('auditBody').innerHTML = d.auditLog
    .map((a) => `<tr>
      <td>${a.audit_id}</td><td>#${a.record_id}</td>
      <td><span class="pill pill-amber">${a.action_type}</span></td><td>${a.reason}</td>
      <td><pre class="json-cell">${JSON.stringify(a.old_values, null, 2)}</pre></td>
      <td><pre class="json-cell">${JSON.stringify(a.new_values, null, 2)}</pre></td>
      <td>${String(a.changed_at).slice(0, 19).replace('T', ' ')}</td>
    </tr>`)
    .join('') || '<tr><td colspan="7">No audit events recorded yet.</td></tr>';
}

window.attemptRawDelete = async (id) => {
  if (useLiveApi) {
    const res = await fetch(`/api/transactions/${id}`, { method: 'DELETE' });
    const data = await res.json();
    showToast(data.error || 'Blocked by trg_transactions_before_delete', true);
    return;
  }
  showToast('Rule 10 Trigger Block: Direct DELETE on transactions is prohibited; use sp_correct_transaction().', true);
};

window.openCorrectModal = (id) => {
  const tx = activeDashboard.transactions.find((t) => t.transaction_id === id);
  if (!tx) return;
  document.getElementById('corrOldId').value = tx.transaction_id;
  document.getElementById('corrCat').value = tx.category_id;
  document.getElementById('corrType').value = tx.entry_type;
  document.getElementById('corrAmount').value = tx.amount;
  document.getElementById('corrDate').value = tx.transaction_date;
  document.getElementById('corrDesc').value = tx.description || '';
  document.getElementById('corrReason').value = '';
  document.getElementById('correctModal').classList.remove('hidden');
};

window.postRecurrence = async (id) => {
  try {
    if (useLiveApi) {
      const res = await fetch(`/api/recurrences/${id}/post`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ post_date: todayStr() })
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error);
    } else {
      const r = localDb.recurrences.find((x) => x.recurrence_id === id);
      const nextId = Math.max(...localDb.transactions.map((t) => t.transaction_id)) + 1;
      localDb.transactions.push({
        transaction_id: nextId,
        account_id: r.account_id,
        category_id: r.category_id,
        amount: r.amount,
        entry_type: r.entry_type,
        transaction_date: todayStr(),
        description: `Recurring: ${r.title}`,
        linked_transfer_id: null,
        is_deleted: 0
      });
      const dt = new Date(r.next_due_date);
      if (r.frequency === 'Weekly') dt.setDate(dt.getDate() + 7);
      if (r.frequency === 'Monthly') dt.setMonth(dt.getMonth() + 1);
      if (r.frequency === 'Quarterly') dt.setMonth(dt.getMonth() + 3);
      if (r.frequency === 'Yearly') dt.setFullYear(dt.getFullYear() + 1);
      r.next_due_date = dt.toISOString().slice(0, 10);
    }
    showToast('Recurring transaction posted and next_due_date advanced.');
    await fetchDashboard();
  } catch (err) {
    showToast(err.message, true);
  }
};

document.querySelectorAll('.nav-btn').forEach((btn) => {
  btn.addEventListener('click', () => {
    document.querySelectorAll('.nav-btn').forEach((b) => b.classList.remove('active'));
    document.querySelectorAll('.tab-panel').forEach((p) => p.classList.remove('active'));
    btn.classList.add('active');
    document.getElementById(`tab-${btn.dataset.tab}`).classList.add('active');
    document.getElementById('pageTitle').textContent = btn.textContent;
  });
});

document.getElementById('closeModalBtn').addEventListener('click', () => {
  document.getElementById('correctModal').classList.add('hidden');
});

document.getElementById('accountForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  const payload = {
    user_id: currentUserId,
    account_name: document.getElementById('accName').value.trim(),
    account_type: document.getElementById('accType').value,
    opening_balance: Number(document.getElementById('accOpening').value)
  };
  try {
    if (useLiveApi) {
      const res = await fetch('/api/accounts', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload) });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error);
    } else {
      if (localDb.accounts.some((a) => a.user_id === currentUserId && a.account_name.toLowerCase() === payload.account_name.toLowerCase())) {
        throw new Error('Rule 1 Violation: Account name must be unique per user.');
      }
      const nextId = Math.max(...localDb.accounts.map((a) => a.account_id)) + 1;
      localDb.accounts.push({ account_id: nextId, ...payload, is_active: 1 });
    }
    e.target.reset();
    showToast('Account created.');
    await fetchDashboard();
  } catch (err) {
    showToast(err.message, true);
  }
});

document.getElementById('txForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  const payload = {
    account_id: Number(document.getElementById('txAccount').value),
    category_id: Number(document.getElementById('txCategory').value),
    entry_type: document.getElementById('txType').value,
    amount: Number(document.getElementById('txAmount').value),
    transaction_date: document.getElementById('txDate').value,
    description: document.getElementById('txDesc').value.trim()
  };
  try {
    if (payload.amount <= 0) throw new Error('Rule 3 Violation: CHECK (amount > 0) failed.');
    if (useLiveApi) {
      const res = await fetch('/api/transactions', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload) });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error);
    } else {
      const nextId = Math.max(...localDb.transactions.map((t) => t.transaction_id)) + 1;
      localDb.transactions.push({ transaction_id: nextId, ...payload, linked_transfer_id: null, is_deleted: 0 });
    }
    document.getElementById('txAmount').value = '';
    document.getElementById('txDesc').value = '';
    showToast('Transaction posted.');
    await fetchDashboard();
  } catch (err) {
    showToast(err.message, true);
  }
});

document.getElementById('transferForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  const transferCat = activeDashboard.categories.find((c) => c.category_type === 'Transfer');
  const payload = {
    from_account_id: Number(document.getElementById('trFrom').value),
    to_account_id: Number(document.getElementById('trTo').value),
    transfer_category_id: transferCat ? transferCat.category_id : 10,
    amount: Number(document.getElementById('trAmount').value),
    transaction_date: document.getElementById('trDate').value,
    description: document.getElementById('trDesc').value.trim()
  };
  try {
    if (payload.amount <= 0) throw new Error('Rule 3 Violation: Transfer amount must be positive.');
    if (payload.from_account_id === payload.to_account_id) throw new Error('Rule 4 Violation: Source and destination accounts must differ.');
    if (useLiveApi) {
      const res = await fetch('/api/transfers', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload) });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error);
    } else {
      const nextId = Math.max(...localDb.transactions.map((t) => t.transaction_id)) + 1;
      localDb.transactions.push(
        { transaction_id: nextId, account_id: payload.from_account_id, category_id: payload.transfer_category_id, amount: payload.amount, entry_type: 'Debit', transaction_date: payload.transaction_date, description: payload.description, linked_transfer_id: nextId + 1, is_deleted: 0 },
        { transaction_id: nextId + 1, account_id: payload.to_account_id, category_id: payload.transfer_category_id, amount: payload.amount, entry_type: 'Credit', transaction_date: payload.transaction_date, description: payload.description, linked_transfer_id: nextId, is_deleted: 0 }
      );
    }
    document.getElementById('trAmount').value = '';
    showToast('Balanced double-entry transfer committed.');
    await fetchDashboard();
  } catch (err) {
    showToast(err.message, true);
  }
});

document.getElementById('correctForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  const oldId = Number(document.getElementById('corrOldId').value);
  const payload = {
    category_id: Number(document.getElementById('corrCat').value),
    entry_type: document.getElementById('corrType').value,
    amount: Number(document.getElementById('corrAmount').value),
    transaction_date: document.getElementById('corrDate').value,
    description: document.getElementById('corrDesc').value.trim(),
    reason: document.getElementById('corrReason').value.trim(),
    changed_by_user_id: currentUserId
  };
  try {
    if (payload.amount <= 0) throw new Error('Rule 3 Violation: Replacement amount must be positive.');
    if (!payload.reason) throw new Error('Rule 10 Violation: Audit correction reason is mandatory.');
    if (useLiveApi) {
      const res = await fetch(`/api/transactions/${oldId}/correct`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload) });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error);
    } else {
      const oldTx = localDb.transactions.find((t) => t.transaction_id === oldId);
      oldTx.is_deleted = 1;
      const newTxId = Math.max(...localDb.transactions.map((t) => t.transaction_id)) + 1;
      localDb.transactions.push({
        transaction_id: newTxId,
        account_id: oldTx.account_id,
        category_id: payload.category_id,
        amount: payload.amount,
        entry_type: payload.entry_type,
        transaction_date: payload.transaction_date,
        description: payload.description,
        linked_transfer_id: null,
        is_deleted: 0
      });
      const nextAuditId = Math.max(0, ...localDb.auditLog.map((a) => a.audit_id)) + 1;
      localDb.auditLog.push({
        audit_id: nextAuditId,
        table_name: 'transactions',
        record_id: oldId,
        action_type: 'CORRECT',
        old_values: { transaction_id: oldId, amount: oldTx.amount, entry_type: oldTx.entry_type, transaction_date: oldTx.transaction_date },
        new_values: { replacement_transaction_id: newTxId, amount: payload.amount, entry_type: payload.entry_type, transaction_date: payload.transaction_date },
        reason: payload.reason,
        changed_by_user_id: currentUserId,
        changed_at: new Date().toISOString()
      });
    }
    document.getElementById('correctModal').classList.add('hidden');
    showToast('Transaction soft-deleted and audited replacement logged.');
    await fetchDashboard();
  } catch (err) {
    showToast(err.message, true);
  }
});

document.getElementById('budgetForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  const payload = {
    user_id: currentUserId,
    category_id: Number(document.getElementById('budCat').value),
    period_start: document.getElementById('budStart').value,
    period_end: document.getElementById('budEnd').value,
    target_amount: Number(document.getElementById('budTarget').value)
  };
  try {
    if (payload.target_amount < 0) throw new Error('Rule 6 Violation: Budget target must be non-negative.');
    if (payload.period_end <= payload.period_start) throw new Error('Rule 6 Violation: period_end must be after period_start.');
    if (useLiveApi) {
      const res = await fetch('/api/budgets', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload) });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error);
    } else {
      const nextId = Math.max(0, ...localDb.budgets.map((b) => b.budget_id)) + 1;
      localDb.budgets.push({ budget_id: nextId, ...payload });
    }
    showToast('Budget saved.');
    await fetchDashboard();
  } catch (err) {
    showToast(err.message, true);
  }
});

document.getElementById('goalForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  const created = todayStr();
  const payload = {
    user_id: currentUserId,
    goal_name: document.getElementById('goalName').value.trim(),
    target_amount: Number(document.getElementById('goalTarget').value),
    current_saved: Number(document.getElementById('goalSaved').value || 0),
    created_date: created,
    target_date: document.getElementById('goalDate').value
  };
  try {
    if (payload.target_amount <= 0) throw new Error('Rule 9 Violation: Target amount must be positive.');
    if (payload.target_date <= payload.created_date) throw new Error('Rule 9 Violation: Target date must be after today.');
    if (useLiveApi) {
      const res = await fetch('/api/goals', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload) });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error);
    } else {
      const nextId = Math.max(0, ...localDb.goals.map((g) => g.goal_id)) + 1;
      localDb.goals.push({ goal_id: nextId, ...payload, status: 'Active' });
    }
    e.target.reset();
    showToast('Savings goal created.');
    await fetchDashboard();
  } catch (err) {
    showToast(err.message, true);
  }
});

document.getElementById('recForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  const payload = {
    account_id: Number(document.getElementById('recAccount').value),
    category_id: Number(document.getElementById('recCategory').value),
    title: document.getElementById('recTitle').value.trim(),
    amount: Number(document.getElementById('recAmount').value),
    entry_type: 'Debit',
    frequency: document.getElementById('recFreq').value,
    next_due_date: document.getElementById('recDue').value
  };
  try {
    if (payload.amount <= 0) throw new Error('Rule 8 Violation: Amount must be positive.');
    if (payload.next_due_date <= todayStr()) throw new Error('Rule 8 Trigger: next_due_date must be strictly in the future.');
    if (useLiveApi) {
      const res = await fetch('/api/recurrences', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload) });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error);
    } else {
      const nextId = Math.max(0, ...localDb.recurrences.map((r) => r.recurrence_id)) + 1;
      localDb.recurrences.push({ recurrence_id: nextId, ...payload, is_active: 1 });
    }
    e.target.reset();
    showToast('Recurring bill scheduled.');
    await fetchDashboard();
  } catch (err) {
    showToast(err.message, true);
  }
});

async function init() {
  document.getElementById('txDate').value = '2026-11-25';
  document.getElementById('trDate').value = '2026-11-25';
  document.getElementById('budStart').value = '2026-12-01';
  document.getElementById('budEnd').value = '2026-12-31';

  let users = localDb.users;
  if (location.protocol.startsWith('http')) {
    try {
      const health = await fetch('/api/health');
      if (health.ok) {
        const res = await fetch('/api/users');
        if (res.ok) {
          users = await res.json();
          useLiveApi = true;
        }
      }
    } catch {
      useLiveApi = false;
    }
  }

  document.getElementById('modePill').textContent = useLiveApi
    ? 'Live Mode: Express + MySQL 8.0'
    : 'Demo Mode: Offline Seed Dataset';

  const sel = document.getElementById('userSelect');
  sel.innerHTML = users.map((u) => `<option value="${u.user_id}">${u.full_name} (@${u.username})</option>`).join('');
  currentUserId = users[0].user_id;
  sel.addEventListener('change', async () => {
    currentUserId = Number(sel.value);
    await fetchDashboard();
  });

  await fetchDashboard();
}

init();
