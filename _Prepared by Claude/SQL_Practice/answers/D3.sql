-- ==========================================================================
--  D3   ·   schema: bank   ·   auto-graded
-- --------------------------------------------------------------------------
--  List employees who earn more than the average salary OF THEIR OWN
--  BRANCH. (Correlated.)
--
--  >> D2 and D3 differ by one line. Examiners switch between them
--     precisely because candidates confuse them. Know which is
--     correlated and why it is slower.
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
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py D3 --show
-- ==========================================================================

SET search_path TO bank;

-- your answer below:
