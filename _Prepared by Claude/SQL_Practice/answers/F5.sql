-- ==========================================================================
--  F5   ·   schema: bank   ·   written answer (not auto-graded)
-- --------------------------------------------------------------------------
--  Run EXPLAIN SELECT * FROM bank.transactions WHERE EXTRACT(YEAR FROM
--  txn_date) = 2026; Does it use your index? Rewrite it so that it can, and
--  explain the principle.
--
--  >> Wrapping an indexed column in a function defeats the index. This
--     is the concrete example behind "does indexing always make
--     applications faster?".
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
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py F5 --show
-- ==========================================================================

SET search_path TO bank;

-- your answer below:
