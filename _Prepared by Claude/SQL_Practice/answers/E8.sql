-- ==========================================================================
--  E8   ·   schema: cascade_demo   ·   written answer (not auto-graded)
-- --------------------------------------------------------------------------
--  Run the three-way ON DELETE comparison from A16 and tabulate the result.
-- --------------------------------------------------------------------------
--  Tables in schema cascade_demo  (* = primary key)
--    employees_cascade(emp_id*, name, mgr_id)
--    employees_restrict(emp_id*, name, mgr_id)
--    employees_setnull(emp_id*, name, mgr_id)
--    managers_c(mgr_id*, name)
--    managers_r(mgr_id*, name)
--    managers_s(mgr_id*, name)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py E8 --show
-- ==========================================================================

SET search_path TO cascade_demo;

-- your answer below:
