-- ===========================================================================
--  BANK IT WRITTEN EXAM  ·  SQL PRACTICE DATABASE  ·  SCHEMA
--  Target: PostgreSQL 16
--  Run:    psql -U postgres -d bankprep -f setup/01_schema.sql
--
--  One schema per exam scenario, so every past-paper relation keeps the
--  EXACT table and column names printed in the question paper. All
--  identifiers are lowercase and unquoted, so the mixed-case SQL you write
--  in the exam ("SELECT StudentID FROM STUDENTS") runs here verbatim.
-- ===========================================================================

-- Problem F8 creates a role. Roles live at CLUSTER level, not inside the
-- database, so dropping the schemas does not remove it and a second attempt at
-- F8 would fail with "role already exists". Clear it here so --setup always
-- hands you a clean slate.
DO $cleanup$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'teller_role') THEN
        BEGIN
            EXECUTE 'DROP OWNED BY teller_role';
            EXECUTE 'DROP ROLE teller_role';
        EXCEPTION WHEN OTHERS THEN
            RAISE NOTICE 'Could not drop teller_role (%): drop it by hand if F8 complains.', SQLERRM;
        END;
    END IF;
END
$cleanup$;

DROP SCHEMA IF EXISTS students, petsociety, empdept, joindemo, payroll,
    empflat, sales, mnchain, movies, bank, library, cascade_demo, unf,
    sandbox CASCADE;

CREATE SCHEMA students;      COMMENT ON SCHEMA students     IS 'Officer IT 09.05.2026 Q10 - STUDENTS';
CREATE SCHEMA petsociety;    COMMENT ON SCHEMA petsociety   IS 'Officer IT 2024 Q15 - Pet Society';
CREATE SCHEMA empdept;       COMMENT ON SCHEMA empdept      IS 'Officer IT 03.01.2026 Q15 - EMPLOYEES/DEPARTMENTS';
CREATE SCHEMA joindemo;      COMMENT ON SCHEMA joindemo     IS 'Guide ch.13 - the five join types, verified output';
CREATE SCHEMA payroll;       COMMENT ON SCHEMA payroll      IS 'Officer IT 14.10.2023 Q1 - analyse-the-query';
CREATE SCHEMA empflat;       COMMENT ON SCHEMA empflat      IS 'Employee(EmpID,Name,Department,Salary) - GROUP BY drill';
CREATE SCHEMA sales;         COMMENT ON SCHEMA sales        IS 'Sales(region,...) - HAVING with two conditions';
CREATE SCHEMA mnchain;       COMMENT ON SCHEMA mnchain      IS 'S/T/U/R/Q - double many-to-many';
CREATE SCHEMA movies;        COMMENT ON SCHEMA movies       IS 'Movies/People/Genres - romantic comedies';
CREATE SCHEMA bank;          COMMENT ON SCHEMA bank         IS 'Core banking - ACID, views, triggers, indexes, anti-joins';
CREATE SCHEMA library;       COMMENT ON SCHEMA library      IS 'Library ER diagram mapped to tables';
CREATE SCHEMA cascade_demo;  COMMENT ON SCHEMA cascade_demo IS 'ON DELETE CASCADE / RESTRICT / SET NULL compared';
CREATE SCHEMA unf;           COMMENT ON SCHEMA unf          IS 'Unnormalized bank table - normalize to 3NF';
CREATE SCHEMA sandbox;       COMMENT ON SCHEMA sandbox      IS 'Empty - write your own CREATE TABLE answers here';

-- ---------------------------------------------------------------------------
-- 1. students  (Officer IT 09.05.2026, Q10)
-- ---------------------------------------------------------------------------
CREATE TABLE students.students (
    studentid   INT PRIMARY KEY,
    name        VARCHAR(50)  NOT NULL,
    department  VARCHAR(20)  NOT NULL,
    marks       NUMERIC(5,2) CHECK (marks >= 0 AND marks <= 100)
);

-- ---------------------------------------------------------------------------
-- 2. petsociety  (Officer IT 2024, Q15)
-- ---------------------------------------------------------------------------
CREATE TABLE petsociety.animals (
    id            INT PRIMARY KEY,
    name          VARCHAR(40) NOT NULL,
    prevowner     VARCHAR(40),              -- NULL = stray, no previous owner
    dateadmitted  DATE NOT NULL,
    type          VARCHAR(20) NOT NULL
);

CREATE TABLE petsociety.adopter (
    psin          INT PRIMARY KEY,
    name          VARCHAR(40) NOT NULL,
    address       VARCHAR(80),
    otheranimals  INT DEFAULT 0
);

CREATE TABLE petsociety.adoption (
    animalid      INT NOT NULL REFERENCES petsociety.animals(id),
    psin          INT NOT NULL REFERENCES petsociety.adopter(psin),
    adoptdate     DATE NOT NULL,
    chipno        INT UNIQUE,
    PRIMARY KEY (animalid, psin)
);

-- ---------------------------------------------------------------------------
-- 3. empdept  (Officer IT 03.01.2026, Q15)
-- ---------------------------------------------------------------------------
CREATE TABLE empdept.departments (
    deptid    INT PRIMARY KEY,
    deptname  VARCHAR(30) NOT NULL
);

CREATE TABLE empdept.employees (
    id      INT PRIMARY KEY,
    name    VARCHAR(40) NOT NULL,
    deptid  INT REFERENCES empdept.departments(deptid)   -- nullable on purpose
);

-- ---------------------------------------------------------------------------
-- 4. joindemo  (guide ch.13 - reproduces the printed verified output exactly)
-- ---------------------------------------------------------------------------
CREATE TABLE joindemo.dept (
    deptid    INT PRIMARY KEY,
    deptname  VARCHAR(30) NOT NULL
);

CREATE TABLE joindemo.emp (
    empid   INT PRIMARY KEY,
    name    VARCHAR(40) NOT NULL,
    deptid  INT REFERENCES joindemo.dept(deptid),
    mgrid   INT REFERENCES joindemo.emp(empid)
);

-- ---------------------------------------------------------------------------
-- 5. payroll  (Officer IT 14.10.2023, Q1 - note: table is 'department', singular)
-- ---------------------------------------------------------------------------
CREATE TABLE payroll.department (
    department_id    INT PRIMARY KEY,
    department_name  VARCHAR(30) NOT NULL
);

CREATE TABLE payroll.employees (
    employee_id    INT PRIMARY KEY,
    name           VARCHAR(40) NOT NULL,
    salary         NUMERIC(12,2) NOT NULL,
    department_id  INT REFERENCES payroll.department(department_id),
    mgrid          INT REFERENCES payroll.employees(employee_id),
    hire_date      DATE,
    email          VARCHAR(60)      -- deliberately NOT unique: duplicate drill
);

-- ---------------------------------------------------------------------------
-- 6. empflat  (Employee(EmpID, Name, Department, Salary) - denormalized)
-- ---------------------------------------------------------------------------
CREATE TABLE empflat.employee (
    empid       INT PRIMARY KEY,
    name        VARCHAR(40) NOT NULL,
    department  VARCHAR(30),
    salary      NUMERIC(12,2)        -- some NULLs: COUNT(*) vs COUNT(salary)
);

-- ---------------------------------------------------------------------------
-- 7. sales  (region / avg / count with a two-part HAVING)
-- ---------------------------------------------------------------------------
CREATE TABLE sales.sales (
    sales_id     INT PRIMARY KEY,
    salesman     VARCHAR(40) NOT NULL,
    region       VARCHAR(30) NOT NULL,
    sale_amount  NUMERIC(12,2) NOT NULL,
    sale_date    DATE NOT NULL
);

-- ---------------------------------------------------------------------------
-- 8. mnchain  (two chained many-to-many relationships)
-- ---------------------------------------------------------------------------
CREATE TABLE mnchain.s (sid INT PRIMARY KEY, a VARCHAR(20));
CREATE TABLE mnchain.t (tid INT PRIMARY KEY, b VARCHAR(20));
CREATE TABLE mnchain.u (uid INT PRIMARY KEY, c VARCHAR(20));

CREATE TABLE mnchain.r (
    sid INT NOT NULL REFERENCES mnchain.s(sid),
    tid INT NOT NULL REFERENCES mnchain.t(tid),
    d   VARCHAR(20),
    PRIMARY KEY (sid, tid)
);

CREATE TABLE mnchain.q (
    tid INT NOT NULL REFERENCES mnchain.t(tid),
    uid INT NOT NULL REFERENCES mnchain.u(uid),
    e   VARCHAR(20),
    PRIMARY KEY (tid, uid)
);

-- ---------------------------------------------------------------------------
-- 9. movies
-- ---------------------------------------------------------------------------
CREATE TABLE movies.movies (
    mid    INT PRIMARY KEY,
    title  VARCHAR(80) NOT NULL,
    year   INT
);

CREATE TABLE movies.people (
    pid   INT PRIMARY KEY,
    name  VARCHAR(50) NOT NULL
);

CREATE TABLE movies.genres (
    gid    INT PRIMARY KEY,
    genre  VARCHAR(30) NOT NULL
);

CREATE TABLE movies.hasrole (
    pid   INT NOT NULL REFERENCES movies.people(pid),
    mid   INT NOT NULL REFERENCES movies.movies(mid),
    role  VARCHAR(40),
    PRIMARY KEY (pid, mid)
);

CREATE TABLE movies.hasgenre (
    gid  INT NOT NULL REFERENCES movies.genres(gid),
    mid  INT NOT NULL REFERENCES movies.movies(mid),
    PRIMARY KEY (gid, mid)
);

-- ---------------------------------------------------------------------------
-- 10. bank  (core banking - the workhorse schema)
--     Covers: CHECK constraints, anti-joins, correlated subqueries, self-join,
--     views, indexes, triggers, stored procedures, transactions/ACID.
-- ---------------------------------------------------------------------------
CREATE TABLE bank.branch (
    branch_code  VARCHAR(10) PRIMARY KEY,
    branch_name  VARCHAR(50) NOT NULL,
    city         VARCHAR(30) NOT NULL,
    assets       NUMERIC(15,2)
);

CREATE TABLE bank.customer (
    cust_id    INT PRIMARY KEY,
    name       VARCHAR(50) NOT NULL,
    nid        VARCHAR(20) UNIQUE,
    phone      VARCHAR(20),
    city       VARCHAR(30),
    opened_on  DATE NOT NULL
);

CREATE TABLE bank.account (
    acc_no       INT PRIMARY KEY,
    cust_id      INT NOT NULL REFERENCES bank.customer(cust_id),
    branch_code  VARCHAR(10) NOT NULL REFERENCES bank.branch(branch_code),
    acc_type     VARCHAR(15) NOT NULL
                 CHECK (acc_type IN ('SAVINGS','CURRENT','FD','DPS')),
    -- The past-paper constraint: a balance that can never go negative.
    balance      NUMERIC(15,2) NOT NULL DEFAULT 0
                 CONSTRAINT chk_balance_non_negative CHECK (balance >= 0),
    opened_on    DATE NOT NULL,
    status       VARCHAR(10) NOT NULL DEFAULT 'ACTIVE'
                 CHECK (status IN ('ACTIVE','DORMANT','CLOSED'))
);

CREATE TABLE bank.transactions (
    txn_id     INT PRIMARY KEY,
    acc_no     INT NOT NULL REFERENCES bank.account(acc_no),
    txn_date   DATE NOT NULL,
    txn_type   VARCHAR(10) NOT NULL CHECK (txn_type IN ('DEPOSIT','WITHDRAW','TRANSFER')),
    amount     NUMERIC(15,2) NOT NULL CHECK (amount > 0),
    narration  VARCHAR(80)
);

CREATE TABLE bank.loan (
    loan_no       INT PRIMARY KEY,
    cust_id       INT NOT NULL REFERENCES bank.customer(cust_id),
    branch_code   VARCHAR(10) NOT NULL REFERENCES bank.branch(branch_code),
    loan_type     VARCHAR(20),
    amount        NUMERIC(15,2) NOT NULL,
    disbursed_on  DATE,
    status        VARCHAR(12) DEFAULT 'RUNNING'
);

CREATE TABLE bank.employee (
    emp_id       INT PRIMARY KEY,
    name         VARCHAR(50) NOT NULL,
    designation  VARCHAR(30),
    branch_code  VARCHAR(10) REFERENCES bank.branch(branch_code),
    salary       NUMERIC(12,2),
    mgr_id       INT REFERENCES bank.employee(emp_id),   -- self-join / hierarchy
    joined_on    DATE,
    email        VARCHAR(60)
);

-- Target of the audit trigger (Problem set section F).
CREATE TABLE bank.audit_log (
    audit_id     SERIAL PRIMARY KEY,
    table_name   VARCHAR(30),
    acc_no       INT,
    old_balance  NUMERIC(15,2),
    new_balance  NUMERIC(15,2),
    changed_by   VARCHAR(40),
    changed_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------------------------
-- 11. library  (the Library ER diagram, mapped to tables)
-- ---------------------------------------------------------------------------
CREATE TABLE library.author (
    author_id  INT PRIMARY KEY,
    name       VARCHAR(50) NOT NULL,
    country    VARCHAR(30)
);

CREATE TABLE library.book (
    book_id    INT PRIMARY KEY,
    title      VARCHAR(80) NOT NULL,
    author_id  INT REFERENCES library.author(author_id),
    isbn       VARCHAR(20) UNIQUE,
    category   VARCHAR(30),
    copies     INT DEFAULT 1 CHECK (copies >= 0)
);

CREATE TABLE library.member (
    member_id    INT PRIMARY KEY,
    name         VARCHAR(50) NOT NULL,
    member_type  VARCHAR(20) CHECK (member_type IN ('STUDENT','FACULTY','STAFF')),
    joined_on    DATE
);

CREATE TABLE library.issue (
    issue_id     INT PRIMARY KEY,
    book_id      INT NOT NULL REFERENCES library.book(book_id),
    member_id    INT NOT NULL REFERENCES library.member(member_id),
    issue_date   DATE NOT NULL,
    due_date     DATE NOT NULL,
    return_date  DATE                    -- NULL = still out
);

-- ---------------------------------------------------------------------------
-- 12. cascade_demo  (the ON DELETE question - all three behaviours side by side)
-- ---------------------------------------------------------------------------
-- Each variant gets its OWN managers table. If all three child tables
-- referenced one parent, the RESTRICT constraint would block the DELETE and
-- you could never observe CASCADE or SET NULL at all.
CREATE TABLE cascade_demo.managers_c (mgr_id INT PRIMARY KEY, name VARCHAR(40) NOT NULL);
CREATE TABLE cascade_demo.managers_r (mgr_id INT PRIMARY KEY, name VARCHAR(40) NOT NULL);
CREATE TABLE cascade_demo.managers_s (mgr_id INT PRIMARY KEY, name VARCHAR(40) NOT NULL);

CREATE TABLE cascade_demo.employees_cascade (
    emp_id  INT PRIMARY KEY,
    name    VARCHAR(40) NOT NULL,
    mgr_id  INT REFERENCES cascade_demo.managers_c(mgr_id) ON DELETE CASCADE
);

CREATE TABLE cascade_demo.employees_restrict (
    emp_id  INT PRIMARY KEY,
    name    VARCHAR(40) NOT NULL,
    mgr_id  INT REFERENCES cascade_demo.managers_r(mgr_id) ON DELETE RESTRICT
);

CREATE TABLE cascade_demo.employees_setnull (
    emp_id  INT PRIMARY KEY,
    name    VARCHAR(40) NOT NULL,
    mgr_id  INT REFERENCES cascade_demo.managers_s(mgr_id) ON DELETE SET NULL
);

-- ---------------------------------------------------------------------------
-- 13. unf  (guide ch.17.5 - one flat table to decompose to 3NF)
--     No primary key on purpose: that is part of the exercise.
-- ---------------------------------------------------------------------------
CREATE TABLE unf.bank_unf (
    br_name   VARCHAR(40),
    br_city   VARCHAR(30),
    assets    NUMERIC(15,2),
    acc_name  VARCHAR(40),
    acc_num   INT,
    balance   NUMERIC(15,2)
);
