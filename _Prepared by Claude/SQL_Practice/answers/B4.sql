-- ==========================================================================
--  B4   ·   schema: joindemo   ·   auto-graded
-- --------------------------------------------------------------------------
--  The same two columns, using a FULL OUTER JOIN — everything from both
--  sides.
--
--  >> Both Sumi and Audit must appear. Worth knowing: MySQL and SQLite
--     have no FULL OUTER JOIN and emulate it as LEFT JOIN UNION RIGHT
--     JOIN.
-- --------------------------------------------------------------------------
--  Tables in schema joindemo  (* = primary key)
--    dept(deptid*, deptname)
--    emp(empid*, name, deptid, mgrid)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py B4 --show
-- ==========================================================================

SET search_path TO joindemo;

-- your answer below:
