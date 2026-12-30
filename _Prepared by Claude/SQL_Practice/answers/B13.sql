-- ==========================================================================
--  B13   ·   schema: petsociety   ·   auto-graded
-- --------------------------------------------------------------------------
--  List EVERY animal type with its number of adoptions, including types
--  with ZERO adoptions.
--
--  >> Reverse the join direction from A4 and count the right column.
-- --------------------------------------------------------------------------
--  Tables in schema petsociety  (* = primary key)
--    adopter(psin*, name, address, otheranimals)
--    adoption(animalid*, psin*, adoptdate, chipno)
--    animals(id*, name, prevowner, dateadmitted, type)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py B13 --show
-- ==========================================================================

SET search_path TO petsociety;

-- your answer below:
