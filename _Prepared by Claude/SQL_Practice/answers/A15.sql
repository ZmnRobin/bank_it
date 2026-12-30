-- ==========================================================================
--  A15   ·   schema: bank   ·   written answer (not auto-graded)
-- --------------------------------------------------------------------------
--  Past paper — consistency / CHECK
--
--  A savings account balance must never fall below zero. Which ACID
--  property is this, and write the exact constraint clause that enforces
--  it. Then prove it: run an UPDATE that would make account 104 negative
--  and show the error.
-- --------------------------------------------------------------------------
--  Tables in schema bank  (* = primary key)
--    account(acc_no*, cust_id, branch_code, acc_type, balance,
--      opened_on, status)
--    audit_log(audit_id*, table_name, acc_no, old_balance, new_balance,
--      changed_by, changed_at)
--    branch(branch_code*, branch_name, city, assets)
--    customer(cust_id*, name, nid, phone, city, opened_on)
--    employee(emp_id*, name, designation, branch_code, salary, mgr_id,
--      joined_on, email)
--    loan(loan_no*, cust_id, branch_code, loan_type, amount,
--      disbursed_on, status)
--    transactions(txn_id*, acc_no, txn_date, txn_type, amount, narration)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py A15 --show
-- ==========================================================================

SET search_path TO bank;

-- your answer below:
