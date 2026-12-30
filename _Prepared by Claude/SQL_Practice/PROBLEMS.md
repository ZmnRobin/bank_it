# SQL Practice Problem Set — Bank IT Written Exam

**97 problems, every one runnable against the `bankprep` database.**
Sources: `A2_Database_SQL_Complete_Guide.pdf`, `Database Full Lecture.pdf`,
`Question Bank (Officer IT & SO IT).pdf`, `Question Bank Final.pdf`.

## How to use this

1. Read the problem. **Write the query by hand on paper first** — the exam is handwritten.
2. Type it into `answers/<ID>.sql` (one statement, ending in `;`).
3. Run `python check.py <ID>`. It compares your result set against the reference answer
   and tells you PASS or FAIL with the difference.
4. `python check.py --all` grades everything you have answered so far.

Each problem names the schema it lives in. In raw psql, start with
`SET search_path TO <schema>;` and the paper's table names then work verbatim.

**Legend** · `[auto]` graded by result set · `[manual]` DDL/DML/transaction answer, compare against
the model answer in `solutions/solutions.sql` · `[trap]` a deliberate discriminator — most
candidates lose the mark here.

---

## Section A — Past-paper questions, verbatim

### A1 · schema `students` · [auto]
*Officer IT 09.05.2026, Q10(I) — 5 marks*

Consider a STUDENTS table with attributes `StudentID, Name, Department, Marks`.
Write an SQL query to display **only** StudentID, Name and Marks for students scoring
**more than** 80 marks.

> Read "only" and "more than" literally. Two marks hide in those two words.

### A2 · schema `students` · [auto]
*Officer IT 09.05.2026, Q10(II) — 5 marks*

Write an SQL query to count how many students scored more than 80 marks in **each** Department.

> "In each" always means GROUP BY. Be ready to say in one line why the 80-mark test is
> `WHERE` and not `HAVING`.

### A3 · schema `students` · [auto]
Extend A2: show only departments having **more than one** such student. Use both WHERE and HAVING
in the same query.

### A4 · schema `petsociety` · [auto]
*Officer IT 2024, Q15*

```
Animals(ID, Name, PrevOwner, DateAdmitted, Type)
Adopter(PSIN, Name, Address, OtherAnimals)
Adoption(AnimalID, PSIN, AdoptDate, chipNo)
```
Give an SQL query that lists the total number of adoptions on **June 30, 2024** for each animal type.

> Decide before writing: what am I counting, what am I grouping by, which table does each column
> live in, and is `Adopter` needed at all?

### A5 · schema `empdept` · [auto]
*Officer IT 03.01.2026, Q15*

Tables `EMPLOYEES(ID, Name, DeptID)` and `DEPARTMENTS(DeptID, DeptName)`.
Write the logical steps / pseudo-SQL logic to get a list of Employee Names who work in "IT",
then give the query.

### A6 · schema `empdept` · [auto]
Answer A5 again **using a subquery instead of a join**. Be ready to say which you prefer and why.

### A7 · schema `payroll` · [auto]
*Officer IT 14.10.2023, Q1*

Analyse this code, then write the version that actually runs:

```sql
SELECT department_name, AVG(salary) as average_salary
FROM employees
JOIN department d ON e.department_id = d.department_id
WHERE salary > (SELECT AVG(salary) FROM employees )
GROUP BY department_name
HAVING COUNT(*) > 2
ORDER BY average_salary desc
```

> There is a real defect in the printed query. Finding it is the highest-value thing you can write.
> Your corrected query must return **zero rows** against this data — trace why, and say so.

### A8 · schema `payroll` · [auto]
Change A7's `HAVING COUNT(*) > 2` to `> 1` and run it. Explain in one line why the result changed
and what `COUNT(*)` is counting at that point.

### A9 · schema `empflat` · [auto]
*Officer IT / SO IT — Question Bank*

Relation `Employee(EmpID, Name, Department, Salary)`. Write an SQL query to retrieve the
Department, the total number of employees, and the average salary for each department.
The output should display **one record for each department**.

### A10 · schema `sales` · [auto]
*SO IT — Question Bank*

Relation `Sales(sales_id, salesman, region, sale_amount, sale_date)`. Display the region, the
average sale amount and the total number of sales for each region **where** the average sale
amount exceeds BDT 50,000 **and** the total number of sales in that region is at least 5.

> Both conditions are on the group, so both belong in HAVING. The data is built so each condition
> eliminates a different region.

### A11 · schema `mnchain` · [auto] · [trap]
*Question Bank Final, Q8(A)*

```
S(sid, A)   T(tid, B)   U(uid, C)
R(sid, tid, D)  -- M:N between S and T
Q(tid, uid, E)  -- M:N between T and U
```
Write an SQL query that returns all records of the form `sid, uid` where the S-record and the
U-record are related through R and Q. **Use SELECT and not SELECT DISTINCT.**

> The instruction about DISTINCT is a hint: duplicates *will* appear. Work out which pair repeats
> and why before you run it.

### A12 · schema `mnchain` · [auto]
*Question Bank Final, Q8(B)*

Same relationship, but return records of the form `A, C` — the A-value from the S-record and the
C-value from the U-record. Again, no DISTINCT.

### A13 · schema `movies` · [auto] · [trap]
*Question Bank Final, Q5*

```
Movies(mid, title, year)   People(pid, name)   Genres(gid, genre)
HasRole(pid, mid, role)    HasGenre(gid, mid)
```
Write an SQL query to return the **number of movies that are romantic comedies**.

> A romantic comedy has *both* genres. The data contains a comedy-only film and a
> romance-plus-drama film specifically to catch a single-join answer. The correct answer is a
> single number.

### A14 · schema `sandbox` · [manual]
*Question Bank, Q19*

An institute wants a table named `STUDENT` with columns Roll Number, Name, Department, Email and
Admission Date. Write the `CREATE TABLE`, specifying the most appropriate SQL data type for each
column, and identify which column should be the Primary Key with a brief justification.

### A15 · schema `bank` · [manual]
*Past paper — consistency / CHECK*

A savings account balance must never fall below zero. Which ACID property is this, and write the
exact constraint clause that enforces it. Then prove it: run an UPDATE that would make
account 104 negative and show the error.

### A16 · schema `cascade_demo` · [manual]
*Past paper*

A `Managers` table and an `Employees` table; Employees references Managers by foreign key with
`ON DELETE CASCADE`.
(a) Explain the clause in simple English.
(b) If you delete one Manager, what happens automatically?
(c) Why is this dangerous in banking, and what is the best practice?

Then delete manager 1 from each of `managers_c`, `managers_r` and `managers_s` in turn (roll
back between runs) and record what happens to `employees_cascade`, `employees_restrict` and
`employees_setnull` respectively.

---

## Section B — Joins

Table `emp` holds 4 employees, `dept` holds 3 departments. Sumi has no department, and
Audit has no employees. Every join below is distinguished by how it treats those two rows.
**Predict the row count before you run each one** — the five answers are 3, 4, 4, 5 and 12.

### B1 · schema `joindemo` · [auto]
Using an **INNER JOIN**, list each employee's name together with their department name.

> Only employees who have a department, and only departments that have an employee.

### B2 · schema `joindemo` · [auto]
The same two columns, using a **LEFT JOIN** so that *every employee* is kept even when
they have no department.

> Sumi must appear, with NULL in the department column.

### B3 · schema `joindemo` · [auto]
The same two columns, using a **RIGHT JOIN** so that *every department* is kept even when
it has no employees.

> Audit must appear, with NULL in the name column.

### B4 · schema `joindemo` · [auto]
The same two columns, using a **FULL OUTER JOIN** — everything from both sides.

> Both Sumi and Audit must appear. Worth knowing: MySQL and SQLite have no FULL OUTER
> JOIN and emulate it as LEFT JOIN UNION RIGHT JOIN.

### B5 · schema `joindemo` · [auto]
The same two columns, using a **CROSS JOIN** — every combination, with no ON clause.

> 4 × 3 = 12 rows. This is also what you get by accident from `FROM emp, dept` with the
> join condition forgotten — the classic runaway query.

### B6 · schema `joindemo` · [auto]
Self-join: list each employee with the name of their manager, **including** the employee who has
no manager.

### B7 · schema `payroll` · [auto] · [trap]
List every department with the number of employees in it, **including departments that have none**.

> `COUNT(*)` returns 1 for an empty department, `COUNT(column)` returns 0. Know which and why.

### B8 · schema `bank` · [auto]
List the names of customers who have **no account**.

### B9 · schema `bank` · [auto]
List branches that have no accounts opened at them.

### B10 · schema `bank` · [auto]
List account numbers that have no transactions recorded.

### B11 · schema `bank` · [auto]
List customers who hold at least one account but have **never taken a loan**.

### B12 · schema `petsociety` · [auto]
Three-table join: for every adoption, show the adopter's name, the animal's name and its type,
ordered by adopter name.

### B13 · schema `petsociety` · [auto] · [trap]
List **every** animal type with its number of adoptions, including types with **zero** adoptions.

> Reverse the join direction from A4 and count the right column.

### B14 · schema `bank` · [auto]
For each branch, list the branch name and the name of each employee, including branches with no
employees and keeping branches in alphabetical order.

### B15 · schema `bank` · [auto] · [trap]
What does `FROM bank.customer, bank.account` with no WHERE clause produce? Write the query that
returns the row count, and say what this is called.

---

## Section C — Aggregates, GROUP BY, HAVING

### C1 · schema `empflat` · [auto]
In one query return the total number of employees, the total salary bill, the average, the
minimum and the maximum salary across the whole table.

### C2 · schema `empflat` · [auto] · [trap]
Return `COUNT(*)`, `COUNT(salary)` and `COUNT(department)` side by side. Explain the difference
in one line.

> Two employees have a NULL salary and one has no department. `COUNT(*)` counts rows;
> `COUNT(column)` ignores NULLs. This single fact is worth a mark in several questions.

### C3 · schema `empflat` · [auto]
Department and average salary per department, rounded to 2 decimal places, for departments whose
average salary exceeds 70,000, highest average first.

### C4 · schema `empflat` · [auto] · [trap]
Average salary per department — but notice what happens to the Finance department, which has an
employee with a NULL salary. State whether AVG treats that NULL as zero, and prove it by also
returning `SUM(salary)/COUNT(*)` next to `AVG(salary)`.

### C5 · schema `sales` · [auto]
Total sales amount per month for 2026, as `YYYY-MM`, in chronological order.

### C6 · schema `bank` · [auto]
For each branch code, return the number of accounts, the total balance and the average balance,
ordered by total balance descending.

### C7 · schema `bank` · [auto]
For each account type, return the number of accounts and the total balance, but count only
ACTIVE accounts, and show only types whose total exceeds 200,000.

### C8 · schema `bank` · [auto]
Count transactions per type per month for account 101.

### C9 · schema `bank` · [auto] · [trap]
Write a query that uses `HAVING` **without** `GROUP BY`, and say what the whole table is treated
as in that case.

### C10 · schema `bank` · [manual] · [trap]
Why does `SELECT branch_code, balance FROM account GROUP BY branch_code;` fail? Write the error
and the two correct ways to fix it.

---

## Section D — Subqueries

### D1 · schema `bank` · [auto]
Find the **second-highest** employee salary, without LIMIT/OFFSET.

### D2 · schema `bank` · [auto]
List employees who earn more than the **company-wide** average salary. (Non-correlated.)

### D3 · schema `bank` · [auto] · [trap]
List employees who earn more than the average salary **of their own branch**. (Correlated.)

> D2 and D3 differ by one line. Examiners switch between them precisely because candidates
> confuse them. Know which is correlated and why it is slower.

### D4 · schema `bank` · [auto]
Names of customers who hold at least one FD account, using `IN`.

### D5 · schema `bank` · [auto]
The same answer using `EXISTS`.

### D5b · schema `bank` · [auto]
Now the `NOT EXISTS` version: customers holding no FD account.

### D6 · schema `bank` · [auto]
Employees whose salary is greater than **all** Cashier salaries, using `ALL`.

### D6b · schema `bank` · [auto]
Employees whose salary is greater than **any** Manager salary (greater than at least one),
using `ANY`. Say what `> ANY` reduces to.

### D7 · schema `bank` · [auto]
Using a **derived table** (a subquery in FROM), return each branch code together with its average
account balance, for branches whose average exceeds the overall average balance.

### D8 · schema `payroll` · [auto]
Find duplicate email addresses — the address and how many employees share it.

### D9 · schema `bank` · [auto]
The three highest-paid employees, name and salary.

### D10 · schema `bank` · [auto] · [trap]
List the names of customers who have never taken a loan, using `NOT IN`.

Then, for the trap, run it again with a subquery that can yield NULL —
`... WHERE cust_id NOT IN (SELECT cust_id FROM loan UNION ALL SELECT NULL)` — and watch every
row disappear. The explanation is J2.

> The `NOT IN` + NULL trap. `NOT EXISTS` does not have this problem. This is a genuine
> discriminator question.

### D11 · schema `bank` · [auto]
For each customer, their name and their total balance across all accounts, using a scalar
subquery in the SELECT list rather than a join.

### D12 · schema `movies` · [auto]
Names of people who have acted in more than one movie.

---

## Section E — DML, DDL and constraints

### E1 · schema `bank` · [manual]
Insert a new SAVINGS account number 111 for customer 7 at branch DHK001 with a balance of 5,000,
opened today.

### E2 · schema `bank` · [manual]
Withdraw 5,000 from account 101 with a single UPDATE, and log the transaction.

### E3 · schema `bank` · [manual]
Copy every CLOSED account into a new table `bank.account_archive` using `INSERT ... SELECT`,
then delete them from `account`. What must you watch for before the DELETE?

### E4 · schema `bank` · [manual]
Add a column `last_txn_date DATE` to `bank.account`, then add a named CHECK constraint
ensuring `acc_type` is one of the four allowed values (it already exists — write it as if it
did not, and say what error you get).

### E5 · schema `bank` · [manual] · [trap]
Attempt `UPDATE bank.account SET balance = balance - 999999 WHERE acc_no = 104;`
Record the exact error. Which constraint fired, and which ACID property does it defend?

### E6 · schema `bank` · [manual]
Attempt `DELETE FROM bank.customer WHERE cust_id = 1;` Record the error and explain which
integrity constraint blocked it. Then do it properly.

### E7 · schema `sandbox` · [manual]
Compare `DELETE FROM t;`, `TRUNCATE t;` and `DROP TABLE t;` — create a scratch table, run each,
and write down what survives in each case and which are DDL vs DML, and which can be rolled back.

### E8 · schema `cascade_demo` · [manual]
Run the three-way ON DELETE comparison from A16 and tabulate the result.

---

## Section F — Views, indexes, procedures, triggers, DCL

### F1 · schema `bank` · [manual]
Create a view `teller_account_view` exposing account number, customer name, balance and branch
code — but **not** NID or phone. State which exam point this answers.

### F2 · schema `bank` · [manual]
Query your view for all accounts at DHK002 with a balance above 50,000.

### F3 · schema `bank` · [manual] · [trap]
Try `UPDATE teller_account_view SET balance = 1 WHERE acc_no = 101;`. Does it work? Now create a
second view with `GROUP BY` in it and try to update that. State the rule for which views are
updatable.

### F4 · schema `bank` · [manual]
Create an index on `bank.transactions(txn_date)`. Use `EXPLAIN` before and after on a date-range
query and record whether the plan changed.

### F5 · schema `bank` · [manual] · [trap]
Run `EXPLAIN SELECT * FROM bank.transactions WHERE EXTRACT(YEAR FROM txn_date) = 2026;`
Does it use your index? Rewrite it so that it can, and explain the principle.

> Wrapping an indexed column in a function defeats the index. This is the concrete example
> behind "does indexing always make applications faster?".

### F6 · schema `bank` · [manual]
Write a stored procedure `bank.transfer_funds(from_acc, to_acc, amount)` that debits, credits and
logs, all inside one transaction, and refuses the transfer if the balance is insufficient.

### F7 · schema `bank` · [manual]
Write an AFTER UPDATE trigger on `bank.account` that writes the old and new balance into
`bank.audit_log` whenever the balance changes. Then change a balance and show the log row.

### F8 · schema `bank` · [manual]
Create a role `teller_role`, grant it SELECT on the view only, and revoke everything on the base
tables. Which SQL sub-language is this?

---

## Section G — Transactions and ACID

### G1 · schema `bank` · [manual]
Transfer ৳5,000 from account 101 to account 103 as a single atomic transaction. Show the
balances before, inside and after.

### G2 · schema `bank` · [manual]
Repeat G1 but ROLLBACK instead of COMMIT. Prove that neither balance changed.

### G3 · schema `bank` · [manual]
Use SAVEPOINT: debit 101, set a savepoint, credit the wrong account, roll back to the savepoint,
credit the right one, commit.

### G4 · schema `bank` · [manual] · [trap]
Inside a transaction, debit account 105 (balance 15,000) by 20,000. The CHECK constraint fires.
What is the state of the transaction now in PostgreSQL, and what must you issue before you can
run another statement?

### G5 · schema `bank` · [manual]
Name the four ACID properties and point at the exact line of your G1 script that each one
guarantees.

---

## Section H — Normalization

### H1 · schema `unf` · [manual]
Look at `unf.bank_unf`. Identify, with a concrete row from this data, an **insertion anomaly**,
an **update anomaly** and a **deletion anomaly**.

### H2 · schema `unf` · [manual]
Write the functional dependencies that hold. Is the table in 1NF? 2NF? Give the reason for each.

### H3 · schema `unf` · [manual]
Decompose it to 3NF: write the `CREATE TABLE` statements for the resulting tables with their keys,
then populate them from `bank_unf` with `INSERT ... SELECT`.

### H4 · schema `unf` · [manual]
Prove your decomposition is lossless: join your new tables back together and show the result
matches the original row for row.

---

## Section I — Library (the ER-diagram schema)

### I1 · schema `library` · [auto]
Books that have never been issued.

### I2 · schema `library` · [auto]
Members who have never borrowed anything.

### I3 · schema `library` · [auto]
Books currently out **and overdue** — not yet returned and past the due date.

### I4 · schema `library` · [auto]
Issues that were returned **late**, with how many days late.

### I5 · schema `library` · [auto]
The most-borrowed book title, with its borrow count.

### I6 · schema `library` · [auto]
Each author with the number of books in the catalogue, including authors with none, and the
number of times their books have been issued.

### I7 · schema `library` · [auto]
For each member type, the average number of days a book is kept (returned issues only).

---

## Section J — Discriminators

These are the ones that separate a 6 from a 9.

### J1 · [auto] · schema `petsociety`
In B13 you used `COUNT(something)`. Write **both** versions side by side in one query —
`COUNT(*)` and `COUNT(ad.animalid)` — grouped by type, and point at the Rabbit row.

### J2 · [manual] · schema `bank`
Explain the `NOT IN` NULL trap from D10 in two sentences and give the safe rewrite.

### J3 · [auto] · schema `mnchain`
Return the duplicate `(sid, uid)` pairs from A11 — the pairs that appear more than once — with
their multiplicity.

### J4 · [auto] · schema `movies`
List every movie with a comma-separated list of its genres, so you can *see* why the rom-com
answer is 2 and not 4.

### J5 · [manual] · schema `bank`
Why does `SELECT * FROM account WHERE AVG(balance) > 100000;` fail? Write the error and the
correct query.

### J6 · [auto] · schema `bank`
Find employees with **duplicate salaries** — the salary and the names sharing it.

### J7 · [auto] · schema `bank`
Rank every employee by salary within their branch, highest first, showing the rank number.
(Window function — not in the syllabus, but one line and it impresses.)

### J8 · [manual] · schema `bank`
`WHERE txn_date BETWEEN '2026-01-01' AND '2026-03-31'` — state the one circumstance in which
this silently misses rows, and the rewrite that never does.

### J9 · [auto] · schema `empflat`
Return every department including the NULL one, with its employee count. Show that
`GROUP BY department` keeps NULL as its own group, and that `WHERE department = NULL` returns
nothing while `WHERE department IS NULL` works.

### J10 · [manual]
Write, from memory, the logical execution order of a SELECT statement — all eight steps,
FROM through LIMIT — and mark where WHERE, GROUP BY, HAVING, SELECT aliases and ORDER BY sit.
This single fact answers "WHERE vs HAVING", "why can't I use an alias in WHERE", and
"analyse this query".

---

## Coverage check

| Exam topic | Problems |
|---|---|
| SELECT / projection / row filter | A1, A5, A6 |
| GROUP BY and "in each" | A2, A9, C5–C8 |
| WHERE vs HAVING in one query | A3, A10, C3, C9 |
| All five join types | B1–B5 |
| Self-join / hierarchy | B6, F7 |
| Anti-join ("has no …") | B8–B11, I1, I2 |
| Empty groups, COUNT(*) vs COUNT(col) | B7, B13, C2, J1 |
| Three-table and M:N joins | A11, A12, B12, A13 |
| Subqueries: scalar, IN, EXISTS, ANY/ALL, derived, correlated | D1–D12 |
| Analyse / debug a query | A7, A8, C10, J5 |
| DDL, data types, keys | A14, E4, E7, H3 |
| Constraints (CHECK, FK, integrity) | A15, E5, E6 |
| ON DELETE CASCADE | A16, E8 |
| Views and updatability | F1–F3 |
| Indexes and when they fail | F4, F5 |
| Procedures, triggers, DCL | F6–F8 |
| Transactions and ACID | G1–G5 |
| Normalization to 3NF | H1–H4 |
| ER diagram mapped to tables | I1–I7 |
| NULL semantics | C2, C4, D10, J2, J9 |
| Execution order | J10 |
