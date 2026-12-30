-- ==========================================================================
--  C2   ·   schema: empflat   ·   auto-graded
-- --------------------------------------------------------------------------
--  Return COUNT(*), COUNT(salary) and COUNT(department) side by side.
--  Explain the difference in one line.
--
--  >> Two employees have a NULL salary and one has no department.
--     COUNT(*) counts rows; COUNT(column) ignores NULLs. This single
--     fact is worth a mark in several questions.
-- --------------------------------------------------------------------------
--  Tables in schema empflat  (* = primary key)
--    employee(empid*, name, department, salary)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py C2 --show
-- ==========================================================================

SET search_path TO empflat;

-- your answer below:
