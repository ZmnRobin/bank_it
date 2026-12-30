-- ==========================================================================
--  C4   ·   schema: empflat   ·   auto-graded
-- --------------------------------------------------------------------------
--  Average salary per department — but notice what happens to the Finance
--  department, which has an employee with a NULL salary. State whether AVG
--  treats that NULL as zero, and prove it by also returning
--  SUM(salary)/COUNT(*) next to AVG(salary).
-- --------------------------------------------------------------------------
--  Tables in schema empflat  (* = primary key)
--    employee(empid*, name, department, salary)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py C4 --show
-- ==========================================================================

SET search_path TO empflat;

-- your answer below:
