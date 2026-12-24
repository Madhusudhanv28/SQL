-- ═════════════════════════════════════════════════════════════
-- STEP 0 : BASICS ON A PRACTICE TABLE (DDL · DML · DQL · DCL · functions)
-- ═════════════════════════════════════════════════════════════
DROP DATABASE IF EXISTS upbank;          -- lets the script be re-run from scratch

SELECT VERSION();
SHOW DATABASES;
SELECT DATABASE();                       -- NULL: no database selected yet

CREATE DATABASE upbank;
USE upbank;
SELECT DATABASE();                       -- upbank

-- Practice table: no keys or constraints yet (they come in STEP 1).
-- Created as "customer" so we can demo RENAME TABLE.

CREATE TABLE customer (
    cust_id      INT UNSIGNED,
    cust_name    VARCHAR(100),
    cust_mob     INT UNSIGNED,           -- deliberately wrong: fixed with MODIFY below
    cust_city    VARCHAR(100),
    cust_income  INT UNSIGNED,
    cust_is_loan_eligible BOOL           -- BOOL = BOOLEAN = TINYINT(1): stores 1 / 0
);

RENAME TABLE customer TO customers;

-- DROP TABLE customers;
-- DROP DATABASE Upbank;

-- ALTER TABLE [table] ADD / DROP / MODIFY / RENAME COLUMN [column];
ALTER TABLE customers ADD COLUMN cust_email VARCHAR(100);
ALTER TABLE customers DROP COLUMN cust_email;
ALTER TABLE customers ADD COLUMN cust_email VARCHAR(100)
 AFTER cust_mob;
 
-- INT UNSIGNED tops out at 4,294,967,295, so a mobile like 9876543210 would fail
-- (Error 1264: out of range). Mobiles are text: no maths, and they can start with 0 or +.
ALTER TABLE customers MODIFY COLUMN cust_mob CHAR(10);
ALTER TABLE customers RENAME COLUMN cust_mob TO cust_phone;

DESCRIBE customers;

TRUNCATE TABLE customers;

INSERT INTO customers 
(cust_id,cust_name,cust_phone,cust_email,cust_city,
                       cust_income, cust_is_loan_eligible)
VALUES (1, 'Rahul', '9845012345', 'rahul@gmail.com', 'Bengaluru',  690000, 1),
       (2, 'Anu',   '9840065425', 'anu@gmail.com',   'Chennai',   1200000, 0);

-- Without a column list, values must follow the table's column order exactly:
-- cust_id, cust_name, cust_phone, cust_email, cust_city, cust_income, cust_is_loan_eligible
INSERT INTO customers VALUES
(3, 'Kiran', '9876543210', 'kiran@gmail.com', 'Hyderabad', 780000, 1),
(4, 'Sneha', '8765432109', 'sneha@gmail.com', 'Pune',      450000, 0);

SELECT * FROM customers;
SELECT cust_name, cust_income, cust_is_loan_eligible FROM customers;
-- SELECT DISTINCT cust_city FROM customers;

-- WHERE with comparison, AND / OR, IN, BETWEEN, LIKE
-- Use single quotes for text. Double quotes work in MySQL by default,
-- but standard SQL reads them as column names.
SELECT * FROM customers WHERE cust_is_loan_eligible = 1;
SELECT * FROM customers WHERE cust_is_loan_eligible = 1 AND cust_city = 'Bengaluru';
SELECT * FROM customers WHERE cust_is_loan_eligible = 1 OR cust_city = 'Bengaluru' OR cust_income > 60000;
-- SELECT * FROM customers WHERE cust_city = 'Bengaluru' OR cust_city = 'Chennai';
SELECT * FROM customers WHERE cust_city IN ('Bengaluru', 'Chennai');
SELECT * FROM customers WHERE cust_income >= 500000 AND cust_income <= 800000;
SELECT * FROM customers WHERE cust_income BETWEEN 500000 AND 800000;
SELECT * FROM customers WHERE cust_email LIKE 'k%';       -- starts with k
SELECT * FROM customers WHERE cust_email LIKE 'k%';       -- starts with k
SELECT * FROM customers WHERE cust_name LIKE '_n%';       -- second letter is "n"

-- ORDER BY, LIMIT, aliases and arithmetic
SELECT * FROM customers ORDER BY cust_income DESC LIMIT 2;

SELECT * FROM customers WHERE cust_is_loan_eligible = 1 ORDER BY cust_income DESC;

UPDATE customers SET cust_city = 'Mumbai' WHERE cust_id = 1;
-- UPDATE customers SET cust_city = 'Delhi';   -- no WHERE: changes EVERY row

DELETE FROM customers where cust_id=4;

SHOW TABLES;
DESCRIBE customers;

-- Users & privileges (DCL)
-- Create the user BEFORE asking for its grants (SHOW GRANTS on a missing user = Error 1141)
DROP USER IF EXISTS 'kaushik7'@'localhost';

CREATE USER 'kaushik7'@'localhost' IDENTIFIED BY 'Learn@Sql2026';

GRANT SELECT, INSERT ON upbank.customers TO 'kaushik7'@'localhost';
SHOW GRANTS FOR 'kaushik7'@'localhost';
-- Testing as kaushik7 in a second Workbench connection? Its INSERT only becomes
-- visible to root after it is committed (autocommit ON, or run COMMIT there).
REVOKE SELECT, INSERT ON upbank.customers FROM 'kaushik7'@'localhost';

GRANT ALL PRIVILEGES ON upbank.* TO 'kaushik7'@'localhost';
SHOW GRANTS FOR 'kaushik7'@'localhost';
REVOKE ALL PRIVILEGES ON upbank.* FROM 'kaushik7'@'localhost';

-- NULL values: Sneha's eligibility and Divya's phone are not known yet
INSERT INTO customers VALUES
(4, 'Sneha', '8765432109', 'sneha@gmail.com', 'Chennai',   450000, NULL),
(5, 'Divya', NULL,         'divya@gmail.com', 'Hyderabad', 820000, 1);
SELECT * FROM customers;
SELECT * FROM customers WHERE cust_phone IS NULL;      -- "= NULL" never matches: use IS NULL


SELECT 5 + 5 * 6 - 2 / 4 + 50 AS compute;
SELECT cust_name, cust_income, cust_income * 10 AS pre_approved_loan FROM customers;

-- Math functions
SELECT MOD(7, 2);
SELECT POWER(2, 3);
SELECT SQRT(49);
SELECT GREATEST(7, 88, 10, 5, 63);
SELECT LEAST(7, 88, 10, 5, 63);
SELECT ABS(-963.548);
SELECT ROUND(1234.567);
SELECT CEIL(4.01);
SELECT FLOOR(4.8);
SELECT TRUNCATE(4.789,1);
SELECT EXP(1);
SELECT LOG(2.718281828459045);
SELECT RAND()*100;
SELECT ROUND(RAND() * 100);

-- String functions
SELECT ASCII('AUSHIK');                 -- code of the FIRST character only (75)
SELECT CHAR_LENGTH('KAUSHIK N');
SELECT CHARACTER_LENGTH('KAUSHIK N');
SELECT LENGTH('KAUSHIK N');              -- bytes, not characters
SELECT CONCAT('ABC', 'DEF', 'GHI');
SELECT CONCAT_WS(' | ', 'Up Bank', 'Bengaluru', 'IFSC UPBK0000123');   -- with a separator
SELECT LCASE('KAUSHIK');
SELECT LOWER('KAUSHIK');
SELECT UCASE('abc');
SELECT UPPER('abc');
SELECT LEFT('KAUSHIK', 2);
SELECT RIGHT('KAUSHIK', 3);
SELECT LOCATE('K', 'Kaushik');          -- 2: comparison ignores case
SELECT LTRIM('     KAUSHIK');
SELECT RTRIM('     KAUSHIK             ');
SELECT TRIM('     KAUSHIK      N   ');   -- inner spaces stay
SELECT REPEAT('$', 100);
SELECT REPLACE('abc def abc acb', 'ab', 'def');
SELECT REVERSE('ABC');
SELECT STRCMP('cacd', 'cbcd');           -- -1: 'a' sorts before 'b'
SELECT SUBSTR('KAUSHIK', 3, 2);
SELECT SUBSTRING('KAUSHIK', 3, 2);
SELECT LPAD('423215', 6, '0');               -- 000042: fixed-width account numbers
SELECT RPAD('423.1', 6, '0');

-- Date functions
SELECT CURDATE();
SELECT CURTIME();
SELECT NOW();
SELECT CURRENT_TIMESTAMP();
SELECT DATE('2026-08-18 11:41:06');
SELECT YEAR('2022-12-30 08:30:16');
SELECT MONTH('2022-12-30 08:30:16');
SELECT DAY('2022-12-30 08:30:16');
SELECT DATE_ADD('2022-12-30 08:30:16', INTERVAL 25 MINUTE);
SELECT DATE_ADD('2022-12-30 08:30:16', INTERVAL 25 YEAR);
SELECT DATE_ADD('2026-01-15', INTERVAL 36 MONTH) AS loan_end_date;
SELECT DATE_FORMAT('2022-12-30 08:30:16', '%D %M %Y %h:%i %p');
SELECT DATEDIFF('2022-10-29', '2022-11-30');   -- 29: later date first gives a positive number
SELECT EXTRACT(MONTH FROM '2022-12-30 08:30:16');
SELECT HOUR('08:57:33');
SELECT MINUTE('08:57:33');
SELECT SECOND('08:57:33');
SELECT DAYNAME('2040-12-30 09:02:11');
SELECT MONTHNAME('2020-12-30 09:02:11');
SELECT WEEKOFYEAR('2021-12-30 09:02:11');      -- one space between date and time

-- Conversion functions
SELECT CAST('2026-12-09' AS DATE);
SELECT CAST(12.75 AS SIGNED);                  -- 13: rounds to a whole number
SELECT CONVERT('500000', UNSIGNED) + 1;
SELECT 500+'1';

-- Conditional / NULL functions
SELECT COALESCE(NULL, 'abc', 'ghi', NULL);     -- first non-NULL value
SELECT IF(5 > 20, 'GREATER', 'LESSER');
SELECT IF(50 < 6, '50 is less than 6',
          IF(5 < 10, '5 is less than 1', 'Both are false')) AS condition_match;
SELECT IFNULL(NULL, 'HELLO');                  -- replaces NULL with 'HELLO'
SELECT IFNULL('abc', 'HELLO');                 -- not NULL, so 'abc' comes back
SELECT ISNULL(NULL);                           -- 1
SELECT ISNULL('abc');                          -- 0
SELECT NULLIF(10, 1);                         -- NULL when both are equal

SELECT *,
       CASE
           WHEN cust_city = 'Bengaluru' THEN 'BLR'
           WHEN cust_city = 'Chennai'   THEN 'CHN'
           WHEN cust_city = 'Mumbai'    THEN 'MUM'
           ELSE 'NA'
       END AS city_info
FROM customers;

SELECT cust_name, IFNULL(cust_phone, 'not given') AS phone FROM customers;

SELECT CONCAT(cust_id, '_', UPPER(SUBSTR(cust_name, 1, 2))) AS concatenated FROM customers;

SELECT cust_name, IFNULL(cust_phone, cust_email) AS Contact FROM customers;
SELECT * FROM customers;
-- Aggregates & grouping
SELECT COUNT(*) FROM customers;
SELECT COUNT(cust_is_loan_eligible) FROM customers;   -- NULLs are not counted
SELECT MAX(cust_income), MIN(cust_income), SUM(cust_income), AVG(cust_income) FROM customers;

SELECT cust_city, COUNT(*) FROM customers GROUP BY cust_city;
SELECT cust_is_loan_eligible, COUNT(*) FROM customers GROUP BY cust_is_loan_eligible;

SELECT cust_city, COUNT(*) FROM customers
GROUP BY cust_city HAVING COUNT(*) > 1;

SELECT cust_city, COUNT(*) FROM customers
WHERE cust_is_loan_eligible = 1
GROUP BY cust_city HAVING COUNT(*) > 1 ;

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