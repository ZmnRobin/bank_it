-- ==========================================================================
--  A11   ·   schema: mnchain   ·   auto-graded
-- --------------------------------------------------------------------------
--  Question Bank Final, Q8(A)
--
--     S(sid, A)   T(tid, B)   U(uid, C)
--     R(sid, tid, D)  -- M:N between S and T
--     Q(tid, uid, E)  -- M:N between T and U
--  Write an SQL query that returns all records of the form sid, uid where
--  the S-record and the U-record are related through R and Q. USE SELECT
--  AND NOT SELECT DISTINCT.
--
--  >> The instruction about DISTINCT is a hint: duplicates will appear.
--     Work out which pair repeats and why before you run it.
-- --------------------------------------------------------------------------
--  Tables in schema mnchain  (* = primary key)
--    q(tid*, uid*, e)
--    r(sid*, tid*, d)
--    s(sid*, a)
--    t(tid*, b)
--    u(uid*, c)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py A11 --show
-- ==========================================================================

SET search_path TO mnchain;

-- your answer below:
