-- =========================================
-- 1. DATABASE INFORMATION
-- =========================================
SELECT VERSION();   -- Displays the installed MySQL server version.
SHOW DATABASES;     -- Displays all available databases.
SELECT DATABASE(); -- Displays the currently selected database.
                    -- Returns NULL if no database is selected.

-- =========================================
-- 2. DATABASE CREATION & SELECTION
-- =========================================
CREATE DATABASE upbank;  -- Creates a database named upbank.
USE upbank;              -- Selects upbank as the current database.
SELECT DATABASE();      -- Confirms the currently selected database.

-- =========================================
-- 3. TABLE CREATION & RENAMING
-- =========================================

CREATE TABLE customer (
    cust_id INT UNSIGNED,
    cust_name VARCHAR(100),
    cust_mob INT UNSIGNED,
    cust_city VARCHAR(100),
    cust_income INT UNSIGNED,
    cust_is_loan_eligible BOOL
);
RENAME TABLE customer TO customers; -- Renames the table from customer to customers.

-- =========================================
-- 4. ALTER TABLE, DESCRIBE & INSERT RECORDS
-- =========================================

-- ADD: Adds a new column to the existing table.
ALTER TABLE customers
ADD COLUMN cust_email VARCHAR(100);

-- DROP: Removes an existing column from the table.
ALTER TABLE customers
DROP COLUMN cust_email;

-- AFTER: Adds a new column at a specified position.
ALTER TABLE customers
ADD COLUMN cust_email VARCHAR(100)
AFTER cust_mob;

-- MODIFY: Changes the data type of an existing column.
ALTER TABLE customers
MODIFY COLUMN cust_mob CHAR(10);

-- RENAME: Changes the name of an existing column.
ALTER TABLE customers
RENAME COLUMN cust_mob TO cust_phone;

-- DESCRIBE: Displays the structure and details of the table.
DESCRIBE customers;

-- INSERT: Adds new records into the table.
INSERT INTO customers (
    cust_id,
    cust_name,
    cust_phone,
    cust_email,
    cust_city,
    cust_income,
    cust_is_loan_eligible
)
VALUES
    (1, 'Rahul', '9845012345', 'rahul@gmail.com', 'Bengaluru', 690000, 1),
    (2, 'Anu', '9840065425', 'anu@gmail.com', 'Chennai', 1200000, 0);

-- INSERT: Another way to use INSERT Command without coloumns list and order matters here     
INSERT INTO customers 
VALUES 
(3, 'Kiran', '9876543210', 'kiran@gmail.com', 'Hyderabad', 780000, 1),
(4, 'Sneha', '8765432109', 'sneha@gmail.com', 'Pune', 450000, 0);


-- =========================================
-- 5. SELECT, TRUNCATE, UPDATE & DELETE
-- =========================================

-- SELECT: Retrieve all columns from the table.
SELECT *
FROM customers;

-- SELECT: Retrieve only the specified columns.
SELECT cust_id, cust_income, cust_is_loan_eligible
FROM customers;

-- TRUNCATE: Remove all records while retaining the table structure.
TRUNCATE TABLE customers;

-- UPDATE: Modify existing records using a WHERE condition.
UPDATE customers SET cust_city = 'Mumbai' WHERE cust_id = 1;

-- DELETE: Remove records that satisfy the WHERE condition.
DELETE FROM customers WHERE cust_id > 4;

-- =========================================
-- 6. SELECT, WHERE & OPERATORS
-- =========================================

-- 1. WHERE: Retrieve customers who are eligible for a loan.
SELECT *
FROM customers
WHERE cust_is_loan_eligible = 1;

-- 2. AND: Retrieve loan-eligible customers based in Bengaluru.
SELECT *
FROM customers
WHERE cust_is_loan_eligible = 1
  AND cust_city = 'Bengaluru';

-- 3. OR: Retrieve customers who are loan-eligible or based in Bengaluru.
SELECT *
FROM customers
WHERE cust_is_loan_eligible = 1
   OR cust_city = 'Bengaluru';

-- 4. IN: Match customers from either Bengaluru or Chennai.
-- IN is a convenient alternative to multiple OR conditions on the same column.
SELECT *
FROM customers
WHERE cust_city IN ('Bengaluru', 'Chennai');

-- 5. BETWEEN: Retrieve customers whose income falls within the specified range.
-- BETWEEN includes both the lower and upper boundary values.
SELECT *
FROM customers
WHERE cust_income BETWEEN 50000 AND 800000;

-- Alternative using comparison operators.
SELECT *
FROM customers
WHERE cust_income >= 50000
  AND cust_income <= 800000;

-- 6. LIKE: Retrieve email addresses starting with the letter 'k'.
-- % represents zero or more characters.
SELECT *
FROM customers
WHERE cust_email LIKE 'k%';

-- LIKE: Retrieve phone numbers starting with '98'.
SELECT *
FROM customers
WHERE cust_phone LIKE '98%';

-- =========================================
-- 7. ORDER BY, LIMIT, ALIASES & ARITHMETIC
-- =========================================

-- 1. ORDER BY: Sort customers by income in descending order.
-- DESC sorts from highest to lowest.
SELECT *
FROM customers
ORDER BY cust_income DESC;

-- 2. WHERE + ORDER BY: Retrieve loan-eligible customers
-- and sort them by income from highest to lowest.
SELECT *
FROM customers
WHERE cust_is_loan_eligible = 1
ORDER BY cust_income DESC;

-- ORDER BY can also sort text columns alphabetically.
-- ASC sorts in ascending order; DESC sorts in descending order.

-- 3. LIMIT: Retrieve the two customers with the highest income.
SELECT *
FROM customers
ORDER BY cust_income DESC
LIMIT 2;

-- =========================================
-- 8. DCL (DATA CONTROL LANGUAGE)
-- =========================================

-- DCL: Data Control Language is used to control access and permissions for database users.
-- The two main DCL commands are:
-- 1. GRANT: Provides privileges to database users.
-- 2. REVOKE: Removes privileges from database users.

-- =========================================
-- 8.1. CREATE USER & DROP USER
-- =========================================

-- DROP USER: Deletes an existing database user.
-- IF EXISTS prevents an error if the user does not exist.
-- 'username'@'host' identifies the database user.
-- localhost means the user can connect from the local machine.

DROP USER IF EXISTS 'madhusudhan28'@'localhost';

-- CREATE USER: Creates a new MySQL database user.
-- IDENTIFIED BY specifies the password for the user.

CREATE USER 'madhusudhan28'@'localhost' IDENTIFIED BY 'Madhu123';

-- =========================================
-- 8.2. GRANT PRIVILEGES
-- =========================================

-- GRANT: Provides specific permissions to a database user.
-- SELECT: Allows the user to retrieve records.
-- INSERT: Allows the user to insert new records.
-- ON upbank.customers: Specifies the database and table.
-- TO: Specifies the user receiving the privileges.

GRANT SELECT, INSERT ON upbank.customers TO 'madhusudhan28'@'localhost';

-- SHOW GRANTS: Displays the privileges assigned to a user.
-- Helps verify which permissions the user currently has.

SHOW GRANTS FOR 'madhusudhan28'@'localhost';

-- =========================================
-- 8.3. REVOKE SPECIFIC PRIVILEGES
-- =========================================
-- REVOKE: Removes previously granted privileges from a user.
-- Here, SELECT and INSERT permissions are removed from the customers table.
-- The user will no longer be able to perform these operations unless they have the permissions through another grant or role.

REVOKE SELECT, INSERT ON upbank.customers FROM 'madhusudhan28'@'localhost';

-- =========================================
-- 8.4. GRANT ALL PRIVILEGES
-- =========================================

-- GRANT ALL PRIVILEGES: Provides all privileges available  at the specified database level.
-- upbank.* means all tables within the upbank database.
-- This does not automatically grant global privileges across the entire MySQL server.

GRANT ALL PRIVILEGES ON upbank.* TO 'madhusudhan28'@'localhost';
SHOW GRANTS FOR 'madhusudhan28'@'localhost';

-- =========================================
-- 8.5. REVOKE ALL PRIVILEGES
-- =========================================

-- REVOKE ALL PRIVILEGES: Removes the privileges granted at the specified database level.
-- Here, all privileges on the upbank database are revoked.
-- This does not necessarily remove privileges granted at other levels or through roles.

REVOKE ALL PRIVILEGES ON upbank.* FROM 'madhusudhan28'@'localhost';

-- =========================================
-- 9. INSERT RECORDS WITH NULL VALUES
-- =========================================
-- NULL: Represents a missing or unknown value.
-- It is different from 0 or an empty string ('').

INSERT INTO customers (
    cust_id,
    cust_name,
    cust_phone,
    cust_email,
    cust_city,
    cust_income,
    cust_is_loan_eligible
)
VALUES
    (4, 'Sneha', '8765432109', 'sneha@gmail.com', 'Chennai', 450000, NULL),
    (5, 'Divya', NULL, 'divya@gmail.com', 'Hyderabad', 820000, 1);
    
-- =========================================
-- 10. ALIASES (AS KEYWORD)
-- =========================================
-- ALIAS: Gives a temporary name to a column or expression in the output of a SELECT statement.
-- AS: Used to assign an alias.
-- The original column name in the table remains unchanged.

-- Example 1: Assigning an alias to a mathematical expression.
SELECT 5 + 5 * 6 - 2 / 4 + 50 AS compute;

-- Example 2: Creating a calculated column using an alias.
-- pre_approved_loan is a temporary column name in the result.
-- Here, the pre-approved loan amount is calculated as 10 times the customer's income.

SELECT cust_name, cust_income, cust_income * 10 AS pre_approved_loan
FROM customers;
-- =========================================
-- 11. MATHEMATICAL FUNCTIONS
-- =========================================
-- Mathematical functions are used to perform calculations  and mathematical operations on numeric values.

-- 1. MOD(): Returns the remainder after division.
SELECT MOD(7, 2);

-- 2. POWER(): Raises a number to the specified power. POWER(2, 3) means 2 raised to the power of 3.
SELECT POWER(2, 3);

-- 3. SQRT(): Returns the square root of a number.
SELECT SQRT(49);

-- 4. GREATEST(): Returns the largest value from the list of specified expressions.
SELECT GREATEST(7, 88, 10, 5, 63);

-- 5. LEAST(): Returns the smallest value from the list of specified expressions.
SELECT LEAST(7, 88, 10, 5, 63);

-- 6. ABS(): Returns the absolute (positive) value of a number by removing its negative sign.
SELECT ABS(-963.548);

-- 7. ROUND(): Rounds a number to the nearest integer when the decimal places argument is not specified.
SELECT ROUND(1234.567);

-- ROUND(): Can also round a number to a specified number of decimal places.
SELECT ROUND(1234.567, 2);

-- 8. CEIL(): Returns the smallest integer greater than or equal to the specified number.
SELECT CEIL(4.2);

-- 9. FLOOR(): Returns the largest integer less than or equal to the specified number.
SELECT FLOOR(4.8);

-- 10. TRUNCATE(): Removes decimal digits without rounding. The second argument specifies the number of decimal places.
SELECT TRUNCATE(4.789, 1);

-- 11. EXP(): Returns e raised to the specified power. e is approximately 2.71828.
SELECT EXP(1);

-- 12. LOG(): Returns the natural logarithm (base e) of the specified number.
SELECT LOG(2.718287828459045);

-- 13. RAND(): Generates a random decimal number greater than or equal to 0 and less than 1.
-- Multiplying by 100 generates a random decimal greater than or equal to 0 and less than 100.
SELECT RAND() * 100;

-- 14. RAND() + ROUND(): Generates a random number and rounds it to the nearest integer.
SELECT ROUND(RAND() * 100);

-- =========================================
-- 12. STRING FUNCTIONS
-- =========================================
-- String functions are used to manipulate, modify, extract, compare and analyse text values.

-- =========================================
-- 12.1. ASCII & CHARACTER LENGTH FUNCTIONS
-- =========================================

-- 1. ASCII(): Returns the ASCII value of the first character in the specified string.
SELECT ASCII('MADHUSUDHAN');

-- 2. CHAR_LENGTH(): Returns the number of characters in the specified string, including spaces.
SELECT CHAR_LENGTH('MADHUSUDHAN V');

-- 3. CHARACTER_LENGTH(): Performs the same operation as CHAR_LENGTH().
SELECT CHARACTER_LENGTH('MADHUSUDHAN V');

-- 4. LENGTH(): Returns the length of a string in bytes. For multibyte characters, the byte count may differ from the character count.
SELECT LENGTH('MADHUSUDHAN V');

-- =========================================
-- 12.2. CONCATENATION FUNCTIONS
-- =========================================

-- 1. CONCAT(): Combines two or more strings into one string.
SELECT CONCAT('ABC', 'DEF', 'GHI');

-- 2. CONCAT_WS(): Combines multiple strings using a specified separator (WS = With Separator).
-- Here, the pipe symbol (|) separates each string.
SELECT CONCAT_WS('|', 'Up Bank', 'Bengaluru', 'IFSC UPBK00001');

-- =========================================
-- 12.3. UPPERCASE & LOWERCASE FUNCTIONS
-- =========================================

-- 1. LCASE(): Converts all characters in a string into lowercase.
SELECT LCASE('MADHUSUDHAN V');

-- 2. LOWER(): Performs the same operation as LCASE().
SELECT LOWER('MADHUSUDHAN V');

-- 3. UCASE(): Converts all characters in a string
-- into uppercase.
SELECT UCASE('madhusudhan v');

-- 4. UPPER(): Performs the same operation as UCASE().
SELECT UPPER('madhusudhan v');

-- =========================================
-- 12.4. LEFT, RIGHT & LOCATE FUNCTIONS
-- =========================================

-- 1. LEFT(): Extracts a specified number of characters
-- from the left side of a string.
-- Here, extracts the first 2 characters.
SELECT LEFT('MADHUSUDHAN', 2);

-- 2. RIGHT(): Extracts a specified number of characters  from the right side of a string.
-- Here, extracts the last 3 characters.
SELECT RIGHT('MADHUSUDHAN', 3);

-- 3. LOCATE(): Returns the position of the first occurrence of a specified substring within another string.
-- Positions start from 1.
-- Returns 0 if the substring is not found.
SELECT LOCATE('S', 'Madhusudhan');

-- =========================================
-- 12.5. TRIM FUNCTIONS
-- =========================================
-- 1. LTRIM(): Removes leading spaces from the left side of a string.
SELECT LTRIM('      Madhusudhan');

-- 2. RTRIM(): Removes trailing spaces from the right side of a string.
SELECT RTRIM('     Madhusudhan    ');

-- 3. TRIM(): Removes leading and trailing spaces from both sides of a string.
-- Spaces within the string remain unchanged.
SELECT TRIM('         Madhusudhan   V ');

-- =========================================
-- 12.6. REPEAT, REPLACE & REVERSE FUNCTIONS
-- =========================================
-- 1. REPEAT(): Repeats a specified string a given number of times.
--
-- Here, the dollar symbol ($) is repeated 100 times.
SELECT REPEAT('$', 100);

-- 2. REPLACE(): Replaces all occurrences of a specified substring with another substring.
-- Syntax: REPLACE(original_string, old_string, new_string)

SELECT REPLACE('abc def abc acb', 'ab', 'def');

-- 3. REVERSE(): Reverses the characters in a string.
SELECT REVERSE('ABC');

-- =========================================
-- 12.7. STRING COMPARISON FUNCTIONS
-- =========================================

-- STRCMP(): Compares two strings lexicographically.
-- Returns:
-- -1 : First string is smaller than the second string.
--  0 : Both strings are equal.
--  1 : First string is greater than the second string.
-- Comparison is based on the applicable collation.

SELECT STRCMP('cacd', 'cbcd');

-- =========================================
-- 12.8. SUBSTRING FUNCTIONS
-- =========================================

-- 1. SUBSTR(): Extracts a portion of a string
-- starting from the specified position.
-- Syntax: SUBSTR(string, start_position, length)
-- Here, extracts 2 characters starting from position 3.
SELECT SUBSTR('MADHUSUDHAN', 3, 2);

-- 2. SUBSTRING(): Performs the same operation as SUBSTR().
SELECT SUBSTRING('MADHUSUDHAN', 3, 2);

-- =========================================
-- 12.9. LPAD & RPAD FUNCTIONS
-- =========================================

-- 1. LPAD(): Adds characters to the left side of a string until it reaches the specified total length.
-- Syntax: LPAD(string, total_length, padding_string)
-- Here, adds zeros to the left if padding is required.
SELECT LPAD('423', 6, '0');

-- 2. RPAD(): Adds characters to the right side of a string until it reaches the specified total length.
-- Here, adds zeros to the right until the total length is 6.
SELECT RPAD('423.1', 6, '0');
