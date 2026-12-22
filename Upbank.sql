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
UPDATE customers SET cust_city = 'Mumbai' WHERE cust_id = 4;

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
-- Here, the dollar symbol ($) is repeated 100 times.

-- SELECT REPEAT('$', 100);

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

-- =========================================
-- 13. DATE AND TIME FUNCTIONS
-- =========================================
-- Date and time functions are used to retrieve, extract, manipulate, format and calculate dates and time values.

-- 13.1. CURRENT DATE AND TIME FUNCTIONS

-- 1. CURDATE(): Returns the current date in YYYY-MM-DD format.
SELECT CURDATE();
-- 2. CURTIME(): Returns the current time in HH:MM:SS format.
SELECT CURTIME();
-- 3. NOW(): Returns the current date and time in YYYY-MM-DD HH:MM:SS format.
SELECT NOW();
-- 4. CURRENT_TIMESTAMP(): Returns the current date and time. It performs the same basic operation as NOW().
SELECT CURRENT_TIMESTAMP();

-- 13.2. DATE EXTRACTION FUNCTIONS

-- 1. DATE(): Extracts only the date portion from a date-time value. Removes the time portion.
SELECT DATE('2026-08-18 11:41:06');
-- 2. YEAR(): Extracts the year from a specified date or date-time value.
SELECT YEAR('2022-12-30 08:30:16');
-- 3. MONTH(): Extracts the month number (1 to 12) from a specified date.
SELECT MONTH('2022-12-30 08:30:16');
-- 4. DAY(): Extracts the day of the month (1 to 31) from a specified date.
SELECT DAY('2022-12-30 08:30:16');
-- 5. EXTRACT(): Extracts a specific part (year, month, day, etc.) from a date. Syntax: EXTRACT(unit FROM date),  Here, extracts the month number.
SELECT EXTRACT(MONTH FROM '2022-12-30 08:30:16');

-- 13.3. DATE_ADD() FUNCTION 

-- DATE_ADD(): Adds a specified time interval to a given date or date-time value. Syntax: DATE_ADD(date, INTERVAL value unit)

-- 1. Adding 25 minutes to the specified date-time.
SELECT DATE_ADD('2022-12-30 08:30:16', INTERVAL 25 MINUTE);
-- 2. Adding 25 years to the specified date-time.
SELECT DATE_ADD('2022-12-30 08:30:16', INTERVAL 25 YEAR);
-- 3. Adding 36 months (3 years) to the specified date. AS loan_end_date assigns a temporary name to the result column.
SELECT DATE_ADD('2026-01-15', INTERVAL 36 MONTH) AS loan_end_date;

-- 13.4. DATE_FORMAT() FUNCTION

-- DATE_FORMAT():  Converts a date or date-time value into a specified display format.  Syntax: DATE_FORMAT(date, format)
-- Common format specifiers:
-- %D = Day of the month with suffix (30th)
-- %M = Full month name (December)
-- %Y = Four-digit year (2022)
-- %h = Hour in 12-hour format (01 to 12)
-- %i = Minutes (00 to 59)
-- %p = AM or PM
-- Example: Displays the date and time in a customized format.
SELECT DATE_FORMAT('2022-12-30 08:30:16', '%D %M %Y %h:%i %p');

-- 13.5. DATEDIFF() FUNCTION

-- DATEDIFF(): Returns the number of days between two dates.
-- Syntax: DATEDIFF(date1, date2)
-- Important:
-- The function calculates date1 - date2.
-- If date1 is later than date2, the result is positive.
-- If date1 is earlier than date2, the result is negative.
-- Only the date portions are considered; time portions are ignored.

SELECT DATEDIFF('2022-12-29', '2022-11-30');

-- 13.6. HOUR, MINUTE AND SECOND FUNCTIONS

-- 1. HOUR():  Extracts the hour component from a time value.
SELECT HOUR('08:57:33');
-- 2. MINUTE(): Extracts the minute component from a time value.
SELECT MINUTE('08:57:33');
-- 3. SECOND(): Extracts the second component from a time value.
SELECT SECOND('08:57:33');

-- 13.7. DAYNAME() AND MONTHNAME() FUNCTIONS

-- 1. DAYNAME(): Returns the name of the weekday for a specified date. Example output: Sunday, Monday, Tuesday, etc.
SELECT DAYNAME('2040-12-30 09:02:11');
-- 2. MONTHNAME(): Returns the full name of the month for a specified date. Example output: January, February, December, etc.
SELECT MONTHNAME('2020-12-30 09:02:11');

-- 13.8. WEEKOFYEAR() FUNCTION

-- WEEKOFYEAR():  Returns the week number of the year for a specified date.
-- The result ranges from 1 to 53.
-- Uses Monday as the first day of the week.
SELECT WEEKOFYEAR('2021-12-30 09:02:11');

-- =========================================
-- 14. CONVERSION FUNCTIONS
-- =========================================
-- Conversion functions are used to convert a value from one data type into another data type.

-- 14.1. CAST() FUNCTION

-- CAST(): Converts a value from one data type into another. Syntax: CAST(value AS data_type)

-- 1. Converts a string into a DATE data type.
SELECT CAST('2026-12-09' AS DATE);

-- 2. Converts a decimal value into a SIGNED integer. SIGNED represents a signed integer (can be positive or negative).
-- In MySQL, converting 12.75 to SIGNED produces 13.
SELECT CAST(12.75 AS SIGNED);

-- 14.2. CONVERT() FUNCTION

-- CONVERT(): Converts a value into a specified data type. Syntax: CONVERT(value, data_type)

-- Converts the string '500000' into an UNSIGNED integer.
-- UNSIGNED represents a non-negative integer.
-- Then adds 1 to the converted value.
SELECT CONVERT('500000', UNSIGNED) + 1;

-- 14.3. IMPLICIT TYPE CONVERSION
-- Implicit conversion: MySQL automatically converts a value from one data type to another when required by an operation.
-- Here, the string '1' is automatically converted into a number.
-- Therefore, the result is 501.
SELECT 500 + '1';

-- =========================================
-- 15. CONDITIONAL AND NULL FUNCTIONS
-- =========================================
-- Conditional functions are used to perform logical checks and return results depending on specified conditions.
-- NULL functions are used to identify, replace or handle NULL values.
-- IMPORTANT: NULL represents a missing or unknown value.
-- NULL is different from 0, an empty string ('') or a regular value.

-- 15.1. COALESCE() FUNCTION

-- COALESCE():  Returns the first non-NULL value from a list of expressions.  If every expression is NULL, it returns NULL. Syntax: COALESCE(value1, value2, value3, ...)
-- Here, NULL is skipped and 'abc' is the first non-NULL value.
SELECT COALESCE(NULL, 'abc', 'ghi', NULL);

-- 15.2. IF() FUNCTION

-- IF(): Checks a condition and returns one value if TRUE and another value if FALSE.
-- Syntax: IF(condition, value_if_true, value_if_false)

-- Example 1:
-- 5 > 20 is FALSE. Therefore, returns 'LESSER'.
SELECT IF(5 > 20, 'GREATER', 'LESSER');

-- Example 2: Nested IF()
-- Nested IF means using one IF() function inside another IF().
-- First condition: 50 < 6 --> FALSE.
-- Second condition: 5 < 1 --> FALSE.
-- Since both conditions are FALSE, returns 'Both are false'.
-- AS conditional_match assigns an alias to the result column.

SELECT IF(50 < 6, '50 is less than 6', IF(5 < 1, '5 is less than 1', 'Both are false')) AS conditional_match;

-- 15.3. IFNULL() FUNCTION

-- IFNULL(): Checks whether a value is NULL. If the value is NULL, it returns the replacement value. Otherwise, it returns the original value.
-- Syntax: IFNULL(expression, replacement_value)

-- Example 1: The first argument is NULL. Therefore, returns 'HELLO'.
SELECT IFNULL(NULL, 'HELLO');

-- Example 2: The first argument is 'abc', which is not NULL. Therefore, returns the original value 'abc'.
SELECT IFNULL('abc', 'HELLO');

-- 15.4. ISNULL() FUNCTION
-- ISNULL(): Checks whether an expression contains a NULL value.
-- Returns 1 if the expression is NULL.
-- Returns 0 if the expression is NOT NULL.
-- Example 1: NULL value returns 1 (TRUE).
SELECT ISNULL(NULL);
-- Example 2: 'abc' is NOT NULL, so returns 0 (FALSE).
SELECT ISNULL('abc');

-- 15.5. NULLIF() FUNCTION
-- NULLIF(): Compares two expressions. If both expressions are equal, returns NULL. If they are different, returns the first expression.
-- Syntax: NULLIF(expression1, expression2)
-- Here, both values are 10.
-- Therefore, returns NULL.
SELECT NULLIF(10, 10);

-- 15.6. CASE STATEMENT (CONDITIONAL LOGIC)

-- CASE: Used to perform multiple conditional checks in a SELECT statement.
-- It works similarly to IF-ELSE IF-ELSE logic in programming.

-- Syntax:
-- CASE
--     WHEN condition1 THEN result1
--     WHEN condition2 THEN result2
--     ELSE default_result
-- END
-- CASE creates an additional calculated column.

SELECT *,
CASE
           WHEN cust_city = 'Bengaluru' THEN 'BLR'
           WHEN cust_city = 'Chennai' THEN 'CHN'
           WHEN cust_city = 'Mumbai' THEN 'MUM'
           ELSE 'NA'
       END AS city_info
FROM customers;

-- =========================================
-- SQL ASSIGNMENT 1
-- =========================================

-- ASSIGNMENT:
-- Use the CASE statement along with the UPDATE command
-- to update customer records based on their city.
-- Use ALTER TABLE to add a new column to the existing table.

ALTER TABLE customers ADD COLUMN city_info VARCHAR(3);

UPDATE customers
SET city_info =
    CASE
        WHEN cust_city = 'Bengaluru' THEN 'BLR'
        WHEN cust_city = 'Chennai' THEN 'CHN'
        WHEN cust_city = 'Mumbai' THEN 'MUM'
        ELSE 'NA'
    END;

SELECT *
FROM customers;


-- USE CASE 1: NULL HANDLING FUNCTIONS

-- IFNULL() replaces NULL values with a specified alternative.
-- Here, if cust_phone is NULL, 'not given' will be displayed.

SELECT cust_name, IFNULL(cust_phone, 'not given') AS phone FROM customers;

-- IFNULL() can also use another column as a fallback.

SELECT cust_name, IFNULL(cust_phone, cust_email) AS contact FROM customers;

-- USE CASE 2: STRING FUNCTIONS

SELECT
    CONCAT(
        cust_id,
        '_',
        UPPER(SUBSTR(cust_name, 1, 2))
    ) AS concatenated
FROM customers;

-- ============================================================
-- 16. AGGREGATE FUNCTIONS AND GROUP BY
-- ============================================================

-- COUNT(*) counts all rows in the customers table, ncluding rows containing NULL values in individual columns.

SELECT COUNT(*) FROM customers;


-- COUNT(column) counts only NON-NULL values in that column. NULL values are excluded from the count.

SELECT COUNT(cust_is_loan_eligible) FROM customers;


-- MAX()  : Returns the highest customer income.
-- MIN()  : Returns the lowest customer income.
-- SUM()  : Calculates the total customer income.
-- AVG()  : Calculates the average customer income.
--
-- Note: These aggregate functions ignore NULL income values.

SELECT
    MAX(cust_income) AS maximum_income,
    MIN(cust_income) AS minimum_income,
    SUM(cust_income) AS total_income,
    AVG(cust_income) AS average_income
FROM customers;


-- ============================================================
-- SECTION 16.1: GROUP BY CLAUSE
-- ============================================================

-- GROUP BY cust_city groups customers according to their city.
-- COUNT(*) calculates the number of customers in each city.

SELECT
    cust_city,
    COUNT(*) AS total_customers
FROM customers
GROUP BY cust_city;


-- Groups customers based on their loan eligibility status.
-- Counts how many customers belong to each eligibility group.
--
-- Example:
-- 1 = Loan eligible
-- 0 = Not loan eligible
-- NULL = Eligibility not specified

SELECT
    cust_is_loan_eligible,
    COUNT(*) AS total_customers
FROM customers
GROUP BY cust_is_loan_eligible;


-- ============================================================
-- SECTION 16.2: HAVING CLAUSE
-- ============================================================

-- HAVING filters grouped results after GROUP BY is performed.
-- Here, only cities having more than one customer are displayed.

SELECT
    cust_city,
    COUNT(*) AS total_customers
FROM customers
GROUP BY cust_city
HAVING COUNT(*) > 1;


-- ============================================================
-- SECTION 16.3: WHERE + GROUP BY + HAVING
-- ============================================================

-- WHERE filters individual rows BEFORE grouping.
-- Only loan-eligible customers (value = 1) are considered.
--
-- GROUP BY groups the filtered customers by city.
--
-- HAVING filters the grouped results.
-- Only cities with more than one eligible customer are displayed.
--
-- Execution order:
-- 1. FROM
-- 2. WHERE
-- 3. GROUP BY
-- 4. HAVING
-- 5. SELECT

SELECT
    cust_city,
    COUNT(*) AS total_customers
FROM customers
WHERE cust_is_loan_eligible = 1
GROUP BY cust_city
HAVING COUNT(*) > 1;