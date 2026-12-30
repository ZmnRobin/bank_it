-- ==========================================================================
--  E4   ·   schema: bank   ·   written answer (not auto-graded)
-- --------------------------------------------------------------------------
--  Add a column last_txn_date DATE to bank.account, then add a named CHECK
--  constraint ensuring acc_type is one of the four allowed values (it
--  already exists — write it as if it did not, and say what error you get).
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
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py E4 --show
-- ==========================================================================

SET search_path TO bank;

-- your answer below:
