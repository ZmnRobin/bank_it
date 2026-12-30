-- ==========================================================================
--  J1   ·   schema: petsociety   ·   auto-graded
-- --------------------------------------------------------------------------
--  In B13 you used COUNT(something). Write BOTH versions side by side in
--  one query — COUNT(*) and COUNT(ad.animalid) — grouped by type, and point
--  at the Rabbit row.
-- --------------------------------------------------------------------------
--  Tables in schema petsociety  (* = primary key)
--    adopter(psin*, name, address, otheranimals)
--    adoption(animalid*, psin*, adoptdate, chipno)
--    animals(id*, name, prevowner, dateadmitted, type)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py J1 --show
-- ==========================================================================

SET search_path TO petsociety;

-- your answer below:
