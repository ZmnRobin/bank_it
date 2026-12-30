-- ==========================================================================
--  B3   ·   schema: joindemo   ·   auto-graded
-- --------------------------------------------------------------------------
--  The same two columns, using a RIGHT JOIN so that every department is
--  kept even when it has no employees.
--
--  >> Audit must appear, with NULL in the name column.
-- --------------------------------------------------------------------------
--  Tables in schema joindemo  (* = primary key)
--    dept(deptid*, deptname)
--    emp(empid*, name, deptid, mgrid)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py B3 --show
-- ==========================================================================

SET search_path TO joindemo;

-- your answer below:
