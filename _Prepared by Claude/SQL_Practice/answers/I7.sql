-- ==========================================================================
--  I7   ·   schema: library   ·   auto-graded
-- --------------------------------------------------------------------------
--  For each member type, the average number of days a book is kept
--  (returned issues only).
-- --------------------------------------------------------------------------
--  Tables in schema library  (* = primary key)
--    author(author_id*, name, country)
--    book(book_id*, title, author_id, isbn, category, copies)
--    issue(issue_id*, book_id, member_id, issue_date, due_date,
--      return_date)
--    member(member_id*, name, member_type, joined_on)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py I7 --show
-- ==========================================================================

SET search_path TO library;

-- your answer below:
