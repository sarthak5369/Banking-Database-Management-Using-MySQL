-- =====================================================================
-- 06_Advanced_Queries.sql
-- Purpose : Subqueries, correlated subqueries, CTEs and window functions.
-- Run     : After 03_Insert_Sample_Data.sql.
-- (Views and indexes are in 08_Views_Indexes.sql.)
-- =====================================================================

USE BankingAnalysis;

-- #####################################################################
-- D1. SUBQUERIES - a query inside another query
-- #####################################################################

-- ---------------------------------------------------------------------
-- Scalar subquery (returns ONE value) inside WHERE.
-- Step 1 (inner): average balance of all accounts.
-- Step 2 (outer): keep accounts whose balance is bigger than that number.
-- ---------------------------------------------------------------------
SELECT Account_ID, Account_Type, Account_Balance
FROM   Accounts
WHERE  Account_Balance > (SELECT AVG(Account_Balance) FROM Accounts)
ORDER  BY Account_Balance DESC
LIMIT  5;

-- ---------------------------------------------------------------------
-- Subquery with IN (returns a LIST of values).
-- Customers who own at least one Current account.
-- ---------------------------------------------------------------------
SELECT Customer_ID, First_Name, Last_Name
FROM   Customers
WHERE  Customer_ID IN (SELECT Customer_ID FROM Accounts WHERE Account_Type = 'Current')
ORDER  BY Customer_ID;

-- ---------------------------------------------------------------------
-- Subquery with NOT IN / NOT EXISTS: customers with no loan.
-- NOT EXISTS is safer than NOT IN because NOT IN returns nothing at all if
-- the inner list contains a NULL. (Loans.Customer_ID is NOT NULL here, but
-- NOT EXISTS is the habit to build.)
-- ---------------------------------------------------------------------
SELECT c.Customer_ID, c.First_Name, c.Last_Name
FROM   Customers c
WHERE  NOT EXISTS (SELECT 1 FROM Loans l WHERE l.Customer_ID = c.Customer_ID)
ORDER  BY c.Customer_ID
LIMIT  5;

-- ---------------------------------------------------------------------
-- Subquery in FROM (a "derived table"): it must have an alias.
-- First total the balance per customer, then average those totals.
-- ---------------------------------------------------------------------
SELECT ROUND(AVG(Customer_Total), 2) AS Avg_Total_Balance_Per_Customer
FROM  (SELECT Customer_ID, SUM(Account_Balance) AS Customer_Total
       FROM   Accounts
       GROUP  BY Customer_ID) AS per_customer;

-- #####################################################################
-- D2. CORRELATED SUBQUERIES
-- The inner query refers to the CURRENT row of the outer query, so it is
-- (conceptually) re-run for every outer row.
-- #####################################################################

-- Accounts richer than the average of THEIR OWN branch
SELECT a.Account_ID, a.Branch_ID, a.Account_Balance
FROM   Accounts a
WHERE  a.Account_Balance > (SELECT AVG(a2.Account_Balance)
                            FROM   Accounts a2
                            WHERE  a2.Branch_ID = a.Branch_ID)   -- <- links inner to outer row
ORDER  BY a.Branch_ID, a.Account_Balance DESC
LIMIT  10;

-- Transactions that are larger than the average for THEIR OWN account
SELECT t.Transaction_ID, t.Account_ID, t.Transaction_Amount
FROM   Transactions t
WHERE  t.Transaction_Status = 'Successful'
  AND  t.Transaction_Amount > (SELECT AVG(t2.Transaction_Amount)
                               FROM   Transactions t2
                               WHERE  t2.Account_ID = t.Account_ID
                                 AND  t2.Transaction_Status = 'Successful')
ORDER  BY t.Transaction_Amount DESC
LIMIT  5;

-- EXISTS is a correlated check that just asks "is there at least one row?"
-- Customers who have at least one Failed transaction on any of their accounts:
SELECT c.Customer_ID, c.First_Name, c.Last_Name
FROM   Customers c
WHERE  EXISTS (SELECT 1
               FROM   Accounts a
               JOIN   Transactions t ON t.Account_ID = a.Account_ID
               WHERE  a.Customer_ID = c.Customer_ID
                 AND  t.Transaction_Status = 'Failed')
ORDER  BY c.Customer_ID
LIMIT  5;

-- #####################################################################
-- D3. COMMON TABLE EXPRESSIONS (CTEs)  -  WITH name AS ( ... )
-- A CTE is a named, temporary result you can use like a table in the main
-- query. It makes long queries readable: build the answer in small steps.
-- #####################################################################

-- Simple CTE: total successful transaction amount per customer
WITH customer_spend AS (
    SELECT a.Customer_ID, SUM(t.Transaction_Amount) AS Total_Amount
    FROM   Accounts a
    JOIN   Transactions t ON t.Account_ID = a.Account_ID
    WHERE  t.Transaction_Status = 'Successful'
    GROUP  BY a.Customer_ID
)
SELECT c.Customer_ID, CONCAT(c.First_Name, ' ', c.Last_Name) AS Customer_Name, cs.Total_Amount
FROM   customer_spend cs
JOIN   Customers c ON c.Customer_ID = cs.Customer_ID
ORDER  BY cs.Total_Amount DESC
LIMIT  5;

-- Chained CTEs: the second CTE reads from the first.
-- Goal: branches whose total balance is above the average branch total.
WITH branch_balance AS (
    SELECT Branch_ID, SUM(Account_Balance) AS Total_Balance
    FROM   Accounts
    GROUP  BY Branch_ID
),
avg_branch AS (
    SELECT AVG(Total_Balance) AS Avg_Total FROM branch_balance
)
SELECT b.Branch_Name, bb.Total_Balance
FROM   branch_balance bb
JOIN   Branches b   ON b.Branch_ID = bb.Branch_ID
CROSS JOIN avg_branch ab
WHERE  bb.Total_Balance > ab.Avg_Total
ORDER  BY bb.Total_Balance DESC;

-- #####################################################################
-- D4. WINDOW FUNCTIONS
-- Unlike GROUP BY, a window function keeps every row and adds a calculated
-- column that "looks at" a window of related rows.
--   OVER (PARTITION BY x ORDER BY y)  -> restart the calculation for every x.
-- #####################################################################

-- ROW_NUMBER / RANK / DENSE_RANK side by side.
--   ROW_NUMBER : 1,2,3,4 ...   always unique; for tied rows the order is arbitrary
--                              unless you add extra ORDER BY columns (done below)
--   RANK       : 1,2,2,4 ...   ties share a rank, the next rank is SKIPPED
--   DENSE_RANK : 1,2,2,3 ...   ties share a rank, NO gap afterwards
-- Account_Type has many ties, so we rank the accounts' TYPES by balance here
-- using a derived value to make the difference visible:
WITH type_totals AS (
    SELECT Account_Type, Account_Status, COUNT(*) AS Accounts
    FROM   Accounts
    GROUP  BY Account_Type, Account_Status
)
SELECT Account_Type, Account_Status, Accounts,
       ROW_NUMBER() OVER (ORDER BY Accounts DESC, Account_Type, Account_Status) AS Row_Num,
       RANK()       OVER (ORDER BY Accounts DESC) AS Rnk,
       DENSE_RANK() OVER (ORDER BY Accounts DESC) AS Dense_Rnk
FROM   type_totals
ORDER  BY Row_Num;

-- Ranking WITHIN groups (PARTITION BY): top 2 accounts by balance in every branch
WITH ranked AS (
    SELECT Branch_ID, Account_ID, Account_Balance,
           ROW_NUMBER() OVER (PARTITION BY Branch_ID ORDER BY Account_Balance DESC) AS Rn
    FROM   Accounts
)
SELECT Branch_ID, Account_ID, Account_Balance, Rn
FROM   ranked
WHERE  Rn <= 2          -- window functions cannot go in WHERE directly, hence the CTE
ORDER  BY Branch_ID, Rn;

-- Running total with SUM() OVER: cumulative successful deposits by day in January
SELECT DATE(Transaction_Date) AS Tx_Day,
       SUM(Transaction_Amount) AS Day_Total,
       SUM(SUM(Transaction_Amount)) OVER (ORDER BY DATE(Transaction_Date)) AS Running_Total
FROM   Transactions
WHERE  Transaction_Type = 'Deposit'
  AND  Transaction_Status = 'Successful'
  AND  Transaction_Date >= '2025-01-01' AND Transaction_Date < '2025-02-01'
GROUP  BY DATE(Transaction_Date)
ORDER  BY Tx_Day;

-- LAG(): peek at the previous row. Each month's successful amount vs the month before.
WITH monthly AS (
    SELECT DATE_FORMAT(Transaction_Date, '%Y-%m') AS Tx_Month,
           SUM(Transaction_Amount)                AS Total_Amount
    FROM   Transactions
    WHERE  Transaction_Status = 'Successful'
    GROUP  BY DATE_FORMAT(Transaction_Date, '%Y-%m')
)
SELECT Tx_Month,
       Total_Amount,
       LAG(Total_Amount) OVER (ORDER BY Tx_Month) AS Previous_Month
FROM   monthly
ORDER  BY Tx_Month;

-- NTILE(4): split customers into 4 equal groups (quartiles) by number of accounts
WITH acct_counts AS (
    SELECT c.Customer_ID, COUNT(a.Account_ID) AS Accounts
    FROM   Customers c LEFT JOIN Accounts a ON a.Customer_ID = c.Customer_ID
    GROUP  BY c.Customer_ID
)
SELECT Customer_ID, Accounts, NTILE(4) OVER (ORDER BY Accounts DESC, Customer_ID) AS Quartile
FROM   acct_counts
ORDER  BY Quartile, Customer_ID
LIMIT  8;
