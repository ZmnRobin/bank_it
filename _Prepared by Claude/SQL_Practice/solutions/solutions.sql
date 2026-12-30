-- ===========================================================================
--  REFERENCE SOLUTIONS  ·  Bank IT SQL Practice
--
--  Each block is tagged for check.py. Do not reformat the tag lines.
--    * id      -> problem id, matches answers/<id>.sql
--    * schema  -> search_path used when running it
--    * ordered -> yes = row order is part of the answer; no = compared as a set
--    * mode    -> auto = graded by result set; manual = read the model answer
--
--  DO NOT READ THIS FILE WHILE PRACTISING. Write the query on paper, type it
--  into answers/<id>.sql, run check.py, and only then come here.
-- ===========================================================================


-- ======================= SECTION A — PAST PAPERS ===========================

-- @id A1
-- @schema students
-- @ordered no
-- @mode auto
-- "display only ... more than 80": a projection plus a row filter. SELECT *
-- loses the mark because it also returns Department. ">= 80" loses it too --
-- Mukul sits on exactly 80 and must NOT appear.
SELECT studentid, name, marks
FROM   students
WHERE  marks > 80;
-- @end

-- @id A2
-- @schema students
-- @ordered no
-- @mode auto
-- "in each Department" = GROUP BY. The 80-mark test is a condition on an
-- individual student, so it is a row filter: WHERE, evaluated before grouping.
SELECT   department, COUNT(*) AS number_of_students
FROM     students
WHERE    marks > 80
GROUP BY department;
-- @end

-- @id A3
-- @schema students
-- @ordered no
-- @mode auto
-- WHERE filters rows, HAVING filters groups. Both in one query.
SELECT   department, COUNT(*) AS number_of_students
FROM     students
WHERE    marks > 80
GROUP BY department
HAVING   COUNT(*) > 1;
-- @end

-- @id A4
-- @schema petsociety
-- @ordered no
-- @mode auto
-- Counting adoptions -> row source is adoption. Grouping by Type, which lives
-- in animals -> one join. Adopter is deliberately NOT joined: nothing is asked
-- about adopters, and an unnecessary join can duplicate rows and corrupt a count.
SELECT   a.type,
         COUNT(*) AS total_adoptions
FROM     adoption ad
JOIN     animals  a ON ad.animalid = a.id
WHERE    ad.adoptdate = DATE '2024-06-30'
GROUP BY a.type;
-- @end

-- @id A5
-- @schema empdept
-- @ordered no
-- @mode auto
-- Step 1: Name is in EMPLOYEES, 'IT' is in DEPARTMENTS -> must combine.
-- Step 2: the link is DeptID (PK of DEPARTMENTS, FK in EMPLOYEES).
-- Step 3: restrict to DeptName = 'IT'.   Step 4: project Name only.
SELECT e.name
FROM   employees e
JOIN   departments d ON e.deptid = d.deptid
WHERE  d.deptname = 'IT';
-- @end

-- @id A6
-- @schema empdept
-- @ordered no
-- @mode auto
-- Same result. Prefer the join: the optimiser handles joins better and the
-- join form extends naturally if you later need columns from DEPARTMENTS.
SELECT name
FROM   employees
WHERE  deptid IN (SELECT deptid FROM departments WHERE deptname = 'IT');
-- @end

-- @id A7
-- @schema payroll
-- @ordered no
-- @mode auto
-- THE DEFECT: the printed query writes "FROM employees" with no alias but the
-- join condition says e.department_id. The alias e is never defined, so it
-- fails with "invalid reference / missing FROM-clause entry for table e".
-- Secondary defect: salary and department_name are unqualified throughout.
-- Corrected, and it returns ZERO ROWS against this data:
--   company-wide AVG = 565000/7 = 80714.29
--   above-average earners: IT 2 (90000, 85000), HR 1 (95000), Finance 2 (88000, 87000)
--   HAVING COUNT(*) > 2 keeps none of them.
-- COUNT(*) counts only the rows that survived WHERE, not all employees.
SELECT   d.department_name, AVG(e.salary) AS average_salary
FROM     employees  e
JOIN     department d ON e.department_id = d.department_id
WHERE    e.salary > (SELECT AVG(salary) FROM employees)
GROUP BY d.department_name
HAVING   COUNT(*) > 2
ORDER BY average_salary DESC;
-- @end

-- @id A8
-- @schema payroll
-- @ordered no
-- @mode auto
-- With > 1, IT and Finance each keep two above-average earners. Both average
-- 87500 -- a tie, which is why row order here is not part of the answer.
SELECT   d.department_name, AVG(e.salary) AS average_salary
FROM     employees  e
JOIN     department d ON e.department_id = d.department_id
WHERE    e.salary > (SELECT AVG(salary) FROM employees)
GROUP BY d.department_name
HAVING   COUNT(*) > 1
ORDER BY average_salary DESC;
-- @end

-- @id A9
-- @schema empflat
-- @ordered no
-- @mode auto
-- "one record for each department" = GROUP BY department, no WHERE needed.
-- Note Finance: COUNT(*) is 3 but AVG uses only the 2 non-NULL salaries.
SELECT   department,
         COUNT(*)    AS total_employees,
         AVG(salary) AS average_salary
FROM     employee
GROUP BY department;
-- @end

-- @id A10
-- @schema sales
-- @ordered no
-- @mode auto
-- Both conditions are on the GROUP, so both go in HAVING -- neither can be
-- written in WHERE, because aggregates do not exist until after grouping.
SELECT   region,
         AVG(sale_amount) AS average_sale_amount,
         COUNT(*)         AS total_sales
FROM     sales
GROUP BY region
HAVING   AVG(sale_amount) > 50000
   AND   COUNT(*) >= 5;
-- @end

-- @id A11
-- @schema mnchain
-- @ordered no
-- @mode auto
-- S-R-T-Q-U. sid and uid already sit in R and Q, so S, T and U need not be
-- joined at all -- the foreign keys guarantee the records exist.
-- (1,100) appears TWICE: s=1 reaches u=100 through t=10 and again through
-- t=11. That is why the paper forbids DISTINCT. 7 rows.
SELECT r.sid, q.uid
FROM   r
JOIN   q ON r.tid = q.tid;
-- @end

-- @id A12
-- @schema mnchain
-- @ordered no
-- @mode auto
-- Now S and U must be joined, because A and C are their non-key attributes.
SELECT s.a, u.c
FROM   s
JOIN   r ON s.sid = r.sid
JOIN   q ON r.tid = q.tid
JOIN   u ON q.uid = u.uid;
-- @end

-- @id A13
-- @schema movies
-- @ordered no
-- @mode auto
-- A romantic comedy has BOTH genres. Keep the two genre rows, group by movie,
-- and demand that both survived: COUNT(DISTINCT genre) = 2. Answer: 2.
-- (Laugh Out Loud is comedy only; Second Chance is romance + drama. A single
--  join with "genre IN ('Romance','Comedy')" would wrongly count 4.)
SELECT COUNT(*) AS romantic_comedies
FROM (
    SELECT   hg.mid
    FROM     hasgenre hg
    JOIN     genres   g ON hg.gid = g.gid
    WHERE    g.genre IN ('Romance', 'Comedy')
    GROUP BY hg.mid
    HAVING   COUNT(DISTINCT g.genre) = 2
) rom_com;
-- @end

-- @id A14
-- @schema sandbox
-- @mode manual
-- Primary key: Roll Number. It is unique by definition, never NULL, stable
-- (it never changes for the life of the student) and short. Email is unique
-- but changes, so it is an ALTERNATE key, not the primary key.
CREATE TABLE sandbox.student (
    roll_number    INT          PRIMARY KEY,   -- unique, non-null, stable
    name           VARCHAR(100) NOT NULL,      -- variable-length text
    department     VARCHAR(50)  NOT NULL,
    email          VARCHAR(100) UNIQUE,        -- alternate key
    admission_date DATE         NOT NULL       -- date only, no time component
);
-- @end

-- @id A15
-- @schema bank
-- @mode manual
-- The property is CONSISTENCY: a transaction may only move the database from
-- one valid state to another, and "balance >= 0" is part of what valid means.
-- The clause:
--     balance NUMERIC(15,2) NOT NULL
--         CONSTRAINT chk_balance_non_negative CHECK (balance >= 0)
-- Proof (account 104 holds 42,000):
UPDATE bank.account SET balance = balance - 999999 WHERE acc_no = 104;
-- ERROR: new row for relation "account" violates check constraint
--        "chk_balance_non_negative"
-- The UPDATE is rejected whole; the row is untouched. Enforced by the DBMS,
-- so no application -- and no SQL injection -- can bypass it.
-- @end

-- @id A16
-- @schema cascade_demo
-- @mode manual
-- (a) "If the parent row is deleted, delete every child row that references it."
--     Deleting a Manager deletes that manager's Employees automatically.
-- (b) DELETE FROM managers_c WHERE mgr_id = 1  removes manager Karim AND
--     Employee A and Employee B, in one statement, with no warning.
-- (c) Dangerous in banking because: silent unbounded mass deletion; destruction
--     of financial and audit history; regulatory breach (Bangladesh Bank requires
--     transaction records be retained); loss of the audit trail that would prove
--     fraud; no confirmation step and no easy recovery; and referential logic
--     that does not match business logic -- an employee does not cease to exist
--     when their manager leaves.
--     Best practice: ON DELETE RESTRICT (or NO ACTION) so the delete is refused;
--     or ON DELETE SET NULL so the child survives orphaned; or a soft delete
--     (is_active flag / closed_date) so nothing is ever physically removed;
--     archive before delete; restrict DELETE rights by role; and audit triggers.
--
-- The experiment -- run each inside a transaction and roll back:
BEGIN;
  DELETE FROM cascade_demo.managers_c WHERE mgr_id = 1;
  SELECT * FROM cascade_demo.employees_cascade ORDER BY emp_id;
  -- Employees A and B are GONE. C and D remain.
ROLLBACK;
-- employees_restrict: the DELETE itself fails --
--   ERROR: update or delete on table "managers" violates foreign key
--          constraint on table "employees_restrict"
-- employees_setnull: the DELETE succeeds and A and B survive with mgr_id NULL.
-- @end


-- ============================ SECTION B — JOINS =============================

-- @id B1
-- @schema joindemo
-- @ordered no
-- @mode auto
-- 3 rows. Sumi dropped (no matching dept), Audit dropped (no matching employee).
SELECT e.name, d.deptname
FROM   emp e INNER JOIN dept d ON e.deptid = d.deptid;
-- @end

-- @id B2
-- @schema joindemo
-- @ordered no
-- @mode auto
-- 4 rows. Every employee kept; Sumi gets NULL for deptname.
SELECT e.name, d.deptname
FROM   emp e LEFT JOIN dept d ON e.deptid = d.deptid;
-- @end

-- @id B3
-- @schema joindemo
-- @ordered no
-- @mode auto
-- 4 rows. Every department kept; Audit gets NULL for name.
SELECT e.name, d.deptname
FROM   emp e RIGHT JOIN dept d ON e.deptid = d.deptid;
-- @end

-- @id B4
-- @schema joindemo
-- @ordered no
-- @mode auto
-- 5 rows = 3 matched + Sumi + Audit. MySQL and SQLite have no FULL OUTER JOIN;
-- there it is emulated as LEFT JOIN UNION RIGHT JOIN.
SELECT e.name, d.deptname
FROM   emp e FULL OUTER JOIN dept d ON e.deptid = d.deptid;
-- @end

-- @id B5
-- @schema joindemo
-- @ordered no
-- @mode auto
-- 4 x 3 = 12 rows, no ON clause. This is also what you get by accident from
-- "FROM emp, dept" with the join condition forgotten -- the runaway query.
SELECT e.name, d.deptname
FROM   emp e CROSS JOIN dept d;
-- @end

-- @id B6
-- @schema joindemo
-- @ordered no
-- @mode auto
-- Two aliases for one table. LEFT keeps Rahim, who has no manager above him.
SELECT e.name AS employee, m.name AS manager
FROM   emp e LEFT JOIN emp m ON e.mgrid = m.empid;
-- @end

-- @id B7
-- @schema payroll
-- @ordered no
-- @mode auto
-- COUNT(e.employee_id), not COUNT(*): the LEFT JOIN manufactures one all-NULL
-- row for Audit, and COUNT(*) would count that row as 1. COUNT(column)
-- ignores NULLs and correctly reports 0.
SELECT   d.department_name, COUNT(e.employee_id) AS employee_count
FROM     department d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_name;
-- @end

-- @id B8
-- @schema bank
-- @ordered no
-- @mode auto
-- The anti-join pattern: LEFT JOIN, then keep only the rows where the right
-- side failed to match.
SELECT c.name
FROM   customer c
LEFT JOIN account a ON c.cust_id = a.cust_id
WHERE  a.cust_id IS NULL;
-- @end

-- @id B9
-- @schema bank
-- @ordered no
-- @mode auto
SELECT b.branch_code, b.branch_name
FROM   branch b
LEFT JOIN account a ON b.branch_code = a.branch_code
WHERE  a.branch_code IS NULL;
-- @end

-- @id B10
-- @schema bank
-- @ordered no
-- @mode auto
SELECT a.acc_no
FROM   account a
LEFT JOIN transactions t ON a.acc_no = t.acc_no
WHERE  t.acc_no IS NULL;
-- @end

-- @id B11
-- @schema bank
-- @ordered no
-- @mode auto
-- DISTINCT is needed because a customer may hold several accounts.
SELECT DISTINCT c.name
FROM   customer c
JOIN   account a ON c.cust_id = a.cust_id
WHERE  NOT EXISTS (SELECT 1 FROM loan l WHERE l.cust_id = c.cust_id);
-- @end

-- @id B12
-- @schema petsociety
-- @ordered yes
-- @mode auto
SELECT   ap.name AS adopter_name,
         an.name AS animal_name,
         an.type
FROM     adoption ad
JOIN     adopter ap ON ad.psin     = ap.psin
JOIN     animals an ON ad.animalid = an.id
ORDER BY ap.name, an.name;
-- @end

-- @id B13
-- @schema petsociety
-- @ordered no
-- @mode auto
-- Reverse the join direction from A4: drive from animals so every type
-- survives, and count the adoption column so Rabbit scores 0, not 1.
SELECT   an.type, COUNT(ad.animalid) AS total_adoptions
FROM     animals an
LEFT JOIN adoption ad ON an.id = ad.animalid
GROUP BY an.type;
-- @end

-- @id B14
-- @schema bank
-- @ordered yes
-- @mode auto
SELECT   b.branch_name, e.name
FROM     branch b
LEFT JOIN employee e ON b.branch_code = e.branch_code
ORDER BY b.branch_name, e.name;
-- @end

-- @id B15
-- @schema bank
-- @ordered no
-- @mode auto
-- 8 customers x 10 accounts = 80 rows. This is the Cartesian product, also
-- called a cross join. It is the classic runaway query: always write the
-- join condition.
SELECT COUNT(*) AS cartesian_rows
FROM   customer, account;
-- @end


-- =============== SECTION C — AGGREGATES, GROUP BY, HAVING ==================

-- @id C1
-- @schema empflat
-- @ordered no
-- @mode auto
SELECT COUNT(*)    AS total_employees,
       SUM(salary) AS total_salary,
       AVG(salary) AS average_salary,
       MIN(salary) AS lowest_salary,
       MAX(salary) AS highest_salary
FROM   employee;
-- @end

-- @id C2
-- @schema empflat
-- @ordered no
-- @mode auto
-- 12, 11, 11. COUNT(*) counts ROWS. COUNT(column) counts NON-NULL VALUES in
-- that column: one salary is NULL (Imtiaz Ahmed) and one department is NULL
-- (Rezaul Karim), so each column counts 11 of the 12 rows.
SELECT COUNT(*)          AS count_star,
       COUNT(salary)     AS count_salary,
       COUNT(department) AS count_department
FROM   employee;
-- @end

-- @id C3
-- @schema empflat
-- @ordered yes
-- @mode auto
SELECT   department, ROUND(AVG(salary), 2) AS average_salary
FROM     employee
GROUP BY department
HAVING   AVG(salary) > 70000
ORDER BY average_salary DESC;
-- @end

-- @id C4
-- @schema empflat
-- @ordered no
-- @mode auto
-- AVG does NOT treat NULL as zero -- it ignores the row entirely, dividing by
-- the count of non-NULL values. For Finance: AVG = 183000/2 = 91500, whereas
-- SUM/COUNT(*) = 183000/3 = 61000. Different answers from the same data.
SELECT   department,
         AVG(salary)             AS avg_ignoring_nulls,
         SUM(salary) / COUNT(*)  AS sum_over_rowcount,
         COUNT(*)                AS rows_in_group,
         COUNT(salary)           AS non_null_salaries
FROM     employee
GROUP BY department;
-- @end

-- @id C5
-- @schema sales
-- @ordered yes
-- @mode auto
SELECT   TO_CHAR(sale_date, 'YYYY-MM') AS sale_month,
         SUM(sale_amount)              AS total_sales
FROM     sales
WHERE    sale_date >= DATE '2026-01-01'
  AND    sale_date <  DATE '2027-01-01'
GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
ORDER BY sale_month;
-- @end

-- @id C6
-- @schema bank
-- @ordered yes
-- @mode auto
SELECT   branch_code,
         COUNT(*)     AS num_accounts,
         SUM(balance) AS total_balance,
         AVG(balance) AS average_balance
FROM     account
GROUP BY branch_code
ORDER BY total_balance DESC;
-- @end

-- @id C7
-- @schema bank
-- @ordered no
-- @mode auto
-- WHERE filters rows before grouping (ACTIVE only); HAVING filters the groups
-- afterwards. Both clauses, each doing its own job.
SELECT   acc_type,
         COUNT(*)     AS num_accounts,
         SUM(balance) AS total_balance
FROM     account
WHERE    status = 'ACTIVE'
GROUP BY acc_type
HAVING   SUM(balance) > 200000;
-- @end

-- @id C8
-- @schema bank
-- @ordered yes
-- @mode auto
SELECT   TO_CHAR(txn_date, 'YYYY-MM') AS txn_month,
         txn_type,
         COUNT(*) AS num_transactions
FROM     transactions
WHERE    acc_no = 101
GROUP BY TO_CHAR(txn_date, 'YYYY-MM'), txn_type
ORDER BY txn_month, txn_type;
-- @end

-- @id C9
-- @schema bank
-- @ordered no
-- @mode auto
-- With no GROUP BY, the WHOLE TABLE is treated as a single group. HAVING then
-- tests that one group, and you get either one row or none.
SELECT SUM(balance) AS total_balance
FROM   account
HAVING SUM(balance) > 1000000;
-- @end

-- @id C10
-- @schema bank
-- @mode manual
-- ERROR: column "account.balance" must appear in the GROUP BY clause or be
--        used in an aggregate function
-- Why: GROUP BY collapses every branch into ONE row, but each branch holds
-- many different balances. The DBMS cannot decide which one to print, so it
-- refuses. Every column in SELECT must either be grouped by, or wrapped in an
-- aggregate. The two fixes:
SELECT branch_code, SUM(balance) AS total_balance   -- (1) aggregate it
FROM   bank.account GROUP BY branch_code;
SELECT branch_code, balance                         -- (2) group by it too
FROM   bank.account GROUP BY branch_code, balance;
-- @end


-- ========================= SECTION D — SUBQUERIES ==========================

-- @id D1
-- @schema bank
-- @ordered no
-- @mode auto
-- "The largest salary that is smaller than the largest salary." Works without
-- LIMIT, and works in every DBMS including those with no LIMIT clause.
SELECT MAX(salary) AS second_highest_salary
FROM   employee
WHERE  salary < (SELECT MAX(salary) FROM employee);
-- @end

-- @id D2
-- @schema bank
-- @ordered no
-- @mode auto
-- NON-CORRELATED: the subquery mentions no column of the outer query, so it
-- runs ONCE, producing one global average (91,583.33), and the outer query
-- uses that single value.
SELECT name, salary
FROM   employee
WHERE  salary > (SELECT AVG(salary) FROM employee);
-- @end

-- @id D3
-- @schema bank
-- @ordered no
-- @mode auto
-- CORRELATED: the subquery references e1.branch_code from the outer query, so
-- it cannot run alone and is re-evaluated once per outer row -- which is why
-- it is slower, and why an equivalent join is often preferred.
-- This is the question examiners alternate with D2.
SELECT e1.name, e1.branch_code, e1.salary
FROM   employee e1
WHERE  e1.salary > (SELECT AVG(e2.salary)
                    FROM   employee e2
                    WHERE  e2.branch_code = e1.branch_code);
-- @end

-- @id D4
-- @schema bank
-- @ordered no
-- @mode auto
SELECT name
FROM   customer
WHERE  cust_id IN (SELECT cust_id FROM account WHERE acc_type = 'FD');
-- @end

-- @id D5
-- @schema bank
-- @ordered no
-- @mode auto
-- EXISTS returns TRUE as soon as the subquery yields its first row and stops
-- looking. SELECT 1 is idiomatic: the value is never used, only its existence.
SELECT c.name
FROM   customer c
WHERE  EXISTS (SELECT 1 FROM account a
               WHERE a.cust_id = c.cust_id AND a.acc_type = 'FD');
-- @end

-- @id D5b
-- @schema bank
-- @ordered no
-- @mode auto
-- NOT EXISTS is the safe way to write "none of": unlike NOT IN it is immune
-- to NULLs in the subquery (see J2).
SELECT c.name
FROM   customer c
WHERE  NOT EXISTS (SELECT 1 FROM account a
                   WHERE a.cust_id = c.cust_id AND a.acc_type = 'FD');
-- @end

-- @id D6
-- @schema bank
-- @ordered no
-- @mode auto
-- > ALL means "greater than the MAXIMUM of the set". Cashiers earn 52000,
-- 52000 and 48000, so this is salary > 52000.
SELECT name, salary
FROM   employee
WHERE  salary > ALL (SELECT salary FROM employee WHERE designation = 'Cashier');
-- @end

-- @id D6b
-- @schema bank
-- @ordered no
-- @mode auto
-- > ANY means "greater than the MINIMUM of the set". Managers earn 120000 to
-- 150000, so this reduces to salary > 120000.
SELECT name, salary
FROM   employee
WHERE  salary > ANY (SELECT salary FROM employee WHERE designation = 'Manager');
-- @end

-- @id D7
-- @schema bank
-- @ordered no
-- @mode auto
-- A derived table: a subquery in FROM, treated as a temporary table. It MUST
-- be given an alias in PostgreSQL. Needed here because you cannot put an
-- aggregate of an aggregate in one level.
SELECT t.branch_code, t.avg_balance
FROM   (SELECT   branch_code, AVG(balance) AS avg_balance
        FROM     account
        GROUP BY branch_code) t
WHERE  t.avg_balance > (SELECT AVG(balance) FROM account);
-- @end

-- @id D8
-- @schema payroll
-- @ordered no
-- @mode auto
-- The find-duplicates pattern: group by the column that should be unique and
-- keep the groups bigger than one.
SELECT   email, COUNT(*) AS times_used
FROM     employees
GROUP BY email
HAVING   COUNT(*) > 1;
-- @end

-- @id D9
-- @schema bank
-- @ordered yes
-- @mode auto
-- LIMIT is PostgreSQL/MySQL. SQL Server uses SELECT TOP 3; Oracle uses
-- FETCH FIRST 3 ROWS ONLY. Say which dialect you are writing.
SELECT   name, salary
FROM     employee
ORDER BY salary DESC
LIMIT    3;
-- @end

-- @id D10
-- @schema bank
-- @ordered no
-- @mode auto
-- Safe here only because loan.cust_id is NOT NULL. See J2 for what happens
-- when the subquery can return a NULL.
SELECT name
FROM   customer
WHERE  cust_id NOT IN (SELECT cust_id FROM loan);
-- @end

-- @id D11
-- @schema bank
-- @ordered no
-- @mode auto
-- A scalar subquery in the SELECT list: one value per outer row. COALESCE
-- turns the NULL for a customer with no accounts into 0.
SELECT c.name,
       COALESCE((SELECT SUM(a.balance) FROM account a
                 WHERE a.cust_id = c.cust_id), 0) AS total_balance
FROM   customer c;
-- @end

-- @id D12
-- @schema movies
-- @ordered no
-- @mode auto
SELECT   p.name
FROM     hasrole hr
JOIN     people p ON hr.pid = p.pid
GROUP BY p.name
HAVING   COUNT(*) > 1;
-- @end


-- ================== SECTION E — DML, DDL AND CONSTRAINTS ===================

-- @id E1
-- @schema bank
-- @mode manual
-- Name the columns explicitly. "INSERT INTO account VALUES (...)" depends on
-- physical column order and breaks the moment anyone adds a column.
INSERT INTO bank.account (acc_no, cust_id, branch_code, acc_type, balance, opened_on, status)
VALUES (111, 7, 'DHK001', 'SAVINGS', 5000, CURRENT_DATE, 'ACTIVE');
-- @end

-- @id E2
-- @schema bank
-- @mode manual
-- Both statements belong in ONE transaction: the balance and the log must
-- agree, or neither should change. That is Atomicity.
BEGIN;
  UPDATE bank.account SET balance = balance - 5000 WHERE acc_no = 101;
  INSERT INTO bank.transactions (txn_id, acc_no, txn_date, txn_type, amount, narration)
  VALUES (21, 101, CURRENT_DATE, 'WITHDRAW', 5000, 'Cash withdrawal');
COMMIT;
-- Note "balance = balance - 5000", never "balance = 120000": read-modify-write
-- in the application loses concurrent updates.
-- @end

-- @id E3
-- @schema bank
-- @mode manual
-- CREATE TABLE ... (LIKE ...) copies the column definitions without the data.
CREATE TABLE bank.account_archive (LIKE bank.account INCLUDING DEFAULTS);
INSERT INTO bank.account_archive SELECT * FROM bank.account WHERE status = 'CLOSED';
-- BEFORE the DELETE, check two things:
--   1. Did the copy actually succeed? Compare the row counts first -- never
--      delete the only copy of anything on the assumption that it worked.
SELECT (SELECT COUNT(*) FROM bank.account WHERE status = 'CLOSED') AS source_rows,
       (SELECT COUNT(*) FROM bank.account_archive)                 AS copied_rows;
--   2. Do child rows reference these accounts? Here the DELETE succeeds,
--      because the only CLOSED account (110) happens to have no transactions:
DELETE FROM bank.account WHERE status = 'CLOSED';
--      But had it carried any, referential integrity would have refused it.
--      Prove the mechanism on an account that does have transactions:
--          DELETE FROM bank.account WHERE acc_no = 101;
--          ERROR: update or delete on table "account" violates foreign key
--                 constraint "transactions_acc_no_fkey" on table "transactions"
--      So archive and remove the child rows first, then the parent -- or, in a
--      real bank, do not delete at all and leave status = 'CLOSED' (see A16).
-- @end

-- @id E4
-- @schema bank
-- @mode manual
ALTER TABLE bank.account ADD COLUMN last_txn_date DATE;
-- Adding the type constraint as if it did not exist:
ALTER TABLE bank.account
  ADD CONSTRAINT chk_acc_type CHECK (acc_type IN ('SAVINGS','CURRENT','FD','DPS'));
-- Because an equivalent anonymous CHECK is already on the column, this one is
-- accepted and simply coexists -- PostgreSQL only objects if the NAME clashes:
--   ERROR: constraint "chk_acc_type" for relation "account" already exists
-- (It would be REJECTED outright only if existing rows violated it.)
ALTER TABLE bank.account DROP COLUMN last_txn_date;      -- tidy up
-- @end

-- @id E5
-- @schema bank
-- @mode manual
UPDATE bank.account SET balance = balance - 999999 WHERE acc_no = 104;
-- ERROR:  new row for relation "account" violates check constraint
--         "chk_balance_non_negative"
-- DETAIL: Failing row contains (104, 3, CTG001, SAVINGS, -957999.00, ...).
-- The CHECK constraint fired. It defends CONSISTENCY: the database may only
-- move between states that satisfy every declared rule. It is a DOMAIN
-- integrity constraint (a restriction on the permitted values of a column).
-- @end

-- @id E6
-- @schema bank
-- @mode manual
DELETE FROM bank.customer WHERE cust_id = 1;
-- ERROR: update or delete on table "customer" violates foreign key constraint
--        "account_cust_id_fkey" on table "account"
-- DETAIL: Key (cust_id)=(1) is still referenced from table "account".
-- Blocked by REFERENTIAL INTEGRITY: a foreign key may never point at a row
-- that does not exist, so the parent cannot vanish while children reference it.
-- Done properly -- children first, parent last, all in one transaction:
BEGIN;
  DELETE FROM bank.transactions WHERE acc_no IN (SELECT acc_no FROM bank.account WHERE cust_id = 1);
  DELETE FROM bank.loan     WHERE cust_id = 1;
  DELETE FROM bank.account  WHERE cust_id = 1;
  DELETE FROM bank.customer WHERE cust_id = 1;
ROLLBACK;   -- roll back: you want this data for the rest of the practice
-- In a real bank you would NOT delete at all -- you would soft-delete
-- (status = 'CLOSED'), because the audit trail must survive. See A16(c).
-- @end

-- @id E7
-- @schema sandbox
-- @mode manual
CREATE TABLE sandbox.scratch (id INT PRIMARY KEY, val TEXT);
INSERT INTO sandbox.scratch VALUES (1,'a'), (2,'b'), (3,'c');
--   DELETE FROM sandbox.scratch;   -- DML. Rows go, TABLE STAYS. Row-by-row,
--                                  -- fires triggers, WHERE allowed, logged,
--                                  -- CAN BE ROLLED BACK.
--   TRUNCATE sandbox.scratch;      -- DDL. Rows go, TABLE STAYS. Deallocates
--                                  -- whole pages, no WHERE, no row triggers,
--                                  -- far faster, resets identity. In
--                                  -- PostgreSQL it IS transactional and can be
--                                  -- rolled back; in Oracle/MySQL it is not.
--   DROP TABLE sandbox.scratch;    -- DDL. Rows AND TABLE AND its indexes,
--                                  -- constraints and privileges all go.
-- Exam line: DELETE is DML and reversible; TRUNCATE and DROP are DDL;
-- DELETE removes rows, TRUNCATE empties the table, DROP removes the table.
-- @end

-- @id E8
-- @schema cascade_demo
-- @mode manual
-- | ON DELETE clause | DELETE FROM managers_x WHERE mgr_id = 1 | Employees A, B   |
-- |------------------|------------------------------------------|------------------|
-- | CASCADE          | succeeds                                 | DELETED silently |
-- | RESTRICT         | FAILS with a foreign key error           | untouched        |
-- | SET NULL         | succeeds                                 | survive, mgr NULL|
BEGIN;
  DELETE FROM cascade_demo.managers_c WHERE mgr_id = 1;
  SELECT 'cascade' AS variant, * FROM cascade_demo.employees_cascade ORDER BY emp_id;
ROLLBACK;
BEGIN;
  DELETE FROM cascade_demo.managers_s WHERE mgr_id = 1;
  SELECT 'set null' AS variant, * FROM cascade_demo.employees_setnull ORDER BY emp_id;
ROLLBACK;
-- DELETE FROM cascade_demo.managers_r WHERE mgr_id = 1;  -- raises the error
-- @end


-- ========= SECTION F — VIEWS, INDEXES, PROCEDURES, TRIGGERS, DCL ===========

-- @id F1
-- @schema bank
-- @mode manual
-- This answers "why does a bank use a view?" -- SECURITY. The teller sees the
-- balance but never the NID or phone number, and is granted rights on the
-- view only, not on the base tables. It also simplifies the join and provides
-- logical data independence.
CREATE VIEW bank.teller_account_view AS
SELECT a.acc_no, c.name AS customer_name, a.balance, a.branch_code
FROM   bank.account  a
JOIN   bank.customer c ON a.cust_id = c.cust_id;
-- @end

-- @id F2
-- @schema bank
-- @mode manual
SELECT * FROM bank.teller_account_view
WHERE  branch_code = 'DHK002' AND balance > 50000;
-- @end

-- @id F3
-- @schema bank
-- @mode manual
UPDATE bank.teller_account_view SET balance = 1 WHERE acc_no = 101;
-- ERROR:  cannot update view "teller_account_view"
-- DETAIL: Views that do not select from a single table or view are not
--         automatically updatable.
-- HINT:   provide an INSTEAD OF UPDATE trigger ...
-- THE RULE: a view is automatically updatable only when it selects from
-- EXACTLY ONE table and contains no DISTINCT, GROUP BY, HAVING, aggregate,
-- window function, UNION/INTERSECT/EXCEPT, LIMIT or OFFSET. This view joins
-- two tables, so it is read-only -- the join alone is enough to disqualify it,
-- even though the UPDATE touches columns of only one base table.
-- A view with GROUP BY is read-only for a second, stronger reason:
CREATE VIEW bank.branch_summary AS
SELECT branch_code, COUNT(*) AS n, SUM(balance) AS total
FROM   bank.account GROUP BY branch_code;
UPDATE bank.branch_summary SET total = 0 WHERE branch_code = 'DHK001';
-- ERROR: cannot update view "branch_summary"
-- DETAIL: Views containing GROUP BY are not automatically updatable.
-- Reason: the DBMS cannot work out WHICH underlying rows one aggregated value
-- should change -- SUM(balance) = 0 could be satisfied by infinitely many
-- combinations of the three DHK001 rows.
-- Exam line: a simple view over ONE table with no aggregation is generally
-- updatable and writes pass through to the base table; a view containing a
-- JOIN, GROUP BY, DISTINCT or an aggregate is normally read-only. An INSTEAD
-- OF trigger can make any view writable by supplying the logic explicitly.
-- @end

-- @id F4
-- @schema bank
-- @mode manual
EXPLAIN SELECT * FROM bank.transactions
WHERE  txn_date BETWEEN DATE '2026-01-01' AND DATE '2026-01-31';
-- Before: Seq Scan on transactions.
CREATE INDEX idx_txn_date ON bank.transactions (txn_date);
ANALYZE bank.transactions;
EXPLAIN SELECT * FROM bank.transactions
WHERE  txn_date BETWEEN DATE '2026-01-01' AND DATE '2026-01-31';
-- After: STILL Seq Scan -- and that is the right answer, not a failure.
-- With 20 rows the whole table is one page; a scan is cheaper than an index
-- lookup plus heap fetch. This is exam point 4 of "does indexing always make
-- applications faster?": SMALL TABLES DO NOT BENEFIT. The optimiser is
-- costing it correctly. Force it with SET enable_seqscan = off; to see the
-- Index Scan plan the optimiser rejected, then set it back on.
-- @end

-- @id F5
-- @schema bank
-- @mode manual
EXPLAIN SELECT * FROM bank.transactions WHERE EXTRACT(YEAR FROM txn_date) = 2026;
-- The index on txn_date CANNOT be used: the column is wrapped in a function,
-- so the stored key order says nothing about EXTRACT(YEAR FROM key). The
-- optimiser must compute the function for every row -- a full scan.
-- Proof that this is not just a costing preference: disable sequential scans
-- and the range query below flips to "Index Scan using idx_txn_date", while
-- the EXTRACT query above STILL reports a Seq Scan -- now priced at cost
-- 10000000000, the penalty PostgreSQL applies when it has no alternative.
-- The index is not merely unattractive for EXTRACT; it is unusable.
--     SET enable_seqscan = off;  -- then re-run both EXPLAINs
-- The principle: KEEP THE INDEXED COLUMN BARE ON ONE SIDE OF THE COMPARISON.
-- This is the "sargable" rewrite -- a range the index can seek:
EXPLAIN SELECT * FROM bank.transactions
WHERE  txn_date >= DATE '2026-01-01' AND txn_date < DATE '2027-01-01';
-- (The alternative is an expression index: CREATE INDEX ... ((EXTRACT(...))).)
-- @end

-- @id F6
-- @schema bank
-- @mode manual
CREATE OR REPLACE PROCEDURE bank.transfer_funds(
        p_from INT, p_to INT, p_amount NUMERIC)
LANGUAGE plpgsql AS $$
DECLARE
    v_balance NUMERIC;
BEGIN
    IF p_amount <= 0 THEN
        RAISE EXCEPTION 'Transfer amount must be positive, got %', p_amount;
    END IF;

    -- FOR UPDATE locks the row so a concurrent transfer cannot read the same
    -- balance and overdraw the account. This is Isolation, made explicit.
    SELECT balance INTO v_balance
    FROM   bank.account WHERE acc_no = p_from FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Source account % does not exist', p_from;
    END IF;
    IF v_balance < p_amount THEN
        RAISE EXCEPTION 'Insufficient funds in %: balance %, requested %',
                        p_from, v_balance, p_amount;
    END IF;

    UPDATE bank.account SET balance = balance - p_amount WHERE acc_no = p_from;
    UPDATE bank.account SET balance = balance + p_amount WHERE acc_no = p_to;

    INSERT INTO bank.transactions (txn_id, acc_no, txn_date, txn_type, amount, narration)
    VALUES ((SELECT COALESCE(MAX(txn_id), 0) + 1 FROM bank.transactions),
            p_from, CURRENT_DATE, 'TRANSFER', p_amount, 'To acc ' || p_to);
END;
$$;
CALL bank.transfer_funds(101, 103, 5000);
-- CALL bank.transfer_funds(105, 103, 20000);  -- raises "Insufficient funds"
-- Why a bank uses this: the whole debit-credit-log sequence is enforced in ONE
-- named, pre-compiled place, so no application can do it wrongly. It is also
-- parameterised, which is a defence against SQL injection, and it cuts network
-- round trips.
-- @end

-- @id F7
-- @schema bank
-- @mode manual
CREATE OR REPLACE FUNCTION bank.fn_audit_balance() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.balance IS DISTINCT FROM OLD.balance THEN
        INSERT INTO bank.audit_log
               (table_name, acc_no, old_balance, new_balance, changed_by)
        VALUES ('account', OLD.acc_no, OLD.balance, NEW.balance, CURRENT_USER);
    END IF;
    RETURN NEW;          -- AFTER triggers ignore the value, but return it anyway
END;
$$;

CREATE TRIGGER trg_audit_balance
AFTER UPDATE ON bank.account
FOR EACH ROW EXECUTE FUNCTION bank.fn_audit_balance();

UPDATE bank.account SET balance = balance + 1000 WHERE acc_no = 101;
SELECT * FROM bank.audit_log;
-- Why auditors require this: the trigger lives in the database, fires on every
-- UPDATE whatever the source, and CANNOT BE BYPASSED by an application, a
-- script or a DBA running ad-hoc SQL. "IS DISTINCT FROM" rather than "<>"
-- because <> is NULL-blind and would miss a NULL-to-value change.
-- @end

-- @id F8
-- @schema bank
-- @mode manual
-- This is DCL -- Data Control Language. (DDL defines structure, DML changes
-- data, DCL controls access, TCL controls transactions.)
CREATE ROLE teller_role;                       -- no login: a group role
GRANT USAGE ON SCHEMA bank TO teller_role;
GRANT SELECT ON bank.teller_account_view TO teller_role;
REVOKE ALL ON bank.customer, bank.account, bank.transactions FROM teller_role;
-- The teller can read account number, customer name, balance and branch --
-- and nothing else. NID and phone are unreachable because the privilege was
-- granted on the VIEW, never on the base tables. Least privilege, enforced by
-- the DBMS rather than by application code.
-- To undo: REVOKE ... FROM teller_role; then DROP ROLE teller_role;
-- @end


-- =================== SECTION G — TRANSACTIONS AND ACID =====================

-- @id G1
-- @schema bank
-- @mode manual
SELECT acc_no, balance FROM bank.account WHERE acc_no IN (101, 103);  -- before
BEGIN;                                                       -- transaction starts
  UPDATE bank.account SET balance = balance - 5000 WHERE acc_no = 101;   -- debit
  UPDATE bank.account SET balance = balance + 5000 WHERE acc_no = 103;   -- credit
  SELECT acc_no, balance FROM bank.account WHERE acc_no IN (101, 103);   -- inside:
  -- you can see both changes; no other session can.
COMMIT;                                                       -- now permanent
SELECT acc_no, balance FROM bank.account WHERE acc_no IN (101, 103);  -- after
-- @end

-- @id G2
-- @schema bank
-- @mode manual
BEGIN;
  UPDATE bank.account SET balance = balance - 5000 WHERE acc_no = 101;
  UPDATE bank.account SET balance = balance + 5000 WHERE acc_no = 103;
  SELECT acc_no, balance FROM bank.account WHERE acc_no IN (101, 103);  -- changed
ROLLBACK;
SELECT acc_no, balance FROM bank.account WHERE acc_no IN (101, 103);
-- Identical to the starting values. This is ATOMICITY: all or nothing. The
-- money was never half-transferred -- the state where 101 is debited and 103
-- is not credited is never visible to anyone and never survives.
-- @end

-- @id G3
-- @schema bank
-- @mode manual
BEGIN;
  UPDATE bank.account SET balance = balance - 5000 WHERE acc_no = 101;   -- debit
  SAVEPOINT after_debit;
  UPDATE bank.account SET balance = balance + 5000 WHERE acc_no = 104;   -- WRONG
  ROLLBACK TO SAVEPOINT after_debit;    -- undoes only the wrong credit;
                                        -- the debit survives
  UPDATE bank.account SET balance = balance + 5000 WHERE acc_no = 103;   -- right
COMMIT;
-- SAVEPOINT gives partial rollback inside one transaction. TCL is the fourth
-- sub-language: BEGIN / COMMIT / ROLLBACK / SAVEPOINT / SET TRANSACTION.
-- @end

-- @id G4
-- @schema bank
-- @mode manual
BEGIN;
  UPDATE bank.account SET balance = balance - 20000 WHERE acc_no = 105;
  -- ERROR: violates check constraint "chk_balance_non_negative"
  SELECT 1;
  -- ERROR: current transaction is aborted, commands ignored until end of
  --        transaction block
ROLLBACK;        -- or COMMIT, which PostgreSQL turns into a rollback anyway
-- THE ANSWER: in PostgreSQL the whole transaction is poisoned by any error.
-- It enters the "aborted" state and every later statement is refused until you
-- issue ROLLBACK (or ROLLBACK TO a savepoint taken before the failure).
-- Oracle and SQL Server differ: they abort only the failing statement. This
-- difference is worth naming.
-- @end

-- @id G5
-- @schema bank
-- @mode manual
-- Mapped onto the G1 script, transferring Tk 5,000 from 101 to 103:
-- ATOMICITY   - BEGIN ... COMMIT wraps both UPDATEs into one indivisible unit.
--               Crash between them and recovery undoes the debit from the log.
--               No money is ever created or destroyed in transit.
-- CONSISTENCY - every declared rule still holds at COMMIT: the CHECK keeps the
--               balance non-negative, the foreign keys keep every account
--               attached to a real customer, and the sum of the two balances
--               is unchanged. Valid state in, valid state out.
-- ISOLATION   - no other session sees 101 debited and 103 not yet credited.
--               Concurrent transfers behave as if run one after another;
--               enforced by locking (2PL) or MVCC snapshots.
-- DURABILITY  - once COMMIT returns, the change survives power loss, because
--               the write-ahead log record was flushed to disk BEFORE the
--               commit was acknowledged (write-ahead logging). This is what
--               makes "zero data loss" possible.
-- @end


-- ====================== SECTION H — NORMALIZATION ==========================

-- @id H1
-- @schema unf
-- @mode manual
-- The table repeats branch facts on every account row:
--   ('Motijheel','Dhaka',850000000,'Abdul Karim',101,125000)
--   ('Motijheel','Dhaka',850000000,'Abdul Karim',102,500000)
--   ('Motijheel','Dhaka',850000000,'Farhana Yesmin',103,87500)
-- INSERTION ANOMALY - you cannot record a NEW BRANCH that has no accounts yet.
--   acc_num is part of the key, so there is no row to put Shaheb Bazar on
--   without inventing a fake account number or leaving the key NULL.
-- UPDATE ANOMALY    - Motijheel's assets appear on three rows. Revalue the
--   branch and you must update all three. Miss one and the database now holds
--   two different asset figures for the same branch: it contradicts itself.
-- DELETION ANOMALY  - delete account 106 and you lose the ONLY row mentioning
--   Agrabad, so the city and assets of that branch vanish with it. Deleting an
--   account should not erase a branch.
-- Root cause: two independent entities, branch and account, in one table.
-- @end

-- @id H2
-- @schema unf
-- @mode manual
-- Functional dependencies:
--   acc_num -> acc_name, balance, br_name      (the account determines its own
--                                               facts and which branch holds it)
--   br_name -> br_city, assets                 (the branch determines its facts)
-- Candidate key: acc_num. Transitively, acc_num -> br_name -> br_city, assets.
--
-- 1NF?  YES. Every cell holds a single atomic value, there are no repeating
--       groups and no multi-valued attributes. (Strictly it lacks a declared
--       primary key, which you should add: acc_num.)
-- 2NF?  YES, trivially -- the key acc_num is a SINGLE attribute, so no non-key
--       attribute can depend on only part of the key. Partial dependency is
--       impossible with a one-column key. Say this explicitly: it is the fact
--       most candidates get wrong, assuming redundancy automatically means a
--       2NF violation.
-- 3NF?  NO. br_city and assets depend on br_name, which is itself a non-key
--       attribute -- a TRANSITIVE dependency acc_num -> br_name -> assets.
--       That is exactly what 3NF forbids, and exactly what causes the three
--       anomalies in H1.
-- @end

-- @id H3
-- @schema unf
-- @mode manual
-- Split at the transitive dependency: branch facts into their own table, with
-- br_name left behind as a foreign key.
CREATE TABLE unf.branch_3nf (
    br_name  VARCHAR(40) PRIMARY KEY,
    br_city  VARCHAR(30) NOT NULL,
    assets   NUMERIC(15,2)
);
CREATE TABLE unf.account_3nf (
    acc_num   INT PRIMARY KEY,
    acc_name  VARCHAR(40) NOT NULL,
    balance   NUMERIC(15,2) CHECK (balance >= 0),
    br_name   VARCHAR(40) NOT NULL REFERENCES unf.branch_3nf(br_name)
);
INSERT INTO unf.branch_3nf (br_name, br_city, assets)
SELECT DISTINCT br_name, br_city, assets FROM unf.bank_unf;
INSERT INTO unf.account_3nf (acc_num, acc_name, balance, br_name)
SELECT acc_num, acc_name, balance, br_name FROM unf.bank_unf;
-- Result: Motijheel's assets are now stored ONCE. A revaluation is one UPDATE.
-- A new branch can be inserted with no accounts. Deleting an account cannot
-- erase a branch. All three anomalies are gone, and the decomposition is both
-- lossless and dependency-preserving.
-- @end

-- @id H4
-- @schema unf
-- @mode manual
-- Lossless-join test: the join must return the original rows exactly -- no
-- rows lost, no spurious rows invented. Both counts below must be 0.
SELECT 'missing from decomposition' AS problem, COUNT(*) FROM (
    SELECT br_name, br_city, assets, acc_name, acc_num, balance FROM unf.bank_unf
    EXCEPT ALL
    SELECT b.br_name, b.br_city, b.assets, a.acc_name, a.acc_num, a.balance
    FROM unf.account_3nf a JOIN unf.branch_3nf b ON a.br_name = b.br_name) d
UNION ALL
SELECT 'spurious rows invented', COUNT(*) FROM (
    SELECT b.br_name, b.br_city, b.assets, a.acc_name, a.acc_num, a.balance
    FROM unf.account_3nf a JOIN unf.branch_3nf b ON a.br_name = b.br_name
    EXCEPT ALL
    SELECT br_name, br_city, assets, acc_name, acc_num, balance FROM unf.bank_unf) s;
-- The join is lossless because the join attribute br_name is the PRIMARY KEY
-- of branch_3nf -- that is the formal condition (the common attribute must be
-- a superkey of at least one of the two resulting relations).
-- @end


-- ========================= SECTION I — LIBRARY =============================

-- @id I1
-- @schema library
-- @ordered no
-- @mode auto
SELECT b.title
FROM   book b
LEFT JOIN issue i ON b.book_id = i.book_id
WHERE  i.book_id IS NULL;
-- @end

-- @id I2
-- @schema library
-- @ordered no
-- @mode auto
SELECT m.name
FROM   member m
LEFT JOIN issue i ON m.member_id = i.member_id
WHERE  i.member_id IS NULL;
-- @end

-- @id I3
-- @schema library
-- @ordered no
-- @mode auto
-- "Still out" = return_date IS NULL. "Overdue" = due_date already passed.
-- Both conditions are needed: issue 5 is out but not yet due.
-- (Answer depends on CURRENT_DATE; correct for any date in 2026-12-25..2027-01-03.)
SELECT b.title, m.name AS borrower, i.due_date
FROM   issue  i
JOIN   book   b ON i.book_id   = b.book_id
JOIN   member m ON i.member_id = m.member_id
WHERE  i.return_date IS NULL
  AND  i.due_date < CURRENT_DATE;
-- @end

-- @id I4
-- @schema library
-- @ordered no
-- @mode auto
-- Subtracting two DATEs in PostgreSQL yields an INTEGER number of days.
SELECT i.issue_id, b.title, (i.return_date - i.due_date) AS days_late
FROM   issue i
JOIN   book  b ON i.book_id = b.book_id
WHERE  i.return_date > i.due_date;
-- @end

-- @id I5
-- @schema library
-- @ordered yes
-- @mode auto
SELECT   b.title, COUNT(*) AS times_borrowed
FROM     issue i
JOIN     book  b ON i.book_id = b.book_id
GROUP BY b.title
ORDER BY times_borrowed DESC
LIMIT    1;
-- @end

-- @id I6
-- @schema library
-- @ordered no
-- @mode auto
-- COUNT(DISTINCT b.book_id) is essential: the second LEFT JOIN multiplies each
-- book row once per issue, so a plain COUNT(b.book_id) would count Himu twice.
SELECT   a.name,
         COUNT(DISTINCT b.book_id) AS books_in_catalogue,
         COUNT(i.issue_id)         AS times_issued
FROM     author a
LEFT JOIN book  b ON a.author_id = b.author_id
LEFT JOIN issue i ON b.book_id   = i.book_id
GROUP BY a.name;
-- @end

-- @id I7
-- @schema library
-- @ordered no
-- @mode auto
SELECT   m.member_type,
         AVG(i.return_date - i.issue_date) AS avg_days_kept
FROM     issue  i
JOIN     member m ON i.member_id = m.member_id
WHERE    i.return_date IS NOT NULL
GROUP BY m.member_type;
-- @end


-- ====================== SECTION J — DISCRIMINATORS =========================

-- @id J1
-- @schema petsociety
-- @ordered no
-- @mode auto
-- Look at the Rabbit row: count_star = 1, count_column = 0. The LEFT JOIN
-- produced one row for Snowy with every adoption column NULL. COUNT(*) counts
-- that ROW. COUNT(ad.animalid) counts non-NULL VALUES, so it reports 0.
-- Whenever a question says "including those with none", COUNT(*) is wrong.
SELECT   an.type,
         COUNT(*)             AS count_star,
         COUNT(ad.animalid)   AS count_column
FROM     animals an
LEFT JOIN adoption ad ON an.id = ad.animalid
GROUP BY an.type;
-- @end

-- @id J2
-- @schema bank
-- @mode manual
-- NOT IN (list containing NULL) can never be TRUE. "x NOT IN (1, NULL)" means
-- "x <> 1 AND x <> NULL", and "x <> NULL" is UNKNOWN, not TRUE -- so the whole
-- AND collapses to UNKNOWN for every row, and WHERE keeps only TRUE. Every row
-- disappears, silently, with no error. Watch it happen:
SELECT name FROM bank.customer
WHERE  cust_id NOT IN (SELECT cust_id FROM bank.loan UNION ALL SELECT NULL);
-- 0 rows.  The safe rewrite, which returns the correct 4 customers:
SELECT c.name FROM bank.customer c
WHERE  NOT EXISTS (SELECT 1 FROM bank.loan l WHERE l.cust_id = c.cust_id);
-- Rule: use NOT EXISTS for "none of", or add "WHERE col IS NOT NULL" inside
-- the subquery. NOT EXISTS compares row by row, so a NULL simply fails to
-- match instead of poisoning the whole predicate. IN is safe; NOT IN is not.
-- @end

-- @id J3
-- @schema mnchain
-- @ordered no
-- @mode auto
-- (1,100) twice: s=1 reaches u=100 via t=10 AND via t=11. Two distinct paths
-- through the double M:N produce two identical output rows. This is why the
-- paper says "use SELECT and not SELECT DISTINCT" -- and why an unnecessary
-- join silently corrupts a COUNT.
SELECT   r.sid, q.uid, COUNT(*) AS paths
FROM     r JOIN q ON r.tid = q.tid
GROUP BY r.sid, q.uid
HAVING   COUNT(*) > 1;
-- @end

-- @id J4
-- @schema movies
-- @ordered yes
-- @mode auto
-- Print the genre list per film and the trap is obvious: four films carry
-- Romance OR Comedy, but only Love in Dhaka and Monsoon Hearts carry BOTH.
SELECT   m.title,
         STRING_AGG(g.genre, ', ' ORDER BY g.genre) AS genres
FROM     movies   m
JOIN     hasgenre hg ON m.mid = hg.mid
JOIN     genres   g  ON hg.gid = g.gid
GROUP BY m.title
ORDER BY m.title;
-- @end

-- @id J5
-- @schema bank
-- @mode manual
SELECT * FROM bank.account WHERE AVG(balance) > 100000;
-- ERROR: aggregate functions are not allowed in WHERE
-- Why: WHERE runs in step 2 of execution, BEFORE grouping and aggregation in
-- steps 3 and 4. At the moment WHERE is evaluated the average does not yet
-- exist -- WHERE sees one row at a time and an aggregate needs the whole set.
-- Depending on what was meant, there are two correct queries:
SELECT branch_code, AVG(balance) FROM bank.account          -- per group
GROUP BY branch_code HAVING AVG(balance) > 100000;
SELECT * FROM bank.account                                   -- vs the overall
WHERE  balance > (SELECT AVG(balance) FROM bank.account);    -- average
-- One line for the script: aggregates belong in HAVING or in a subquery,
-- never in WHERE.
-- @end

-- @id J6
-- @schema bank
-- @ordered no
-- @mode auto
-- Nusrat Jahan and Masud Rana both earn 52,000. A tie like this is what breaks
-- naive "second highest" answers that assume distinct salaries.
SELECT   salary,
         COUNT(*) AS how_many,
         STRING_AGG(name, ', ' ORDER BY name) AS employees
FROM     employee
GROUP BY salary
HAVING   COUNT(*) > 1;
-- @end

-- @id J7
-- @schema bank
-- @ordered yes
-- @mode auto
-- RANK leaves gaps after a tie (1,2,2,4); DENSE_RANK does not (1,2,2,3);
-- ROW_NUMBER never ties. Say which you chose and why.
SELECT   branch_code, name, salary,
         RANK() OVER (PARTITION BY branch_code ORDER BY salary DESC) AS salary_rank
FROM     employee
ORDER BY branch_code, salary_rank, name;
-- @end

-- @id J8
-- @schema bank
-- @mode manual
-- BETWEEN is INCLUSIVE on both ends, so for pure DATE columns it is exact.
-- It silently misses rows when the column is TIMESTAMP, not DATE: a row
-- stamped 2026-03-31 14:20:00 is GREATER than '2026-03-31' (which means
-- midnight, 00:00:00), so a whole day's transactions vanish from the report --
-- with no error, and the totals simply come out wrong.
-- The rewrite that is always correct, for DATE and TIMESTAMP alike --
-- half-open interval, lower bound inclusive, upper bound exclusive:
SELECT * FROM bank.transactions
WHERE  txn_date >= DATE '2026-01-01' AND txn_date < DATE '2026-04-01';
-- It also keeps the column bare, so an index on txn_date can still be used
-- (see F5). Never write "WHERE CAST(txn_date AS DATE) BETWEEN ..." -- that
-- fixes the correctness bug and creates the index bug.
-- @end

-- @id J9
-- @schema empflat
-- @ordered yes
-- @mode auto
-- GROUP BY keeps NULL as its own group -- grouping treats all NULLs as equal,
-- even though the comparison NULL = NULL is UNKNOWN. So Rezaul Karim appears
-- in a group of his own. Meanwhile "WHERE department = NULL" returns NOTHING
-- (the comparison is never TRUE) while "WHERE department IS NULL" finds him.
-- NULL is not a value; it is the absence of one. Never test it with = or <>.
SELECT   department, COUNT(*) AS employee_count
FROM     employee
GROUP BY department
ORDER BY department NULLS LAST;
-- @end

-- @id J10
-- @mode manual
-- The logical execution order of SELECT -- the single most useful thing to
-- memorise, because it answers three different exam questions at once:
--   1. FROM / JOIN  - build the combined row source. Aliases are created HERE,
--                     which is why the A7 query failed: it used "e" before
--                     declaring it.
--   2. WHERE        - filter INDIVIDUAL ROWS. No aggregates yet (J5) and no
--                     SELECT aliases yet, because step 6 has not run.
--   3. GROUP BY     - collapse the surviving rows into groups.
--   4. (aggregates) - COUNT, SUM, AVG, MIN, MAX computed per group, over the
--                     rows that survived WHERE, not over the whole table.
--   5. HAVING       - filter the GROUPS. Aggregates allowed; this is the only
--                     difference from WHERE that matters.
--   6. SELECT       - project the columns and create the column aliases.
--   7. DISTINCT     - remove duplicate output rows.
--   8. ORDER BY     - sort. Runs AFTER SELECT, which is why an alias defined
--                     in SELECT is legal here but illegal in WHERE.
--   9. LIMIT/OFFSET - take the first n rows of the sorted result.
-- Memory hook: FROM, WHERE, GROUP, HAVING, SELECT, DISTINCT, ORDER, LIMIT --
-- "Friendly Waiters Group Happily, Serving Delicious Orange Lemonade."
-- @end
