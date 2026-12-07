-- =====================================================================
-- 04_Basic_Queries.sql
-- Purpose : Core SQL: DDL (CREATE/ALTER), DML (INSERT/UPDATE/DELETE),
--           SELECT, filtering operators and aggregate functions.
-- Run     : After 03_Insert_Sample_Data.sql.
-- Safe    : UPDATE / DELETE / ALTER here only touch a temporary TEST row or
--           a temporary column, and everything is cleaned up at the end, so
--           the sample data is identical before and after this script.
-- =====================================================================

USE BankingAnalysis;

-- #####################################################################
-- A. BASIC SQL
-- #####################################################################

-- ---------------------------------------------------------------------
-- A1. CREATE DATABASE / CREATE TABLE
-- Already done in 01_Create_Database.sql and 02_Create_Tables.sql.
-- Interview tip: CREATE/ALTER/DROP are DDL (structure); INSERT/UPDATE/
-- DELETE are DML (data); SELECT is DQL (querying).
-- ---------------------------------------------------------------------
SHOW CREATE TABLE Accounts;

-- ---------------------------------------------------------------------
-- A2. INSERT INTO
-- Adds one new row. We use Customer_ID 9001 so it can never clash with the
-- real customers (1-60), and we delete it again in A7.
-- ---------------------------------------------------------------------
INSERT INTO Customers
    (Customer_ID, First_Name, Last_Name, Email, Phone, Age, Gender, City, Registration_Date)
VALUES
    (9001, 'Test', 'Customer', 'test.customer@example.com', '9000000001', 30, 'Other', 'Pune', '2025-06-01');

-- ---------------------------------------------------------------------
-- A3. SELECT (all columns vs chosen columns, with aliases)
-- SELECT * is fine for exploring; in real projects name the columns you need.
-- 'AS' gives a column a friendlier heading in the output.
-- ---------------------------------------------------------------------
SELECT * FROM Customers WHERE Customer_ID = 9001;

SELECT Customer_ID,
       CONCAT(First_Name, ' ', Last_Name) AS Customer_Name,
       City
FROM   Customers
LIMIT  5;

-- ---------------------------------------------------------------------
-- A4. UPDATE (always use WHERE, otherwise EVERY row changes!)
-- ---------------------------------------------------------------------
UPDATE Customers
SET    City = 'Mumbai', Age = 31
WHERE  Customer_ID = 9001;

SELECT Customer_ID, City, Age FROM Customers WHERE Customer_ID = 9001;

-- ---------------------------------------------------------------------
-- A5. WHERE - keep only the rows that match a condition
-- ---------------------------------------------------------------------
SELECT Account_ID, Customer_ID, Account_Type, Account_Balance
FROM   Accounts
WHERE  Account_Status = 'Active' AND Account_Type = 'Savings';

-- ---------------------------------------------------------------------
-- A6. DISTINCT - removes duplicate values in the output
-- ---------------------------------------------------------------------
SELECT DISTINCT City FROM Customers ORDER BY City;

-- ---------------------------------------------------------------------
-- A7. ORDER BY and LIMIT
-- ORDER BY sorts (ASC is default, DESC = high to low); LIMIT keeps only the
-- first N rows, so ORDER BY ... DESC LIMIT 5 = "top 5".
-- ---------------------------------------------------------------------
SELECT Account_ID, Account_Type, Account_Balance
FROM   Accounts
ORDER  BY Account_Balance DESC
LIMIT  5;

-- ---------------------------------------------------------------------
-- A8. DELETE (again, ALWAYS with WHERE)
-- Removes the temporary test customer. Confirm with a SELECT afterwards.
-- ---------------------------------------------------------------------
DELETE FROM Customers WHERE Customer_ID = 9001;

SELECT COUNT(*) AS Test_Rows_Left FROM Customers WHERE Customer_ID = 9001;   -- expect 0
SELECT COUNT(*) AS Total_Customers FROM Customers;                           -- back to 60

-- ---------------------------------------------------------------------
-- A9. ALTER TABLE - change the structure of an existing table
-- Add a column, widen it, rename it, then drop it (clean-up).
-- ---------------------------------------------------------------------
ALTER TABLE Accounts ADD COLUMN Nominee_Name VARCHAR(50) NULL;
ALTER TABLE Accounts MODIFY COLUMN Nominee_Name VARCHAR(100) NULL;
ALTER TABLE Accounts RENAME COLUMN Nominee_Name TO Nominee_Full_Name;
DESCRIBE Accounts;
ALTER TABLE Accounts DROP COLUMN Nominee_Full_Name;
DESCRIBE Accounts;

-- #####################################################################
-- B. FILTERING AND AGGREGATE FUNCTIONS
-- #####################################################################

-- ---------------------------------------------------------------------
-- B1. AND / OR / NOT
-- AND = both conditions true. OR = at least one true. NOT = reverses.
-- Use brackets when mixing AND with OR (AND is evaluated first).
-- ---------------------------------------------------------------------
-- Customers from Mumbai OR Delhi who are also over 40
SELECT Customer_ID, First_Name, City, Age
FROM   Customers
WHERE  (City = 'Mumbai' OR City = 'Delhi') AND Age > 40;

-- Accounts that are NOT active
SELECT Account_ID, Account_Status, Account_Balance
FROM   Accounts
WHERE  NOT Account_Status = 'Active';

-- ---------------------------------------------------------------------
-- B2. BETWEEN (inclusive of both ends)
-- ---------------------------------------------------------------------
SELECT Customer_ID, First_Name, Age FROM Customers WHERE Age BETWEEN 25 AND 30;

-- Interview tip: with DATETIME columns, BETWEEN '2025-03-01' AND '2025-03-31'
-- reads '2025-03-31' as midnight and MISSES most of March 31st. Safer:
SELECT COUNT(*) AS March_Transactions
FROM   Transactions
WHERE  Transaction_Date >= '2025-03-01' AND Transaction_Date < '2025-04-01';

-- ---------------------------------------------------------------------
-- B3. IN - shorthand for several ORs
-- ---------------------------------------------------------------------
SELECT Customer_ID, First_Name, City
FROM   Customers
WHERE  City IN ('Pune', 'Chennai', 'Kochi');

-- ---------------------------------------------------------------------
-- B4. LIKE - pattern matching.  % = any number of characters, _ = one character
-- ---------------------------------------------------------------------
SELECT Customer_ID, First_Name, Last_Name FROM Customers WHERE Last_Name LIKE 'S%';       -- starts with S
SELECT Transaction_ID, Description        FROM Transactions WHERE Description LIKE '%bill%' LIMIT 5; -- contains 'bill'

-- ---------------------------------------------------------------------
-- B5. Aggregate functions: COUNT, SUM, AVG, MIN, MAX
-- They squash many rows into one value. Note: COUNT(*) counts rows, while
-- COUNT(column) ignores NULLs. AVG/SUM/MIN/MAX also ignore NULLs.
-- ---------------------------------------------------------------------
SELECT COUNT(*)                       AS Total_Accounts,
       SUM(Account_Balance)           AS Total_Balance,
       ROUND(AVG(Account_Balance), 2) AS Average_Balance,
       MIN(Account_Balance)           AS Smallest_Balance,
       MAX(Account_Balance)           AS Largest_Balance
FROM   Accounts;
