-- ===========================================================================
--  BANK IT WRITTEN EXAM  ·  SQL PRACTICE DATABASE  ·  SEED DATA
--  Run AFTER 01_schema.sql
--
--  Where your A2 guide prints a "Verified output" block, the data here is
--  IDENTICAL to the data that produced it -- so the answer you get on screen
--  is the answer printed in your PDF. Do not add rows to those tables
--  (students.students, joindemo.*, payroll.*) or the printed outputs drift.
-- ===========================================================================

-- --- 1. students -----------------------------------------------------------
-- The 6 rows printed in guide 15.1, plus ONE extra: Mukul, on exactly 80.
-- He is there to punish ">= 80". The question says "more than 80", so he must
-- be excluded -- and because he is excluded from every marks > 80 query, the
-- guide's printed verified output for 15.1 Part I and Part II is unchanged.
INSERT INTO students.students (studentid, name, department, marks) VALUES
  (1, 'Rahim',  'CSE', 85),
  (2, 'Karim',  'CSE', 92),
  (3, 'Jamal',  'EEE', 78),
  (4, 'Sumi',   'EEE', 88),
  (5, 'Nadia',  'BBA', 95),
  (6, 'Tanvir', 'CSE', 60),
  (7, 'Mukul',  'EEE', 80);   -- exactly 80: the > vs >= boundary

-- --- 2. petsociety ---------------------------------------------------------
-- Edge cases: stray animals (prevowner NULL); animals never adopted (6, 7);
-- Rabbit = a type with ZERO adoptions, for the LEFT JOIN / COUNT(col) drill.
INSERT INTO petsociety.animals (id, name, prevowner, dateadmitted, type) VALUES
  (1, 'Lily',  'Farhana', '2024-05-01', 'Cat'),
  (2, 'Tommy', 'Rafiq',   '2024-05-03', 'Dog'),
  (3, 'Misty', NULL,      '2024-05-10', 'Cat'),
  (4, 'Bruno', 'Shamim',  '2024-06-02', 'Dog'),
  (5, 'Kiwi',  'Nusrat',  '2024-06-15', 'Bird'),
  (6, 'Snowy', NULL,      '2024-06-20', 'Rabbit'),
  (7, 'Rocky', 'Jamil',   '2024-06-25', 'Dog');

INSERT INTO petsociety.adopter (psin, name, address, otheranimals) VALUES
  (101, 'Arif',   'Dhanmondi, Dhaka', 1),
  (102, 'Sadia',  'Uttara, Dhaka',    0),
  (103, 'Imran',  'Agrabad, Chattogram', 2),
  (104, 'Rumana', 'Zindabazar, Sylhet',  0);

INSERT INTO petsociety.adoption (animalid, psin, adoptdate, chipno) VALUES
  (1, 101, '2024-06-30', 9001),   -- Cat
  (3, 102, '2024-06-30', 9002),   -- Cat
  (2, 101, '2024-06-30', 9003),   -- Dog
  (4, 104, '2024-06-15', 9005),   -- Dog, different date
  (5, 103, '2024-07-01', 9004);   -- Bird, next day: must be excluded

-- --- 3. empdept ------------------------------------------------------------
-- Audit (40) has no employees; Nadia (5) has no department.
INSERT INTO empdept.departments (deptid, deptname) VALUES
  (10, 'IT'), (20, 'HR'), (30, 'Finance'), (40, 'Audit');

INSERT INTO empdept.employees (id, name, deptid) VALUES
  (1, 'Rahim', 10),
  (2, 'Karim', 20),
  (3, 'Jamal', 10),
  (4, 'Sumi',  30),
  (5, 'Nadia', NULL);

-- --- 4. joindemo -----------------------------------------------------------
-- Guide ch.13: INNER 3 rows, LEFT 4, RIGHT 4, FULL 5, CROSS 12.
INSERT INTO joindemo.dept (deptid, deptname) VALUES
  (10, 'IT'), (20, 'HR'), (30, 'Audit');

INSERT INTO joindemo.emp (empid, name, deptid, mgrid) VALUES
  (1, 'Rahim', 10,   NULL),
  (2, 'Karim', 20,   1),
  (3, 'Jamal', 10,   1),
  (4, 'Sumi',  NULL, 2);

-- --- 5. payroll ------------------------------------------------------------
-- Guide 15.4: IT(90000,85000,80000) HR(95000,40000) Finance(88000,87000).
-- Company-wide AVG = 565000/7 = 80714.285714...
-- Audit (40) has no employees. Shila shares Rahim's email (duplicate drill).
INSERT INTO payroll.department (department_id, department_name) VALUES
  (10, 'IT'), (20, 'HR'), (30, 'Finance'), (40, 'Audit');

INSERT INTO payroll.employees
  (employee_id, name, salary, department_id, mgrid, hire_date, email) VALUES
  (1, 'Rahim',  90000, 10, NULL, '2015-03-01', 'rahim@bank.bd'),
  (2, 'Karim',  85000, 10, 1,    '2017-06-15', 'karim@bank.bd'),
  (3, 'Jamal',  80000, 10, 1,    '2019-01-10', 'jamal@bank.bd'),
  (4, 'Sumi',   95000, 20, NULL, '2014-02-20', 'sumi@bank.bd'),
  (5, 'Nadia',  40000, 20, 4,    '2021-08-05', 'nadia@bank.bd'),
  (6, 'Tanvir', 88000, 30, 1,    '2016-11-11', 'tanvir@bank.bd'),
  (7, 'Shila',  87000, 30, 6,    '2018-04-23', 'rahim@bank.bd');

-- --- 6. empflat ------------------------------------------------------------
-- Employee 8 has a NULL salary: that separates COUNT(*) from COUNT(salary)
-- and shows AVG ignoring NULL (Finance averages 91500, not 61000).
-- Employee 12 has a NULL department, which GROUP BY keeps as its own group.
-- Employees 10 and 11 share a salary, which breaks MAX-based answers.
-- Operations has exactly one employee.
INSERT INTO empflat.employee (empid, name, department, salary) VALUES
  (1,  'Abdul Karim',     'IT',         78000),
  (2,  'Farhana Yesmin',  'IT',         92000),
  (3,  'Mehedi Hasan',    'IT',         65000),
  (4,  'Shahin Alam',     'HR',         54000),
  (5,  'Nasrin Akter',    'HR',         61000),
  (6,  'Rakib Hossain',   'Finance',    88000),
  (7,  'Taslima Begum',   'Finance',    95000),
  (8,  'Imtiaz Ahmed',    'Finance',    NULL),
  (9,  'Jahid Hasan',     'Operations', 47000),
  (10, 'Sabina Yasmin',   'Audit',      72000),
  (11, 'Kamrul Islam',    'Audit',      72000),   -- salary tie with 10
  (12, 'Rezaul Karim',    NULL,         58000);   -- no department

-- --- 7. sales --------------------------------------------------------------
-- Built so the two HAVING conditions (avg > 50000 AND count >= 5) each
-- eliminate a different region -- you cannot pass by guessing:
--   Dhaka       6 sales, avg 72,000  -> passes BOTH
--   Chattogram  5 sales, avg 58,000  -> passes BOTH
--   Sylhet      7 sales, avg 42,000  -> enough sales, average too low
--   Khulna      3 sales, avg 95,000  -> high average, too few sales
--   Rajshahi    2 sales, avg 30,000  -> fails both
INSERT INTO sales.sales (sales_id, salesman, region, sale_amount, sale_date) VALUES
  (1,  'Hasan',   'Dhaka',      60000, '2026-01-12'),
  (2,  'Hasan',   'Dhaka',      95000, '2026-01-28'),
  (3,  'Mitu',    'Dhaka',      72000, '2026-02-05'),
  (4,  'Mitu',    'Dhaka',      55000, '2026-02-19'),
  (5,  'Rony',    'Dhaka',      80000, '2026-03-03'),
  (6,  'Rony',    'Dhaka',      70000, '2026-03-21'),
  (7,  'Shuvo',   'Chattogram', 50000, '2026-01-09'),
  (8,  'Shuvo',   'Chattogram', 65000, '2026-01-30'),
  (9,  'Lima',    'Chattogram', 52000, '2026-02-14'),
  (10, 'Lima',    'Chattogram', 60000, '2026-03-02'),
  (11, 'Lima',    'Chattogram', 63000, '2026-03-27'),
  (12, 'Babul',   'Sylhet',     30000, '2026-01-07'),
  (13, 'Babul',   'Sylhet',     45000, '2026-01-22'),
  (14, 'Tania',   'Sylhet',     38000, '2026-02-02'),
  (15, 'Tania',   'Sylhet',     52000, '2026-02-18'),
  (16, 'Tania',   'Sylhet',     40000, '2026-02-26'),
  (17, 'Sohel',   'Sylhet',     49000, '2026-03-11'),
  (18, 'Sohel',   'Sylhet',     40000, '2026-03-29'),
  (19, 'Polash',  'Khulna',     90000, '2026-01-18'),
  (20, 'Polash',  'Khulna',    100000, '2026-02-23'),
  (21, 'Jui',     'Khulna',     95000, '2026-03-15'),
  (22, 'Alamin',  'Rajshahi',   25000, '2026-02-08'),
  (23, 'Alamin',  'Rajshahi',   35000, '2026-03-19');

-- --- 8. mnchain ------------------------------------------------------------
-- s=1 reaches u=100 through TWO different t values (10 and 11), so the join
-- returns (1,100) twice. That duplicate is exactly why the paper says
-- "Use SELECT and not SELECT DISTINCT".
INSERT INTO mnchain.s (sid, a) VALUES (1, 'alpha'), (2, 'beta'), (3, 'gamma');
INSERT INTO mnchain.t (tid, b) VALUES (10, 'B-ten'), (11, 'B-eleven'), (12, 'B-twelve');
INSERT INTO mnchain.u (uid, c) VALUES (100, 'C-hundred'), (101, 'C-one-o-one'), (102, 'C-one-o-two');

INSERT INTO mnchain.r (sid, tid, d) VALUES
  (1, 10, 'd1'), (1, 11, 'd2'), (2, 11, 'd3'), (2, 12, 'd4'), (3, 12, 'd5');

INSERT INTO mnchain.q (tid, uid, e) VALUES
  (10, 100, 'e1'), (11, 100, 'e2'), (11, 101, 'e3'), (12, 102, 'e4');

-- --- 9. movies -------------------------------------------------------------
-- Romantic comedies = BOTH Romance (1) AND Comedy (2): movies 1 and 4 -> answer 2.
-- Movie 3 is comedy only, movie 6 is romance+drama: both are near-miss traps.
-- Movie 5 has no cast recorded, for the LEFT JOIN drill.
INSERT INTO movies.genres (gid, genre) VALUES
  (1, 'Romance'), (2, 'Comedy'), (3, 'Action'), (4, 'Drama'), (5, 'Thriller');

INSERT INTO movies.movies (mid, title, year) VALUES
  (1, 'Love in Dhaka',   2019),
  (2, 'The Big Heist',   2021),
  (3, 'Laugh Out Loud',  2020),
  (4, 'Monsoon Hearts',  2022),
  (5, 'Night Chase',     2023),
  (6, 'Second Chance',   2018);

INSERT INTO movies.hasgenre (gid, mid) VALUES
  (1, 1), (2, 1),     -- Love in Dhaka  : Romance + Comedy  <- rom-com
  (3, 2), (5, 2),     -- The Big Heist  : Action + Thriller
  (2, 3),             -- Laugh Out Loud : Comedy only
  (1, 4), (2, 4),     -- Monsoon Hearts : Romance + Comedy  <- rom-com
  (3, 5),             -- Night Chase    : Action
  (1, 6), (4, 6);     -- Second Chance  : Romance + Drama

INSERT INTO movies.people (pid, name) VALUES
  (1, 'Shabnur'), (2, 'Riaz'), (3, 'Chanchal'), (4, 'Jaya'), (5, 'Mosharraf');

INSERT INTO movies.hasrole (pid, mid, role) VALUES
  (1, 1, 'Lead'), (2, 1, 'Lead'),
  (2, 2, 'Lead'), (5, 2, 'Villain'),
  (3, 3, 'Lead'),
  (1, 4, 'Lead'), (4, 4, 'Support'),
  (4, 6, 'Lead');

-- --- 10. bank --------------------------------------------------------------
-- Deliberate edge cases, each one the answer to a different exam question:
--   RAJ001       : a branch with no accounts and no employees
--   customer 7   : a customer with no account   (LEFT JOIN ... IS NULL)
--   account 106  : an account with no transactions, balance 0
--   customers 2,4,6,7 : have accounts but no loan
--   emp 4 and 7  : identical salaries (a tie, to break MAX-based answers)
--   mgr_id       : a real hierarchy, for the self-join
INSERT INTO bank.branch (branch_code, branch_name, city, assets) VALUES
  ('DHK001', 'Motijheel',    'Dhaka',      850000000),
  ('DHK002', 'Gulshan',      'Dhaka',     1200000000),
  ('CTG001', 'Agrabad',      'Chattogram', 640000000),
  ('SYL001', 'Zindabazar',   'Sylhet',     310000000),
  ('RAJ001', 'Shaheb Bazar', 'Rajshahi',   150000000);

INSERT INTO bank.customer (cust_id, name, nid, phone, city, opened_on) VALUES
  (1, 'Abdul Karim',    '1990123456789', '01711000001', 'Dhaka',      '2019-01-15'),
  (2, 'Farhana Yesmin', '1992123456789', '01711000002', 'Dhaka',      '2020-03-22'),
  (3, 'Mehedi Hasan',   '1988123456789', '01711000003', 'Chattogram', '2018-07-09'),
  (4, 'Nasrin Akter',   '1995123456789', '01711000004', 'Sylhet',     '2021-11-30'),
  (5, 'Rakib Hossain',  '1991123456789', '01711000005', 'Dhaka',      '2022-05-18'),
  (6, 'Taslima Begum',  '1993123456789', '01711000006', 'Chattogram', '2023-02-14'),
  (7, 'Jahid Hasan',    '1996123456789', '01711000007', 'Dhaka',      '2024-09-01'),
  (8, 'Sabina Yasmin',  '1985123456789', '01711000008', 'Sylhet',     '2017-04-25');

INSERT INTO bank.account (acc_no, cust_id, branch_code, acc_type, balance, opened_on, status) VALUES
  (101, 1, 'DHK001', 'SAVINGS', 125000, '2019-01-15', 'ACTIVE'),
  (102, 1, 'DHK001', 'FD',      500000, '2020-06-01', 'ACTIVE'),
  (103, 2, 'DHK002', 'CURRENT',  87500, '2020-03-22', 'ACTIVE'),
  (104, 3, 'CTG001', 'SAVINGS',  42000, '2018-07-09', 'ACTIVE'),
  (105, 4, 'SYL001', 'SAVINGS',  15000, '2021-11-30', 'DORMANT'),
  (106, 5, 'DHK002', 'SAVINGS',      0, '2022-05-18', 'ACTIVE'),
  (107, 6, 'CTG001', 'DPS',     230000, '2023-02-14', 'ACTIVE'),
  (108, 8, 'SYL001', 'CURRENT',  95000, '2017-04-25', 'ACTIVE'),
  (109, 2, 'DHK002', 'DPS',     310000, '2021-01-10', 'ACTIVE'),
  (110, 3, 'CTG001', 'FD',      750000, '2019-09-20', 'CLOSED');

-- NOTE: balance is the account's CURRENT balance, not the sum of the rows
-- below -- the transaction log here is a recent slice, as in a real system.
INSERT INTO bank.transactions (txn_id, acc_no, txn_date, txn_type, amount, narration) VALUES
  (1,  101, '2026-01-05', 'DEPOSIT',   50000, 'Salary credit'),
  (2,  101, '2026-01-18', 'WITHDRAW',  12000, 'ATM Motijheel'),
  (3,  101, '2026-02-07', 'DEPOSIT',   50000, 'Salary credit'),
  (4,  101, '2026-02-22', 'TRANSFER',  25000, 'To acc 103'),
  (5,  101, '2026-03-06', 'DEPOSIT',   50000, 'Salary credit'),
  (6,  102, '2026-01-30', 'DEPOSIT',  100000, 'FD top-up'),
  (7,  103, '2026-01-11', 'DEPOSIT',   75000, 'Cheque clearing'),
  (8,  103, '2026-02-22', 'DEPOSIT',   25000, 'From acc 101'),
  (9,  103, '2026-03-14', 'WITHDRAW',  40000, 'Cash counter'),
  (10, 104, '2026-01-09', 'DEPOSIT',   18000, 'Cash deposit'),
  (11, 104, '2026-02-15', 'WITHDRAW',   5000, 'ATM Agrabad'),
  (12, 105, '2026-01-21', 'WITHDRAW',   2000, 'ATM Sylhet'),
  (13, 107, '2026-01-02', 'DEPOSIT',   20000, 'DPS instalment'),
  (14, 107, '2026-02-02', 'DEPOSIT',   20000, 'DPS instalment'),
  (15, 107, '2026-03-02', 'DEPOSIT',   20000, 'DPS instalment'),
  (16, 108, '2026-01-16', 'DEPOSIT',  150000, 'Business receipt'),
  (17, 108, '2026-02-11', 'WITHDRAW',  60000, 'Supplier payment'),
  (18, 108, '2026-03-25', 'WITHDRAW',  30000, 'Supplier payment'),
  (19, 109, '2026-02-10', 'DEPOSIT',   15000, 'DPS instalment'),
  (20, 109, '2026-03-10', 'DEPOSIT',   15000, 'DPS instalment');

INSERT INTO bank.loan (loan_no, cust_id, branch_code, loan_type, amount, disbursed_on, status) VALUES
  (1001, 1, 'DHK001', 'HOME',     2500000, '2021-03-01', 'RUNNING'),
  (1002, 3, 'CTG001', 'CAR',      1200000, '2022-07-15', 'RUNNING'),
  (1003, 5, 'DHK002', 'PERSONAL',  300000, '2023-01-20', 'CLOSED'),
  (1004, 1, 'DHK001', 'PERSONAL',  150000, '2024-02-10', 'RUNNING'),
  (1005, 8, 'SYL001', 'SME',       900000, '2020-11-05', 'DEFAULT');

INSERT INTO bank.employee
  (emp_id, name, designation, branch_code, salary, mgr_id, joined_on, email) VALUES
  (1,  'Kamal Uddin',     'Manager', 'DHK001', 145000, NULL, '2012-01-10', 'kamal@bank.bd'),
  (2,  'Sharmin Sultana', 'Officer', 'DHK001',  78000, 1,    '2016-05-20', 'sharmin@bank.bd'),
  (3,  'Rafiqul Islam',   'Officer', 'DHK001',  82000, 1,    '2015-08-14', 'rafiqul@bank.bd'),
  (4,  'Nusrat Jahan',    'Cashier', 'DHK001',  52000, 1,    '2019-03-05', 'nusrat@bank.bd'),
  (5,  'Tanvir Ahmed',    'Manager', 'DHK002', 150000, NULL, '2011-06-18', 'tanvir@bank.bd'),
  (6,  'Shahana Begum',   'Officer', 'DHK002',  95000, 5,    '2017-09-25', 'shahana@bank.bd'),
  (7,  'Masud Rana',      'Cashier', 'DHK002',  52000, 5,    '2020-02-11', 'masud@bank.bd'),
  (8,  'Lutfor Rahman',   'Manager', 'CTG001', 138000, NULL, '2013-04-30', 'lutfor@bank.bd'),
  (9,  'Shirin Akter',    'Officer', 'CTG001',  71000, 8,    '2018-12-01', 'shirin@bank.bd'),
  (10, 'Jamil Hossain',   'Manager', 'SYL001', 120000, NULL, '2014-07-22', 'jamil@bank.bd'),
  (11, 'Rubel Mia',       'Officer', 'SYL001',  68000, 10,   '2021-10-09', 'rubel@bank.bd'),
  (12, 'Polash Sarker',   'Cashier', 'DHK002',  48000, 5,    '2022-03-14', 'polash@bank.bd');

-- --- 11. library -----------------------------------------------------------
-- Book 6 was never issued; member 4 never borrowed. Issue 2 and 3 are overdue
-- and still out; issue 4 was returned late; issue 5 is out but not yet due.
INSERT INTO library.author (author_id, name, country) VALUES
  (1, 'Humayun Ahmed',       'Bangladesh'),
  (2, 'Muhammed Zafar Iqbal','Bangladesh'),
  (3, 'Chinua Achebe',       'Nigeria'),
  (4, 'Jane Austen',         'United Kingdom');

INSERT INTO library.book (book_id, title, author_id, isbn, category, copies) VALUES
  (1, 'Himu',                 1, '978-984-0001', 'Fiction',  3),
  (2, 'Misir Ali',            1, '978-984-0002', 'Fiction',  2),
  (3, 'Amar Bondhu Rashed',   2, '978-984-0003', 'Juvenile', 4),
  (4, 'Things Fall Apart',    3, '978-984-0004', 'Fiction',  1),
  (5, 'Pride and Prejudice',  4, '978-984-0005', 'Classic',  2),
  (6, 'Bhoyonkor Bhuture',    2, '978-984-0006', 'Juvenile', 1);

INSERT INTO library.member (member_id, name, member_type, joined_on) VALUES
  (1, 'Robin Sarkar',  'STUDENT', '2024-01-10'),
  (2, 'Sadia Afrin',   'STUDENT', '2024-02-15'),
  (3, 'Dr. Anisur R.', 'FACULTY', '2023-08-01'),
  (4, 'Kabir Ahmed',   'STAFF',   '2024-06-20');

INSERT INTO library.issue (issue_id, book_id, member_id, issue_date, due_date, return_date) VALUES
  (1, 1, 1, '2026-11-01', '2026-11-15', '2026-11-12'),
  (2, 2, 1, '2026-12-01', '2026-12-15', NULL),
  (3, 3, 2, '2026-12-10', '2026-12-24', NULL),
  (4, 4, 3, '2026-10-05', '2026-10-19', '2026-10-30'),
  (5, 5, 2, '2026-12-20', '2027-01-03', NULL),
  (6, 1, 3, '2026-09-01', '2026-09-15', '2026-09-14');

-- --- 12. cascade_demo ------------------------------------------------------
-- The same three employees under the same manager, in three independent
-- parent/child pairs that differ ONLY in the ON DELETE rule.
-- Delete manager 1 from each parent in turn and compare.
INSERT INTO cascade_demo.managers_c (mgr_id, name) VALUES
  (1, 'Karim'), (2, 'Rahim'), (3, 'Sultana');
INSERT INTO cascade_demo.managers_r (mgr_id, name) VALUES
  (1, 'Karim'), (2, 'Rahim'), (3, 'Sultana');
INSERT INTO cascade_demo.managers_s (mgr_id, name) VALUES
  (1, 'Karim'), (2, 'Rahim'), (3, 'Sultana');

INSERT INTO cascade_demo.employees_cascade (emp_id, name, mgr_id) VALUES
  (1, 'Employee A', 1), (2, 'Employee B', 1), (3, 'Employee C', 2), (4, 'Employee D', NULL);
INSERT INTO cascade_demo.employees_restrict (emp_id, name, mgr_id) VALUES
  (1, 'Employee A', 1), (2, 'Employee B', 1), (3, 'Employee C', 2), (4, 'Employee D', NULL);
INSERT INTO cascade_demo.employees_setnull (emp_id, name, mgr_id) VALUES
  (1, 'Employee A', 1), (2, 'Employee B', 1), (3, 'Employee C', 2), (4, 'Employee D', NULL);

-- --- 13. unf ---------------------------------------------------------------
-- Note the redundancy: Motijheel's assets are repeated on every row. That is
-- the update anomaly you are asked to describe, then remove.
INSERT INTO unf.bank_unf (br_name, br_city, assets, acc_name, acc_num, balance) VALUES
  ('Motijheel', 'Dhaka',       850000000, 'Abdul Karim',    101, 125000),
  ('Motijheel', 'Dhaka',       850000000, 'Abdul Karim',    102, 500000),
  ('Motijheel', 'Dhaka',       850000000, 'Farhana Yesmin', 103,  87500),
  ('Gulshan',   'Dhaka',      1200000000, 'Mehedi Hasan',   104,  42000),
  ('Gulshan',   'Dhaka',      1200000000, 'Nasrin Akter',   105,  15000),
  ('Agrabad',   'Chattogram',  640000000, 'Rakib Hossain',  106, 230000);

-- ===========================================================================
ANALYZE;
