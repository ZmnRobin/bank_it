-- ==========================================================================
--  B7   ·   schema: payroll   ·   auto-graded
-- --------------------------------------------------------------------------
--  List every department with the number of employees in it, INCLUDING
--  DEPARTMENTS THAT HAVE NONE.
--
--  >> COUNT(*) returns 1 for an empty department, COUNT(column) returns
--     0. Know which and why.
-- --------------------------------------------------------------------------
--  Tables in schema payroll  (* = primary key)
--    department(department_id*, department_name)
--    employees(employee_id*, name, salary, department_id, mgrid,
--      hire_date, email)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py B7 --show
-- ==========================================================================

SET search_path TO payroll;

-- your answer below:
