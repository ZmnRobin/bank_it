-- ==========================================================================
--  A4   ·   schema: petsociety   ·   auto-graded
-- --------------------------------------------------------------------------
--  Officer IT 2024, Q15
--
--     Animals(ID, Name, PrevOwner, DateAdmitted, Type)
--     Adopter(PSIN, Name, Address, OtherAnimals)
--     Adoption(AnimalID, PSIN, AdoptDate, chipNo)
--  Give an SQL query that lists the total number of adoptions on JUNE 30,
--  2024 for each animal type.
--
--  >> Decide before writing: what am I counting, what am I grouping by,
--     which table does each column live in, and is Adopter needed at
--     all?
-- --------------------------------------------------------------------------
--  Tables in schema petsociety  (* = primary key)
--    adopter(psin*, name, address, otheranimals)
--    adoption(animalid*, psin*, adoptdate, chipno)
--    animals(id*, name, prevowner, dateadmitted, type)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py A4 --show
-- ==========================================================================

SET search_path TO petsociety;

-- your answer below:
