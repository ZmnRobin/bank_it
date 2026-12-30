-- ==========================================================================
--  A1   ·   schema: students   ·   auto-graded
-- --------------------------------------------------------------------------
--  Officer IT 09.05.2026, Q10(I) — 5 marks
--
--  Consider a STUDENTS table with attributes StudentID, Name, Department,
--  Marks. Write an SQL query to display ONLY StudentID, Name and Marks for
--  students scoring MORE THAN 80 marks.
--
--  >> Read "only" and "more than" literally. Two marks hide in those two
--     words.
-- --------------------------------------------------------------------------
--  Tables in schema students  (* = primary key)
--    students(studentid*, name, department, marks)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py A1 --show
-- ==========================================================================

SET search_path TO students;

-- your answer below:
SELECT studentid, name, marks
FROM   students
WHERE  marks > 80;
