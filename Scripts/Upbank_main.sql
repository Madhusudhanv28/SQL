-- ═════════════════════════════════════════════════════════════
-- STEP 1 : THE UP BANK SCHEMA (constraints & relationships)
--   customers 1 ── 1 kyc
--   customers 1 ── M loans 1 ── M loan_repayments
--   customers 1 ── M deposits
--   A customer is a borrower if they have a loan, a saver if they have a deposit, or both.
-- ═════════════════════════════════════════════════════════════

DROP TABLE customers;
-- One row per person.
CREATE TABLE customers (
  cust_id               INT           PRIMARY KEY ,
  cust_name             VARCHAR(60)   NOT NULL,
  cust_mob              CHAR(10)      UNIQUE NOT NULL,
  cust_email            VARCHAR(100)  UNIQUE,
  cust_city             VARCHAR(50)   NOT NULL,
  cust_dob              DATE          NOT NULL,
  cust_income           INT           NOT NULL CHECK (cust_income >= 0),
  cust_credit_score     DECIMAL(4,1)  CHECK (cust_credit_score BETWEEN 300.0 AND 900.0),
  cust_is_loan_eligible BOOLEAN       NOT NULL DEFAULT TRUE,
  cust_joined_on        DATE          NOT NULL DEFAULT (CURRENT_DATE)
);

INSERT INTO customers (cust_id, cust_name, cust_mob, cust_email, cust_city, cust_dob,
                       cust_income, cust_credit_score, cust_is_loan_eligible, cust_joined_on)
VALUES
(1, 'Arjun',  '9123456780', 'arjun@gmail.com',  'Bengaluru', '1994-06-22',  650000, 780.0, DEFAULT, '2021-04-10'),
(2, 'Keshav', '9234567891', 'keshav@gmail.com', 'Chennai',   '1990-05-12',  480000, 690.0, TRUE,    '2020-11-02'),
(3, 'Anu',    '9345678912', 'anu@gmail.com',    'Bengaluru', '1996-06-30',  720000, 810.0, TRUE,    '2022-01-18');

-- Let MySQL number new customers from here on
ALTER TABLE customers MODIFY cust_id INT AUTO_INCREMENT;

INSERT INTO customers (cust_name, cust_mob, cust_email, cust_city, cust_dob,
                       cust_income, cust_credit_score, cust_joined_on)
VALUES ('Preeti', '9456789123', 'preeti@gmail.com', 'Pune',      '1997-06-22',  550000, 820.0, '2023-03-05'),
       ('Meera',  '9988776655', 'meera@gmail.com',  'Pune',      '1992-03-04',  900000, 845.0, '2019-08-21'),
       ('Imran',  '9012345678', NULL,               'Hyderabad', '2001-09-14',  320000, 560.0, '2025-07-01');

UPDATE customers SET cust_is_loan_eligible = FALSE WHERE cust_id = 6;   -- Imran: low score

SELECT * FROM customers;

-- ERROR demos for constraints (run one at a time):
-- INSERT INTO customers (cust_name, cust_mob, cust_city, cust_dob) VALUES ('Ravi', '9123456780', 'Delhi', '1999-01-01');  -- 1062 duplicate mobile (UNIQUE)
-- INSERT INTO customers (cust_name, cust_city, cust_dob) VALUES ('Ravi', 'Delhi', '1999-01-01');                         -- 1364 cust_mob has no default (NOT NULL)
-- UPDATE customers SET cust_credit_score = 950 WHERE cust_id = 1;                                                       -- 3819 CHECK fails (300–900)


-- KYC: exactly one record per customer. cust_id is UNIQUE, which makes the link 1 : 1.
-- Real banks never store Aadhaar or PAN as plain text; they encrypt or mask them.
CREATE TABLE kyc (
  kyc_id          INT           PRIMARY KEY AUTO_INCREMENT,
  cust_id         INT           NOT NULL UNIQUE,
  kyc_aadhar      CHAR(12)      NOT NULL UNIQUE,
  kyc_pan         CHAR(10)      NOT NULL UNIQUE,
  kyc_address     VARCHAR(255)  NOT NULL,
  kyc_id_proof    ENUM('aadhaar','passport','voter_id','driving_licence') NOT NULL,
  kyc_status      ENUM('pending','verified','rejected','expired') NOT NULL DEFAULT 'pending',
  kyc_verified_on DATE,
  kyc_verified_by VARCHAR(50),
  FOREIGN KEY (cust_id) REFERENCES customers(cust_id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
);

INSERT INTO kyc (cust_id, kyc_aadhar, kyc_pan, kyc_address, kyc_id_proof, kyc_status, kyc_verified_on, kyc_verified_by)
VALUES
(1, '234567890123', 'ABCPA1234A', '12 MG Road, Bengaluru',        'aadhaar',  'verified', '2021-04-12', 'Ramesh K'),
(2, '345678901234', 'DEFPK5678B', '9 Anna Salai, Chennai',        'passport', 'verified', '2020-11-05', 'Latha S'),
(3, '456789012345', 'GHIJK9012C', '44 Indiranagar, Bengaluru',    'aadhaar',  'verified', '2022-01-20', 'Ramesh K'),
(4, '567890123456', 'LMNOP3456D', '7 FC Road, Pune',              'voter_id', 'verified', '2023-03-07', 'Sunil P'),
(5, '678901234567', 'QRSTM7890E', '21 Koregaon Park, Pune',       'passport', 'verified', '2019-08-23', 'Sunil P'),
(6, '789012345678', 'VWXYI1234F', '3 Banjara Hills, Hyderabad',   'aadhaar',  'pending',  NULL,         NULL);

-- Domain integrity with ALTER ... ADD CONSTRAINT: PAN is 5 letters, 4 digits, 1 letter
ALTER TABLE kyc ADD CONSTRAINT chk_pan_format    CHECK (kyc_pan    REGEXP '^[A-Z]{5}[0-9]{4}[A-Z]$');
ALTER TABLE kyc ADD CONSTRAINT chk_aadhar_format CHECK (kyc_aadhar REGEXP '^[0-9]{12}$');

-- ERROR demos (run one at a time):
-- INSERT INTO kyc (cust_id, kyc_aadhar, kyc_pan, kyc_address, kyc_id_proof) VALUES (1, '111122223333', 'ZZZZZ9999Z', 'x', 'aadhaar');   -- 1062: Arjun already has a KYC row (1 : 1)
-- INSERT INTO kyc (cust_id, kyc_aadhar, kyc_pan, kyc_address, kyc_id_proof) VALUES (99, '111122223333', 'ZZZZZ9999Z', 'x', 'aadhaar');  -- 1452: customer 99 does not exist (FK)
-- UPDATE kyc SET kyc_pan = 'abc123' WHERE kyc_id = 1;                                                                                    -- 3819: chk_pan_format


-- LOANS: many loans can belong to one customer
CREATE TABLE loans (
  loan_id       INT           PRIMARY KEY AUTO_INCREMENT,
  loan_branch   VARCHAR(50)   NOT NULL,
  loan_type     VARCHAR(50)   NOT NULL,
  interest_rate DECIMAL(4,2)  NOT NULL,                  -- % per year, e.g. 12.50
  loan_amt      INT           NOT NULL CHECK (loan_amt > 0),
  time_period   INT           NOT NULL,                  -- months
  loan_status   ENUM('applied','approved','rejected','disbursed','closed') NOT NULL,
  cust_id       INT           NOT NULL,
  FOREIGN KEY (cust_id) REFERENCES customers(cust_id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
);

INSERT INTO loans (loan_branch, loan_type, interest_rate, loan_amt, time_period, loan_status, cust_id)
VALUES ('Bengaluru', 'Personal Loan', 12.50,  500000,  36, 'disbursed', 1),
       ('Chennai',   'Home Loan',      8.75, 2500000, 240, 'approved',  2),
       ('Bengaluru', 'Car Loan',       9.25,  800000,  60, 'disbursed', 3),
       ('Bengaluru', 'Personal Loan', 13.00,  150000,  12, 'closed',    1),
       ('Chennai',   'Home Loan',      8.50, 3000000, 180, 'approved',  2),
       ('Bengaluru', 'Car Loan',       9.00,  600000,  48, 'disbursed', 3);

-- DEPOSITS: many deposits can belong to one customer
CREATE TABLE deposits (
  dep_id        INT           PRIMARY KEY AUTO_INCREMENT,
  dep_branch    VARCHAR(50)   NOT NULL,
  dep_type      ENUM('savings','fixed_deposit','recurring_deposit') NOT NULL,
  interest_rate DECIMAL(4,2)  NOT NULL,
  dep_amt       INT           NOT NULL CHECK (dep_amt > 0),
  time_period   INT,                                     -- months; NULL for savings (no fixed term)
  dep_nominee   VARCHAR(60),
  dep_status    ENUM('active','matured','closed') NOT NULL DEFAULT 'active',
  cust_id       INT           NOT NULL,
  FOREIGN KEY (cust_id) REFERENCES customers(cust_id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
);

INSERT INTO deposits (dep_branch, dep_type, interest_rate, dep_amt, time_period, dep_nominee, dep_status, cust_id)
VALUES ('Bengaluru', 'fixed_deposit',     7.10, 200000,   24, 'Lakshmi', 'active',  1),
       ('Bengaluru', 'recurring_deposit', 6.50,  60000,   12, 'Ravi',    'active',  3),
       ('Pune',      'savings',           3.00,  50000, NULL, NULL,      'active',  4),
       ('Pune',      'fixed_deposit',     7.25, 300000,   36, 'Mohan',   'active',  4),
       ('Pune',      'fixed_deposit',     7.40, 500000,   60, 'Kavya',   'active',  5),
       ('Pune',      'savings',           3.00, 120000, NULL, NULL,      'active',  5),
       ('Bengaluru', 'fixed_deposit',     6.80, 100000,   12, 'Lakshmi', 'matured', 1),
       ('Bengaluru', 'savings',           3.00,  80000, NULL, NULL,      'active',  1);

-- LOAN_REPAYMENTS: many EMIs can belong to one loan (a third level for 3-table joins)
CREATE TABLE loan_repayments (
  rep_id      INT            PRIMARY KEY AUTO_INCREMENT,
  loan_id     INT            NOT NULL,
  rep_date    DATE           NOT NULL,
  rep_amount  DECIMAL(12,2)  NOT NULL CHECK (rep_amount > 0),
  rep_mode    ENUM('upi','neft','auto_debit','cash') NOT NULL,
  rep_status  ENUM('paid','late','bounced') NOT NULL DEFAULT 'paid',
  FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
);

INSERT INTO loan_repayments (loan_id, rep_date, rep_amount, rep_mode, rep_status)
VALUES (1, '2026-09-05', 16726.81, 'auto_debit', 'paid'),
       (1, '2026-10-05', 16726.81, 'auto_debit', 'paid'),
       (1, '2026-11-09', 16726.81, 'upi',        'late'),
       (3, '2026-10-10', 16703.92, 'auto_debit', 'paid'),
       (3, '2026-11-10', 16703.92, 'auto_debit', 'bounced'),
       (3, '2026-11-14', 16703.92, 'neft',       'late'),
       (6, '2026-11-01', 14931.03, 'upi',        'paid'),
       (4, '2025-12-15', 13397.59, 'neft',       'paid');
-- EMI amounts match MonthlyEMI(), the function built in STEP 7

-- ERROR demos for foreign keys (run one at a time):
-- DELETE FROM customers WHERE cust_id = 1;                                  -- 1451: Arjun still has kyc, loans and deposits (RESTRICT)
-- INSERT INTO loans (loan_branch, loan_type, interest_rate, loan_amt, time_period, loan_status, cust_id)
--   VALUES ('Pune', 'Personal Loan', 12.0, 100000, 12, 'applied', 99);      -- 1452: customer 99 does not exist

SELECT * FROM customers;
SELECT * FROM kyc;
SELECT * FROM loans;
SELECT * FROM deposits;
SELECT * FROM loan_repayments;

-- ============================================================
--             JOINS, SET OPERATORS AND CTAS
-- ============================================================


-- ============================================================
-- SECTION 1: INNER JOIN
-- ============================================================

-- CONCEPT:
-- INNER JOIN returns only matching records from both tables.
--
-- In this example:
-- customers and loans are connected using cust_id.
--
-- Only customers who have taken loans will appear.
-- Customers without loans will be excluded.
--
-- c and l are table aliases:
-- c = customers
-- l = loans
--
-- ON specifies the condition used to match records.

SELECT
    c.cust_id,
    l.cust_id AS loan_customer_id,
    c.cust_name,
    l.loan_id,
    l.loan_status
FROM customers c
INNER JOIN loans l
    ON c.cust_id = l.cust_id;


-- ============================================================
-- SECTION 2: ONE-TO-ONE RELATIONSHIP (1:1 JOIN)
-- ============================================================

-- CONCEPT:
-- One customer is associated with one KYC record.
--
-- The relationship is enforced using:
-- 1. customers.cust_id = PRIMARY KEY
-- 2. kyc.cust_id = FOREIGN KEY + UNIQUE
--
-- UNIQUE ensures that the same customer cannot have
-- multiple KYC records.
--
-- JOIN retrieves customer details along with KYC information.

SELECT
    c.cust_id,
    c.cust_name,
    k.kyc_pan,
    k.kyc_status
FROM customers c
JOIN kyc k
    ON c.cust_id = k.cust_id;


-- ============================================================
-- SECTION 3: LEFT JOIN
-- ============================================================

-- CONCEPT:
-- LEFT JOIN returns ALL records from the LEFT table
-- and matching records from the RIGHT table.
--
-- If a customer does not have a loan:
-- Loan-related columns will contain NULL.
--
-- Here:
-- LEFT TABLE  = customers
-- RIGHT TABLE = loans
--
-- Useful when we want all customers, including those
-- who have not taken any loans.

SELECT
    c.cust_id,
    c.cust_name,
    l.loan_id,
    l.loan_status
FROM customers c
LEFT JOIN loans l
    ON c.cust_id = l.cust_id;


-- ============================================================
-- SECTION 4: FIND CUSTOMERS WITHOUT LOANS
-- ============================================================

-- CONCEPT:
-- LEFT JOIN can be combined with WHERE IS NULL
-- to identify records that do not have a match.
--
-- First, LEFT JOIN keeps all customers.
-- Customers without loans receive NULL in loan_id.
-- WHERE filters only those unmatched records.

SELECT
    c.cust_id,
    c.cust_name
FROM customers c
LEFT JOIN loans l
    ON c.cust_id = l.cust_id
WHERE l.loan_id IS NULL;


-- ============================================================
-- SECTION 5: RIGHT JOIN
-- ============================================================

-- CONCEPT:
-- RIGHT JOIN returns ALL records from the RIGHT table
-- and matching records from the LEFT table.
--
-- Here:
-- LEFT TABLE  = customers
-- RIGHT TABLE = loans
--
-- Therefore, all loans will be displayed.
-- Matching customer details will also be displayed.
--
-- If no matching customer exists, customer columns
-- would contain NULL (although the FOREIGN KEY prevents
-- this situation in our database).

SELECT
    c.cust_id,
    c.cust_name,
    l.loan_id,
    l.loan_status
FROM customers c
RIGHT JOIN loans l
    ON c.cust_id = l.cust_id;


-- ============================================================
-- SECTION 6: SWAPPING TABLES IN RIGHT JOIN
-- ============================================================

-- CONCEPT:
-- Changing the position of tables changes which table
-- is preserved by RIGHT JOIN.
--
-- Here customers is on the RIGHT side.
-- Therefore, every customer will appear.
--
-- This produces the same result as:
-- customers LEFT JOIN loans.
--
-- IMPORTANT:
-- LEFT JOIN and RIGHT JOIN can achieve the same result
-- by swapping the positions of the tables.

SELECT
    c.cust_id,
    c.cust_name,
    l.loan_id,
    l.loan_status
FROM loans l
RIGHT JOIN customers c
    ON c.cust_id = l.cust_id;


-- ============================================================
-- SECTION 7: SELF JOIN
-- ============================================================

-- CONCEPT:
-- SELF JOIN means joining a table with itself.
--
-- It is useful when we need to compare records
-- within the same table.
--
-- Here, we identify different customers living
-- in the same city.
--
-- c1 and c2 are two aliases of the SAME customers table.
--
-- Condition 1:
-- c1.cust_city = c2.cust_city
-- Ensures both customers belong to the same city.
--
-- Condition 2:
-- c1.cust_id < c2.cust_id
-- Prevents a customer from matching with themselves.
-- Also prevents duplicate reversed pairs.
--
-- Example:
-- Arjun - Anu is displayed.
-- Anu - Arjun is NOT displayed.

SELECT
    c1.cust_name AS customer_1,
    c2.cust_name AS customer_2,
    c1.cust_city
FROM customers c1
JOIN customers c2
    ON c1.cust_city = c2.cust_city
    AND c1.cust_id < c2.cust_id;


-- ============================================================
-- SECTION 8: JOINING THREE TABLES
-- ============================================================

-- CONCEPT:
-- We can join multiple tables when they are connected
-- through PRIMARY KEY and FOREIGN KEY relationships.
--
-- TABLE RELATIONSHIPS:
--
-- customers 1 ---- M loans
-- loans     1 ---- M loan_repayments
--
-- FIRST JOIN:
-- customers and loans are connected using cust_id.
--
-- SECOND JOIN:
-- loans and loan_repayments are connected using loan_id.
--
-- This retrieves customer details, loan details,
-- and repayment information together.
--
-- Since INNER JOIN is used, only matching records
-- across all three tables will appear.
--
-- ORDER BY:
-- First sorts customers alphabetically.
-- Then sorts repayment dates in descending order.

SELECT
    c.cust_name,
    l.loan_type,
    r.rep_date,
    r.rep_amount,
    r.rep_status
FROM customers c
JOIN loans l
    ON c.cust_id = l.cust_id
JOIN loan_repayments r
    ON l.loan_id = r.loan_id
ORDER BY
    c.cust_name,
    r.rep_date DESC;


-- ============================================================
-- SECTION 9: MULTIPLE LEFT JOINS
--          AND COUNT(DISTINCT)
-- ============================================================

-- CONCEPT:
-- A customer can be BOTH a borrower and a saver.
--
-- Borrower = Customer who has taken a loan.
-- Saver    = Customer who has a deposit.
--
-- We use LEFT JOIN twice to retain all customers.
--
-- FIRST LEFT JOIN:
-- customers with loans.
--
-- SECOND LEFT JOIN:
-- customers with deposits.
--
-- COUNT(DISTINCT l.loan_id):
-- Counts unique loans for each customer.
--
-- COUNT(DISTINCT d.dep_id):
-- Counts unique deposits for each customer.
--
-- WHY DISTINCT IS IMPORTANT:
--
-- Suppose Arjun has:
-- 2 loans and 3 deposits.
--
-- Joining both tables directly produces:
-- 2 x 3 = 6 combinations.
--
-- Without DISTINCT, COUNT(loan_id) would return 6
-- instead of 2.
--
-- COUNT(DISTINCT) prevents this overcounting.
--
-- GROUP BY:
-- Groups the result customer-wise.
--
-- Customers without loans or deposits will show 0
-- for the corresponding COUNT.

SELECT
    c.cust_name,
    COUNT(DISTINCT l.loan_id) AS loans_taken,
    COUNT(DISTINCT d.dep_id) AS deposits_held
FROM customers c
LEFT JOIN loans l
    ON l.cust_id = c.cust_id
LEFT JOIN deposits d
    ON d.cust_id = c.cust_id
GROUP BY
    c.cust_id,
    c.cust_name;


-- ============================================================
-- SECTION 10: SET OPERATORS - UNION
-- ============================================================

-- CONCEPT:
-- UNION combines the results of two or more SELECT queries.
--
-- It removes duplicate rows from the final result.
--
-- Both SELECT statements must have:
-- 1. The same number of columns.
-- 2. Corresponding columns with compatible data types.
--
-- Here:
-- First query retrieves customer cities.
-- Second query retrieves loan branch names.
--
-- Duplicate city/branch names appear only once.

SELECT cust_city
FROM customers

UNION

SELECT loan_branch
FROM loans;


-- ============================================================
-- SECTION 11: SET OPERATORS - UNION ALL
-- ============================================================

-- CONCEPT:
-- UNION ALL combines results from multiple SELECT queries
-- WITHOUT removing duplicate rows.
--
-- Unlike UNION, it preserves all occurrences.
--
-- Example:
-- If Bengaluru appears 3 times in the first query
-- and 3 times in the second query,
-- UNION ALL retains all 6 occurrences.
--
-- UNION ALL is generally faster than UNION because
-- it does not need to eliminate duplicates.

SELECT cust_city
FROM customers

UNION ALL

SELECT loan_branch
FROM loans;


-- ============================================================
-- SECTION 12: CTAS (CREATE TABLE AS SELECT)
-- ============================================================

-- CONCEPT:
-- CTAS stands for CREATE TABLE AS SELECT.
--
-- It creates a new table using the result of a SELECT query.
--
-- Here:
-- A new table named customers_bengaluru_copy is created.
-- Only customers belonging to Bengaluru are copied.
--
-- IMPORTANT:
-- CTAS copies the selected data and column definitions,
-- but does NOT automatically copy the original table's
-- PRIMARY KEY, FOREIGN KEY, UNIQUE and CHECK constraints.
--
-- It is useful for:
-- 1. Creating backup or snapshot tables.
-- 2. Creating filtered datasets.
-- 3. Preparing data for analysis.
-- 4. Creating temporary working datasets.

CREATE TABLE customers_bengaluru_copy AS
SELECT *
FROM customers
WHERE cust_city = 'Bengaluru';

SELECT *
FROM customers_bengaluru_copy;

-- ============================================================
-- SECTION 13: TRANSACTION CONTROL LANGUAGE (TCL)
-- ============================================================

-- CONCEPTS:
-- TCL is used to manage transactions in a database.
-- It helps maintain data consistency and control changes.

-- Commands:
-- COMMIT       : Permanently saves changes.
-- ROLLBACK     : Undoes changes made in a transaction.
-- SAVEPOINT    : Creates a temporary point within a transaction.
-- ROLLBACK TO  : Reverts changes up to a specified savepoint.
-- AUTOCOMMIT   : Controls automatic transaction commits.


-- 13.1: DISABLE AUTOCOMMIT
-- Changes will not be committed automatically.

SET AUTOCOMMIT = 0;


-- 13.2: START A TRANSACTION
-- Begins a transaction to execute multiple SQL statements together.

START TRANSACTION;


-- 13.3: INSERT CUSTOMER DETAILS
-- Adds a new customer record to the customers table.

INSERT INTO customers (
    cust_id, cust_name, cust_mob, cust_email, cust_city, cust_dob,
    cust_income, cust_credit_score, cust_is_loan_eligible, cust_joined_on
)
VALUES (
    7, 'Lakshmi', '8561234567', 'lakshmi@gmail.com', 'Tirupathi',
    '1995-01-15', 600000, 760.0, 1, '2026-12-01'
);


-- 13.4: INSERT KYC DETAILS
-- Adds KYC information for the newly inserted customer.
-- KYC verification is currently pending.

INSERT INTO kyc (
    cust_id, kyc_aadhar, kyc_pan, kyc_address, kyc_id_proof,
    kyc_status, kyc_verified_on, kyc_verified_by
)
VALUES (
    7, '890123456789', 'QRSTL7890G',
    '5 Gandhi road, Tirupathi', 'aadhaar',
    'pending', NULL, NULL
);


-- 13.5: CREATE FIRST SAVEPOINT
-- Creates a checkpoint named sp1.
-- We can roll back to this point if required.

SAVEPOINT sp1;


-- 13.6: UPDATE CUSTOMER CREDIT SCORE
-- Updates the credit score of customer 7 from 760 to 800.

UPDATE customers
SET cust_credit_score = 800.0
WHERE cust_id = 7;


-- 13.7: CREATE SECOND SAVEPOINT
-- Creates another checkpoint after the UPDATE operation.

SAVEPOINT sp2;


-- 13.8: DELETE KYC RECORD
-- Deletes the KYC record belonging to customer 7.

DELETE FROM kyc
WHERE cust_id = 7;


-- 13.9: ROLLBACK TO SAVEPOINT
-- Reverts changes made after savepoint sp2.
-- The DELETE operation is undone.
-- The UPDATE operation remains intact.

ROLLBACK TO sp2;


-- 13.10: VERIFY THE CHANGES
-- Displays customer and KYC records to verify the transaction.

SELECT * FROM customers;

SELECT * FROM kyc;


-- 13.11: COMMIT TRANSACTION
-- Permanently saves all changes made in this transaction.

COMMIT;


-- 13.12: ENABLE AUTOCOMMIT
-- Restores automatic transaction committing.

SET AUTOCOMMIT = 1;



-- ============================================================
-- SECTION 14: SUBQUERIES
-- ============================================================

-- CONCEPTS:
-- A subquery is a query written inside another SQL query.
-- The inner query executes to provide results to the outer query.

-- Types of subqueries used below:
-- 1. Subquery with aggregate functions
-- 2. Subquery with IN operator
-- 3. Subquery with NOT IN operator
-- 4. Scalar subquery
-- 5. Subquery with multiple conditions


-- 14.1: CUSTOMER-WISE TOTAL DEPOSIT AMOUNT
-- Calculates the total deposit amount held by each customer.
-- SUM() calculates the total deposit amount.
-- GROUP BY groups deposits customer-wise.
-- ORDER BY sorts customers from highest to lowest deposit amount.

SELECT
    c.cust_id,
    c.cust_name,
    SUM(d.dep_amt) AS total_amount
FROM customers c
JOIN deposits d
    ON c.cust_id = d.cust_id
GROUP BY
    c.cust_id
ORDER BY
    total_amount DESC;


-- 14.2: DISPLAY CUSTOMERS WITH THEIR LOAN DETAILS
-- Uses INNER JOIN to retrieve matching customer and loan records.
-- Only customers having corresponding loan records are displayed.

SELECT *
FROM customers c
JOIN loans l
    ON c.cust_id = l.cust_id;


-- 14.3: SUBQUERY USING IN OPERATOR
-- Retrieves customers who have taken at least one loan.
-- Inner query returns customer IDs from the loans table.
-- IN checks whether the customer ID exists in the subquery result.

SELECT *
FROM customers
WHERE cust_id IN (
    SELECT cust_id
    FROM loans
);


-- 14.4: SUBQUERY USING NOT IN OPERATOR
-- Retrieves customers who have not taken any loans.
-- NOT IN excludes customer IDs returned by the inner query.

SELECT *
FROM customers
WHERE cust_id NOT IN (
    SELECT cust_id
    FROM loans
);


-- 14.5: SUBQUERY USING AVG() AND NOT IN
-- This query is to find out who have more than avg credit score and have not taken loans.

-- Inner Query 1:
-- Calculates the average credit score of all customers.

-- Inner Query 2:
-- Retrieves customer IDs that exist in the loans table.

-- Outer Query:
-- Returns customers satisfying both conditions.

SELECT *
FROM customers
WHERE cust_credit_score > (
    SELECT AVG(cust_credit_score)
    FROM customers
)
AND cust_id NOT IN (
    SELECT cust_id
    FROM loans
);

-- 14.6: SUBQUERY USING ANY OPERATOR
-- Finds loans greater than or equal to at least one loan
-- taken by customer 3.
-- ANY checks whether at least one comparison is TRUE.
-- >= ANY effectively compares against the minimum value.

SELECT *
FROM loans
WHERE loan_amt >= ANY (
    SELECT loan_amt
    FROM loans
    WHERE cust_id = 3
);


-- 14.7: SUBQUERY USING ANY WITH AND CONDITION
-- Finds loans belonging to other customers that are greater
-- than or equal to at least one loan taken by customer 3.
-- cust_id != 3 excludes customer 3's own loans.

SELECT *
FROM loans
WHERE loan_amt >= ANY (
    SELECT loan_amt
    FROM loans
    WHERE cust_id = 3
)
AND cust_id != 3;


-- 14.3: SUBQUERY USING ALL OPERATOR
-- Finds loans greater than or equal to every loan
-- taken by customer 3.
-- ALL checks whether every comparison is TRUE.
-- >= ALL effectively compares against the maximum value.

SELECT *
FROM loans
WHERE loan_amt >= ALL (
    SELECT loan_amt
    FROM loans
    WHERE cust_id = 3
);


-- 14.4: SUBQUERY USING ALL WITH AND CONDITION
-- Finds loans belonging to other customers that are greater
-- than or equal to the maximum loan taken by customer 3.
-- cust_id != 3 excludes customer 3's own loans.

SELECT *
FROM loans
WHERE loan_amt >= ALL (
    SELECT loan_amt
    FROM loans
    WHERE cust_id = 3
)
AND cust_id != 3;


-- 14.5: CORRELATED SUBQUERY
-- Finds the highest loan taken by each customer.
-- The inner query refers to cust_id from the outer query.
-- MAX() calculates the highest loan for each customer.

SELECT *
FROM loans l1
WHERE l1.loan_amt = (
    SELECT MAX(l2.loan_amt)
    FROM loans l2
    WHERE l2.cust_id = l1.cust_id
);


-- 14.6: ROW SUBQUERY USING IN
-- Finds the biggest loan taken by every customer.
-- Inner Query: Finds the maximum loan amount for each customer.
-- Outer Query: Matches cust_id and loan_amt with the inner query.

SELECT *
FROM loans
WHERE (cust_id, loan_amt) IN (
    SELECT
        cust_id,
        MAX(loan_amt)
    FROM loans
    GROUP BY cust_id
);


-- 14.7: CORRELATED SUBQUERY WITH JOIN
-- Finds the highest loan taken by every customer
-- JOIN connects loans and customers using cust_id.
-- Correlated subquery finds the maximum loan per customer.

SELECT *
FROM loans l1
WHERE l1.loan_amt = (
    SELECT MAX(l2.loan_amt)
    FROM loans l2
    WHERE l2.cust_id = l1.cust_id
);

-- ASSIGNMENT 1 : Find the same as above along with their customer details.
SELECT *
FROM loans l1
JOIN customers c
    ON c.cust_id = l1.cust_id
WHERE l1.loan_amt = (
    SELECT MAX(l2.loan_amt)
    FROM loans l2
    WHERE l2.cust_id = l1.cust_id
);


-- 14.8: SUBQUERY USING EXISTS
-- Retrieves customers who are savers (have deposits).
-- EXISTS checks whether a matching deposit record exists.
-- Returns a customer if at least one deposit record is found.

SELECT
    cust_id,
    cust_name
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM deposits d
    WHERE d.cust_id = c.cust_id
);


-- 14.9: SUBQUERY USING NOT EXISTS
-- Retrieves customers who have never taken a loan.
-- NOT EXISTS checks whether no matching loan record exists.

SELECT
    cust_id,
    cust_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM loans l
    WHERE l.cust_id = c.cust_id
);


-- 14.10: SUBQUERY USING MULTIPLE NOT EXISTS
-- Retrieves customers who have neither loans nor deposits.
-- First NOT EXISTS checks for the absence of loans.
-- Second NOT EXISTS checks for the absence of deposits.
-- Both conditions must be TRUE.

SELECT
    cust_id,
    cust_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM loans l
    WHERE l.cust_id = c.cust_id
)
AND NOT EXISTS (
    SELECT 1
    FROM deposits d
    WHERE d.cust_id = c.cust_id
);

-- Assignment 2: Finds the total expected interest earned
-- for every type of loan, excluding closed loans.
SELECT
    loan_type,
    ROUND(
        SUM(loan_amt * interest_rate * time_period / 1200.0),
        2
    ) AS total_interest_earned
FROM loans
WHERE loan_status != 'closed'
GROUP BY loan_type;
