-- ==========================================================================
--  A16   ·   schema: cascade_demo   ·   written answer (not auto-graded)
-- --------------------------------------------------------------------------
--  Past paper
--
--  A Managers table and an Employees table; Employees references Managers
--  by foreign key with ON DELETE CASCADE. (a) Explain the clause in simple
--  English. (b) If you delete one Manager, what happens automatically? (c)
--  Why is this dangerous in banking, and what is the best practice?
--
--  Then delete manager 1 from each of managers_c, managers_r and managers_s
--  in turn (roll back between runs) and record what happens to
--  employees_cascade, employees_restrict and employees_setnull
--  respectively.
-- --------------------------------------------------------------------------
--  Tables in schema cascade_demo  (* = primary key)
--    employees_cascade(emp_id*, name, mgr_id)
--    employees_restrict(emp_id*, name, mgr_id)
--    employees_setnull(emp_id*, name, mgr_id)
--    managers_c(mgr_id*, name)
--    managers_r(mgr_id*, name)
--    managers_s(mgr_id*, name)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py A16 --show
-- ==========================================================================

SET search_path TO cascade_demo;

-- your answer below:
