-- ==========================================================================
--  B5   ·   schema: joindemo   ·   auto-graded
-- --------------------------------------------------------------------------
--  The same two columns, using a CROSS JOIN — every combination, with no ON
--  clause.
--
--  >> 4 × 3 = 12 rows. This is also what you get by accident from FROM
--     emp, dept with the join condition forgotten — the classic runaway
--     query.
-- --------------------------------------------------------------------------
--  Tables in schema joindemo  (* = primary key)
--    dept(deptid*, deptname)
--    emp(empid*, name, deptid, mgrid)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py B5 --show
-- ==========================================================================

SET search_path TO joindemo;

-- your answer below:
