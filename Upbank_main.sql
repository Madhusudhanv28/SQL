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

-- ====================================
-- JOINS
-- =====================================

-- INNER JOIN: Only customers who have loan
SELECT c.cust_id,l.cust_id, c.cust_name, l.loan_id, l.loan_status
FROM customers c INNER JOIN loans l ON c.cust_id = l.cust_id;

-- 1 : 1 join: every customer with their  KYC status
SELECT c.cust_id, c.cust_name, k.kyc_pan, k.kyc_status
FROM customers c JOIN kyc k ON c.cust_id = k.cust_id;

-- LEFT JOIN: every customer, NULLs where there is no loan
SELECT c.cust_id,l.cust_id, c.cust_name, l.loan_id, l.loan_status
FROM customers c LEFT JOIN loans l ON c.cust_id = l.cust_id;