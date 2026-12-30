-- ==========================================================================
--  A13   ·   schema: movies   ·   auto-graded
-- --------------------------------------------------------------------------
--  Question Bank Final, Q5
--
--     Movies(mid, title, year)   People(pid, name)   Genres(gid, genre)
--     HasRole(pid, mid, role)    HasGenre(gid, mid)
--  Write an SQL query to return the NUMBER OF MOVIES THAT ARE ROMANTIC
--  COMEDIES.
--
--  >> A romantic comedy has both genres. The data contains a comedy-only
--     film and a romance-plus-drama film specifically to catch a
--     single-join answer. The correct answer is a single number.
-- --------------------------------------------------------------------------
--  Tables in schema movies  (* = primary key)
--    genres(gid*, genre)
--    hasgenre(gid*, mid*)
--    hasrole(pid*, mid*, role)
--    movies(mid*, title, year)
--    people(pid*, name)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py A13 --show
-- ==========================================================================

SET search_path TO movies;

-- your answer below:
