# SQL Practice Kit — Bank IT Written Exam

A real PostgreSQL database plus 97 problems covering **every SQL question in your
Question Bank and lecture notes**, with a self-grader so you get immediate feedback.

The exam is handwritten. You still practise this way because typing a query, getting
it wrong, and seeing *exactly which rows* are wrong burns the pattern in far deeper
than reading a solved answer ever will.

---

## One-time setup

1. Check `pgconfig.json`. Your server currently accepts the `postgres` user with an
   **empty password**, which is what the file already has, so there is nothing to change.
   If you later set a password, put it in the `password` field. (This file is gitignored.)

2. Build the database:

   ```
   cd "F:\Bank IT Job Study Material\_Prepared by Claude\SQL_Practice"
   python check.py --setup
   ```

   This creates the `bankprep` database, 14 schemas and 38 tables.
   Safe to re-run at any time — it rebuilds the practice schemas from scratch,
   which is also how you undo any damage from an experiment.

---

`PROBLEMS.md` is the index: all 97 problems in one place with a coverage table, useful for
skimming and for revision. The *same question text* is embedded at the top of every
`answers/<id>.sql`, so day to day you can work from the answer files alone.

## The practice loop — in VS Code

Everything is pre-wired. SQLTools and its PostgreSQL driver are installed, and the
`bankprep` connection is already in `.vscode/settings.json` — no wizard to click through.

1. Open `answers/A4.sql`. **The question is at the top of the file** — along with which
   exam it came from, the tables and columns you may use (primary keys marked `*`), and a
   hint. You never need another window open.
2. **Write the query on paper first.** This is the exam skill.
3. Type it under `-- your answer below:`. The file already begins with
   `SET search_path TO petsociety;`, so the paper's own table names resolve without
   qualifying them.
4. **`Ctrl+Alt+R`** — runs the whole file and shows the rows in a pane beside your code.
   (The very first time, pick *bankprep (SQL practice)* from the connection list.
   If it ever asks for a password, press Enter — the account has none.)
   Note: SQLTools' own `Ctrl+E Ctrl+E` is *Run Selected Query* — it needs you to
   highlight the SQL first, and it clashes with VS Code's quick-open. `Ctrl+Alt+R`
   is bound to *Run This File*, which runs the `SET search_path` line and your
   query together, as one session. That is what you want.
5. **`Ctrl+Shift+B`** — grades it. `PASS`, or `FAIL` with the rows you are missing and
   the rows you invented.
6. Only when genuinely stuck: `Ctrl+Shift+P` → *Run Task* → **SQL: Show the reference answer**.

Step 4 shows you *what your query returns*; step 5 tells you *whether it is right*. Use both:
seeing the wrong rows is what teaches you, and the PASS is what confirms it.

All tasks live under `Ctrl+Shift+P` → *Run Task*:

| Task | Does |
|---|---|
| SQL: Grade this answer | `Ctrl+Shift+B` — grades the file you are editing |
| SQL: Run this answer | prints the rows without grading |
| SQL: Show the reference answer | reveals the model answer and its notes |
| SQL: Progress — list all problems | how many you have answered |
| SQL: Grade everything answered so far | one line per problem |
| SQL: Rebuild the database from scratch | undoes any experiment |

The SQLTools sidebar (the database icon) also gives you a tree of all 14 schemas and
40 tables — click a table to see its rows, which is handy for checking your assumptions
about the data before you write a query.

## The same thing from a terminal

```
python check.py --list          # see all 97 problems and what you have answered
python check.py A4              # grade one
python check.py A4 --run        # just run it
python check.py A4 --show       # reveal the answer
```

Other commands:

| Command | Does |
|---|---|
| `python check.py --all` | grade everything you have answered, one line each |
| `python check.py A4 --run` | just run your query and print the rows |
| `python check.py A4 --show` | reveal the reference answer and its teaching notes |
| `python check.py --setup` | rebuild the database |

**Grading is by result set, not by text.** Any query returning the right rows passes.
Row order is only checked on problems where the question demands an order. Numbers are
compared to 4 decimal places, so `ROUND()` will not fail you.

33 problems are marked `[manual]` — DDL, DML, triggers, transactions, normalization.
A result-set comparison is meaningless for those, so write your answer, run it in psql,
then compare against the model answer with `--show`.

---

## Working in psql directly

If you prefer the raw client:

```
"C:\Program Files\PostgreSQL\16\bin\psql.exe" -U postgres -d bankprep
```

Each exam scenario lives in its own schema, so the paper's table names are kept exactly.
Set the schema once and the question's SQL runs verbatim:

```sql
SET search_path TO petsociety;
\dt                        -- list this scenario's tables
\d adoption                -- describe one table
SELECT * FROM animals;
```

Useful psql commands: `\dn` schemas · `\dt` tables · `\d name` structure ·
`\x` toggle wide output · `\timing` show query time · `\e` edit in an editor · `\q` quit.

---

## The scenarios

| Schema | Tables | Where it comes from |
|---|---|---|
| `students` | students | Officer IT 09.05.2026 Q10 |
| `petsociety` | animals, adopter, adoption | Officer IT 2024 Q15 |
| `empdept` | employees, departments | Officer IT 03.01.2026 Q15 |
| `joindemo` | emp, dept | guide ch.13 — the five join types |
| `payroll` | employees, department | Officer IT 14.10.2023 Q1 |
| `empflat` | employee | Employee(EmpID,Name,Department,Salary) |
| `sales` | sales | SO IT — region/avg/count with HAVING |
| `mnchain` | s, t, u, r, q | Question Bank Final Q8 — double M:N |
| `movies` | movies, people, genres, hasrole, hasgenre | Question Bank Final Q5 |
| `bank` | branch, customer, account, transactions, loan, employee, audit_log | ACID, views, triggers, indexes, anti-joins |
| `library` | author, book, member, issue | the Library ER diagram, mapped |
| `cascade_demo` | managers_c/r/s + three employee tables | the ON DELETE question |
| `unf` | bank_unf | normalize to 3NF |
| `sandbox` | *(empty)* | write your own CREATE TABLE answers here |

Every table carries deliberate edge cases — an employee with no department, a department
with no employees, a customer with no account, an account with no transactions, an animal
type with zero adoptions, NULL salaries, tied salaries, duplicate emails, a group that
passes one HAVING condition but fails the other. Those edge cases *are* the exam: they
are how an examiner tells whether you understand joins or have memorised their names.

Where your `A2_Database_SQL_Complete_Guide.pdf` prints a "Verified output" block, the
data here is the same data that produced it, so the screen matches the PDF. Do not add
rows to `students.students`, `joindemo.*` or `payroll.*`, or those printed outputs drift.

---

## Suggested order

| Day | Do | Why |
|---|---|---|
| 1 | Section A (A1–A13) | the actual past-paper queries — highest value per minute |
| 2 | Sections B and C | joins and GROUP BY/HAVING are in nearly every paper |
| 3 | Section D | subqueries, especially D2 vs D3 (correlated or not) |
| 4 | Sections E, F, G | DDL, constraints, views, triggers, ACID — mostly written answers |
| 5 | Sections H and I | normalization and the ER schema |
| 6 | Section J | the discriminators — the gap between a 6 and a 9 |
| 7 | `--list`, redo every FAIL from memory, on paper | retrieval practice is what makes it stick |

Then: cover the answers in Chapter 15 of the guide and write all of them out by hand
again, in one sitting, with correct keyword capitalisation and a semicolon on every
statement.
