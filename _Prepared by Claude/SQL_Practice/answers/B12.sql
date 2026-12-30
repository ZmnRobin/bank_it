-- ==========================================================================
--  B12   ·   schema: petsociety   ·   auto-graded   ·   ROW ORDER MATTERS
-- --------------------------------------------------------------------------
--  Three-table join: for every adoption, show the adopter's name, the
--  animal's name and its type, ordered by adopter name.
-- --------------------------------------------------------------------------
--  Tables in schema petsociety  (* = primary key)
--    adopter(psin*, name, address, otheranimals)
--    adoption(animalid*, psin*, adoptdate, chipno)
--    animals(id*, name, prevowner, dateadmitted, type)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py B12 --show
-- ==========================================================================

SET search_path TO petsociety;

-- your answer below:
