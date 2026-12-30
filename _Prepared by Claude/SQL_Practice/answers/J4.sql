-- ==========================================================================
--  J4   ·   schema: movies   ·   auto-graded   ·   ROW ORDER MATTERS
-- --------------------------------------------------------------------------
--  List every movie with a comma-separated list of its genres, so you can
--  see why the rom-com answer is 2 and not 4.
-- --------------------------------------------------------------------------
--  Tables in schema movies  (* = primary key)
--    genres(gid*, genre)
--    hasgenre(gid*, mid*)
--    hasrole(pid*, mid*, role)
--    movies(mid*, title, year)
--    people(pid*, name)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py J4 --show
-- ==========================================================================

SET search_path TO movies;

-- your answer below:
