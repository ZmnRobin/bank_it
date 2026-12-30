-- ==========================================================================
--  B2   ·   schema: joindemo   ·   auto-graded
-- --------------------------------------------------------------------------
--  The same two columns, using a LEFT JOIN so that every employee is kept
--  even when they have no department.
--
--  >> Sumi must appear, with NULL in the department column.
-- --------------------------------------------------------------------------
--  Tables in schema joindemo  (* = primary key)
--    dept(deptid*, deptname)
--    emp(empid*, name, deptid, mgrid)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py B2 --show
-- ==========================================================================

SET search_path TO joindemo;

-- your answer below:
