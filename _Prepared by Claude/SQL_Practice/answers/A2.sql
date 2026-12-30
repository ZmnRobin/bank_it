-- ==========================================================================
--  A2   ·   schema: students   ·   auto-graded
-- --------------------------------------------------------------------------
--  Officer IT 09.05.2026, Q10(II) — 5 marks
--
--  Write an SQL query to count how many students scored more than 80 marks
--  in EACH Department.
--
--  >> "In each" always means GROUP BY. Be ready to say in one line why
--     the 80-mark test is WHERE and not HAVING.
-- --------------------------------------------------------------------------
--  Tables in schema students  (* = primary key)
--    students(studentid*, name, department, marks)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py A2 --show
-- ==========================================================================

SET search_path TO students;

-- your answer below:

SELECT department, COUNT(*) AS num_students
FROM   students
WHERE  marks > 80
