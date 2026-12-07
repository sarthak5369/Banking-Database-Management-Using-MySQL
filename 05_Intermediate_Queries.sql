-- =====================================================================
-- 05_Intermediate_Queries.sql
-- Purpose : JOINs, GROUP BY / HAVING, CASE WHEN, date and string functions.
-- Run     : After 03_Insert_Sample_Data.sql.
-- =====================================================================

USE BankingAnalysis;

-- #####################################################################
-- C1. JOINS - combine rows from two or more tables using a matching column
-- #####################################################################

-- ---------------------------------------------------------------------
-- INNER JOIN: only rows that have a match in BOTH tables.
-- Here: every account together with its owner's name. A customer with no
-- account does not appear (nothing to match).
-- ---------------------------------------------------------------------
SELECT a.Account_ID,
       CONCAT(c.First_Name, ' ', c.Last_Name) AS Customer_Name,
       a.Account_Type,
       a.Account_Balance
FROM   Accounts  AS a
INNER JOIN Customers AS c ON c.Customer_ID = a.Customer_ID
ORDER  BY a.Account_ID
LIMIT  10;

-- Joining three tables: account + owner + branch
SELECT a.Account_ID,
       CONCAT(c.First_Name, ' ', c.Last_Name) AS Customer_Name,
       b.Branch_Name,
       a.Account_Balance
FROM   Accounts  a
JOIN   Customers c ON c.Customer_ID = a.Customer_ID
JOIN   Branches  b ON b.Branch_ID   = a.Branch_ID
ORDER  BY a.Account_Balance DESC
LIMIT  10;

-- ---------------------------------------------------------------------
-- LEFT JOIN: ALL rows from the left table, plus matches from the right.
-- Where there is no match, right-side columns are NULL.
-- Here: customers with how many accounts they hold (0 for no account).
-- ---------------------------------------------------------------------
SELECT c.Customer_ID,
       CONCAT(c.First_Name, ' ', c.Last_Name) AS Customer_Name,
       COUNT(a.Account_ID) AS Number_Of_Accounts   -- COUNT(column) ignores NULLs, so unmatched customers show 0
FROM   Customers c
LEFT JOIN Accounts a ON a.Customer_ID = c.Customer_ID
GROUP  BY c.Customer_ID, c.First_Name, c.Last_Name
ORDER  BY Number_Of_Accounts, c.Customer_ID
LIMIT  10;

-- ---------------------------------------------------------------------
-- RIGHT JOIN: the mirror image - ALL rows from the RIGHT table.
-- Here: every branch with its account count; a brand-new branch with no
-- accounts still appears (with 0). Most people write LEFT JOINs and swap the
-- table order instead, but RIGHT JOIN is a common interview question.
-- ---------------------------------------------------------------------
SELECT b.Branch_ID,
       b.Branch_Name,
       COUNT(a.Account_ID) AS Number_Of_Accounts
FROM   Accounts a
RIGHT JOIN Branches b ON b.Branch_ID = a.Branch_ID
GROUP  BY b.Branch_ID, b.Branch_Name
ORDER  BY Number_Of_Accounts;

-- #####################################################################
-- C2. GROUP BY and HAVING
-- #####################################################################

-- ---------------------------------------------------------------------
-- GROUP BY: one output row per group, aggregates computed per group.
-- ---------------------------------------------------------------------
SELECT Account_Type,
       COUNT(*)                       AS Accounts,
       ROUND(AVG(Account_Balance), 2) AS Avg_Balance
FROM   Accounts
GROUP  BY Account_Type;

-- ---------------------------------------------------------------------
-- HAVING: filters GROUPS (after aggregation). WHERE filters ROWS (before).
-- Cities that have 5 or more customers:
-- ---------------------------------------------------------------------
SELECT City, COUNT(*) AS Customers
FROM   Customers
GROUP  BY City
HAVING COUNT(*) >= 5
ORDER  BY Customers DESC;

-- WHERE and HAVING together: only count Successful transactions (row filter),
-- then keep accounts with more than 10 of them (group filter).
SELECT Account_ID, COUNT(*) AS Successful_Transactions
FROM   Transactions
WHERE  Transaction_Status = 'Successful'
GROUP  BY Account_ID
HAVING COUNT(*) > 10
ORDER  BY Successful_Transactions DESC;

-- #####################################################################
-- C3. CASE WHEN - IF / ELSE logic inside a query
-- #####################################################################

-- Label every account by balance size
SELECT Account_ID,
       Account_Balance,
       CASE
           WHEN Account_Balance <   5000 THEN 'Low'
           WHEN Account_Balance < 100000 THEN 'Medium'
           ELSE 'High'
       END AS Balance_Category
FROM   Accounts
ORDER  BY Account_Balance DESC
LIMIT  10;

-- CASE inside an aggregate ("conditional counting") = pivot-style summary
SELECT COUNT(*)                                                    AS Total_Customers,
       SUM(CASE WHEN Age < 30             THEN 1 ELSE 0 END)       AS Under_30,
       SUM(CASE WHEN Age BETWEEN 30 AND 49 THEN 1 ELSE 0 END)      AS Age_30_to_49,
       SUM(CASE WHEN Age >= 50            THEN 1 ELSE 0 END)       AS Age_50_Plus
FROM   Customers;

-- #####################################################################
-- C4. DATE AND TIME FUNCTIONS
-- (Fixed dates are used instead of CURDATE() so results never change over time.)
-- #####################################################################
SELECT Transaction_ID,
       Transaction_Date,
       DATE(Transaction_Date)                     AS Just_Date,
       YEAR(Transaction_Date)                     AS Yr,
       MONTH(Transaction_Date)                    AS Mth,
       MONTHNAME(Transaction_Date)                AS Month_Name,
       DAYNAME(Transaction_Date)                  AS Weekday,
       HOUR(Transaction_Date)                     AS Hr,
       DATE_FORMAT(Transaction_Date, '%d-%b-%Y')  AS Formatted
FROM   Transactions
ORDER  BY Transaction_ID
LIMIT  5;

-- DATEDIFF = days between two dates; TIMESTAMPDIFF = difference in any unit
-- (YEAR, MONTH, DAY...). Account age on 31-Dec-2025:
SELECT Account_ID,
       Account_Open_Date,
       DATEDIFF('2025-12-31', Account_Open_Date)              AS Days_Open,
       TIMESTAMPDIFF(YEAR, Account_Open_Date, '2025-12-31')   AS Years_Open
FROM   Accounts
ORDER  BY Account_Open_Date
LIMIT  5;

-- DATE_ADD: a date shifted forward. First loan EMI is due one month after start.
SELECT Loan_ID, Loan_Start_Date, DATE_ADD(Loan_Start_Date, INTERVAL 1 MONTH) AS First_EMI_Due
FROM   Loans
LIMIT  5;

-- #####################################################################
-- C5. STRING FUNCTIONS
-- #####################################################################
SELECT Customer_ID,
       CONCAT(First_Name, ' ', Last_Name)           AS Full_Name,
       UPPER(Last_Name)                             AS Last_Name_Upper,
       LOWER(Email)                                 AS Email_Lower,
       LENGTH(Email)                                AS Email_Length,
       SUBSTRING_INDEX(Email, '@', -1)              AS Email_Domain,
       LEFT(First_Name, 1)                          AS Initial,
       CONCAT(LEFT(Phone, 2), 'XXXXXX', RIGHT(Phone, 2)) AS Masked_Phone,
       REPLACE(Phone, '9', '*')                     AS Replace_Demo,
       TRIM('   padded text   ')                    AS Trim_Demo
FROM   Customers
ORDER  BY Customer_ID
LIMIT  5;

-- Searching inside text: how many transaction descriptions mention 'transfer'?
SELECT COUNT(*) AS Transfer_Descriptions
FROM   Transactions
WHERE  LOWER(Description) LIKE '%transfer%';
