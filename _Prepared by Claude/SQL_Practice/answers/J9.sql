-- ==========================================================================
--  J9   ·   schema: empflat   ·   auto-graded   ·   ROW ORDER MATTERS
-- --------------------------------------------------------------------------
--  Return every department including the NULL one, with its employee count.
--  Show that GROUP BY department keeps NULL as its own group, and that
--  WHERE department = NULL returns nothing while WHERE department IS NULL
--  works.
-- --------------------------------------------------------------------------
--  Tables in schema empflat  (* = primary key)
--    employee(empid*, name, department, salary)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py J9 --show
-- ==========================================================================

SET search_path TO empflat;

-- your answer below:
