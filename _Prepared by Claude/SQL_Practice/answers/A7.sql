-- ==========================================================================
--  A7   ·   schema: payroll   ·   auto-graded
-- --------------------------------------------------------------------------
--  Officer IT 14.10.2023, Q1
--
--  Analyse this code, then write the version that actually runs:
--
--     SELECT department_name, AVG(salary) as average_salary
--     FROM employees
--     JOIN department d ON e.department_id = d.department_id
--     WHERE salary > (SELECT AVG(salary) FROM employees )
--     GROUP BY department_name
--     HAVING COUNT(*) > 2
--     ORDER BY average_salary desc
--
--  >> There is a real defect in the printed query. Finding it is the
--     highest-value thing you can write. Your corrected query must
--     return ZERO ROWS against this data — trace why, and say so.
-- --------------------------------------------------------------------------
--  Tables in schema payroll  (* = primary key)
--    department(department_id*, department_name)
--    employees(employee_id*, name, salary, department_id, mgrid,
--      hire_date, email)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py A7 --show
-- ==========================================================================

SET search_path TO payroll;

-- your answer below:
