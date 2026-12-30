-- ==========================================================================
--  A10   ·   schema: sales   ·   auto-graded
-- --------------------------------------------------------------------------
--  SO IT — Question Bank
--
--  Relation Sales(sales_id, salesman, region, sale_amount, sale_date).
--  Display the region, the average sale amount and the total number of
--  sales for each region WHERE the average sale amount exceeds BDT 50,000
--  AND the total number of sales in that region is at least 5.
--
--  >> Both conditions are on the group, so both belong in HAVING. The
--     data is built so each condition eliminates a different region.
-- --------------------------------------------------------------------------
--  Tables in schema sales  (* = primary key)
--    sales(sales_id*, salesman, region, sale_amount, sale_date)
-- ==========================================================================
--  Run: Ctrl+Alt+R     Grade: Ctrl+Shift+B     Answer: python check.py A10 --show
-- ==========================================================================

SET search_path TO sales;

-- your answer below:
