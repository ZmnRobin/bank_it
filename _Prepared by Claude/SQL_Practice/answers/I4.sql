-- ==========================================================================
--  I4   ·   schema: library   ·   auto-graded
-- --------------------------------------------------------------------------
--  Issues that were returned LATE, with how many days late.
-- --------------------------------------------------------------------------
--  Tables in schema library  (* = primary key)
--    author(author_id*, name, country)
--    book(book_id*, title, author_id, isbn, category, copies)
--    issue(issue_id*, book_id, member_id, issue_date, due_date,
--      return_date)
--    member(member_id*, name, member_type, joined_on)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py I4 --show
-- ==========================================================================

SET search_path TO library;

-- your answer below:
