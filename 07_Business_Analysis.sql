-- =====================================================================
-- 07_Business_Analysis.sql
-- Purpose : SQL answers to the 35 banking business questions.
-- Run     : After 03_Insert_Sample_Data.sql. Run the WHOLE file in one go
--           (the SET lines below create variables that later queries use).
--
-- ASSUMPTIONS (state these clearly in an interview)
--   1. Money totals (deposits, withdrawals, "transaction amount") count only
--      Transaction_Status = 'Successful'. Failed and Pending transactions did
--      not move money, so including them would overstate activity.
--      Counts of transactions (volume) say so explicitly when they include all.
--   2. Account_Balance is a stored snapshot. It is NOT recalculated from the
--      Transactions table (the sample data does not try to reconcile them).
--   3. Loan due dates: a loan has Loan_Term_Months monthly instalments. The
--      n-th instalment is due n months after Loan_Start_Date, on the same day
--      of the month. 'As-of' date for overdue analysis = 31-Dec-2025
--      (fixed so results never change when you run it later).
--   4. Loan_Payments: 'Paid' and 'Late' mean money was RECEIVED; 'Missed'
--      means the instalment was due but not received.
--   5. Customers are linked to transactions through their accounts
--      (Customers -> Accounts -> Transactions).
-- =====================================================================

USE BankingAnalysis;

SET @as_of_date = '2025-12-31';   -- reporting date for loan analysis

-- #####################################################################
-- CUSTOMER ANALYSIS
-- #####################################################################

-- ---------------------------------------------------------------------
-- Q1. Total number of registered customers
-- COUNT(*) counts the rows in Customers (one row = one customer).
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS Total_Customers
FROM   Customers;

-- ---------------------------------------------------------------------
-- Q2. Customers from each city
-- GROUP BY City makes one group per city; COUNT(*) counts rows in each group.
-- ---------------------------------------------------------------------
SELECT City, COUNT(*) AS Customers
FROM   Customers
GROUP  BY City
ORDER  BY Customers DESC, City;

-- ---------------------------------------------------------------------
-- Q3. Oldest and youngest customers
-- The subqueries find the maximum and minimum age; the outer query returns the
-- customers having that age (so ties would all be shown). UNION ALL stacks the two results.
-- ---------------------------------------------------------------------
SELECT 'Oldest' AS Category, Customer_ID, CONCAT(First_Name, ' ', Last_Name) AS Customer_Name, Age, City
FROM   Customers
WHERE  Age = (SELECT MAX(Age) FROM Customers)
UNION ALL
SELECT 'Youngest', Customer_ID, CONCAT(First_Name, ' ', Last_Name), Age, City
FROM   Customers
WHERE  Age = (SELECT MIN(Age) FROM Customers);

-- ---------------------------------------------------------------------
-- Q4. Customers who registered during a specific period
-- Change the two variables to test any period. Here: calendar year 2023.
-- Registration_Date is a DATE (no time part), so BETWEEN is safe.
-- ---------------------------------------------------------------------
SET @period_start = '2023-01-01';
SET @period_end   = '2023-12-31';

SELECT Customer_ID, CONCAT(First_Name, ' ', Last_Name) AS Customer_Name, City, Registration_Date
FROM   Customers
WHERE  Registration_Date BETWEEN @period_start AND @period_end
ORDER  BY Registration_Date;

-- ---------------------------------------------------------------------
-- Q5. Customers who own multiple bank accounts
-- Group accounts by customer and keep groups with more than one row (HAVING).
-- GROUP_CONCAT joins the account types into one readable text.
-- ---------------------------------------------------------------------
SELECT c.Customer_ID,
       CONCAT(c.First_Name, ' ', c.Last_Name)           AS Customer_Name,
       COUNT(a.Account_ID)                              AS Number_Of_Accounts,
       GROUP_CONCAT(a.Account_Type ORDER BY a.Account_ID) AS Account_Types
FROM   Customers c
JOIN   Accounts  a ON a.Customer_ID = c.Customer_ID
GROUP  BY c.Customer_ID, c.First_Name, c.Last_Name
HAVING COUNT(a.Account_ID) > 1
ORDER  BY Number_Of_Accounts DESC, c.Customer_ID;

-- ---------------------------------------------------------------------
-- Q6. Customers who do not have any bank accounts
-- LEFT JOIN keeps every customer; if there is no matching account the
-- account columns are NULL, and "WHERE a.Account_ID IS NULL" keeps only those.
-- ---------------------------------------------------------------------
SELECT c.Customer_ID, CONCAT(c.First_Name, ' ', c.Last_Name) AS Customer_Name, c.City, c.Registration_Date
FROM   Customers c
LEFT JOIN Accounts a ON a.Customer_ID = c.Customer_ID
WHERE  a.Account_ID IS NULL
ORDER  BY c.Customer_ID;

-- #####################################################################
-- ACCOUNT ANALYSIS
-- #####################################################################

-- ---------------------------------------------------------------------
-- Q7. Total number of active and inactive accounts
-- Counting every status (including Closed) gives the full picture; the
-- Active and Inactive rows answer the question.
-- ---------------------------------------------------------------------
SELECT Account_Status, COUNT(*) AS Accounts
FROM   Accounts
GROUP  BY Account_Status
ORDER  BY Accounts DESC;

-- ---------------------------------------------------------------------
-- Q8. Top 10 customers with the highest account balances
-- A customer can own several accounts, so we SUM balances per customer first.
-- ---------------------------------------------------------------------
SELECT c.Customer_ID,
       CONCAT(c.First_Name, ' ', c.Last_Name) AS Customer_Name,
       COUNT(a.Account_ID)                    AS Accounts,
       SUM(a.Account_Balance)                 AS Total_Balance
FROM   Customers c
JOIN   Accounts  a ON a.Customer_ID = c.Customer_ID
GROUP  BY c.Customer_ID, c.First_Name, c.Last_Name
ORDER  BY Total_Balance DESC
LIMIT  10;

-- ---------------------------------------------------------------------
-- Q9. Average account balance
-- Shown for all accounts and for Active accounts only (closed accounts hold 0
-- and pull the overall average down).
-- ---------------------------------------------------------------------
SELECT ROUND(AVG(Account_Balance), 2) AS Avg_Balance_All_Accounts,
       ROUND(AVG(CASE WHEN Account_Status = 'Active' THEN Account_Balance END), 2) AS Avg_Balance_Active_Only
FROM   Accounts;

-- ---------------------------------------------------------------------
-- Q10. Accounts with balance below 5,000 (Rs.)
-- Status is displayed because closed accounts naturally have a 0 balance.
-- ---------------------------------------------------------------------
SELECT Account_ID, Customer_ID, Account_Type, Account_Status, Account_Balance
FROM   Accounts
WHERE  Account_Balance < 5000
ORDER  BY Account_Balance;

-- ---------------------------------------------------------------------
-- Q11. Most popular account type
-- Count accounts per type and sort from high to low; the first row wins.
-- ---------------------------------------------------------------------
SELECT Account_Type,
       COUNT(*) AS Accounts,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Accounts), 1) AS Percent_Of_All_Accounts
FROM   Accounts
GROUP  BY Account_Type
ORDER  BY Accounts DESC;

-- ---------------------------------------------------------------------
-- Q12. Total balance held by each branch
-- LEFT JOIN from Branches so branches without any account appear with 0
-- (COALESCE replaces NULL by 0).
-- ---------------------------------------------------------------------
SELECT b.Branch_ID,
       b.Branch_Name,
       COUNT(a.Account_ID)                      AS Accounts,
       COALESCE(SUM(a.Account_Balance), 0)      AS Total_Balance
FROM   Branches b
LEFT JOIN Accounts a ON a.Branch_ID = b.Branch_ID
GROUP  BY b.Branch_ID, b.Branch_Name
ORDER  BY Total_Balance DESC;

-- #####################################################################
-- TRANSACTION ANALYSIS
-- #####################################################################

-- ---------------------------------------------------------------------
-- Q13. Total deposits and withdrawals (Successful only - see Assumption 1)
-- SUM(CASE WHEN ...) adds an amount only when the condition is true.
-- ---------------------------------------------------------------------
SELECT SUM(CASE WHEN Transaction_Type = 'Deposit'    THEN Transaction_Amount ELSE 0 END) AS Total_Deposits,
       SUM(CASE WHEN Transaction_Type = 'Withdrawal' THEN Transaction_Amount ELSE 0 END) AS Total_Withdrawals,
       SUM(CASE WHEN Transaction_Type = 'Deposit'    THEN Transaction_Amount ELSE 0 END)
     - SUM(CASE WHEN Transaction_Type = 'Withdrawal' THEN Transaction_Amount ELSE 0 END) AS Net_Deposits_Minus_Withdrawals
FROM   Transactions
WHERE  Transaction_Status = 'Successful';

-- ---------------------------------------------------------------------
-- Q14. Top 10 customers by total transaction amount (Successful only)
-- Path: Customers -> Accounts -> Transactions, then SUM per customer.
-- ---------------------------------------------------------------------
SELECT c.Customer_ID,
       CONCAT(c.First_Name, ' ', c.Last_Name) AS Customer_Name,
       COUNT(t.Transaction_ID)                AS Transactions,
       SUM(t.Transaction_Amount)              AS Total_Transaction_Amount
FROM   Customers c
JOIN   Accounts a     ON a.Customer_ID = c.Customer_ID
JOIN   Transactions t ON t.Account_ID  = a.Account_ID
WHERE  t.Transaction_Status = 'Successful'
GROUP  BY c.Customer_ID, c.First_Name, c.Last_Name
ORDER  BY Total_Transaction_Amount DESC
LIMIT  10;

-- ---------------------------------------------------------------------
-- Q15. Customers who have never made a transaction (of any status)
-- NOT EXISTS = "there is no transaction row for any of this customer's accounts".
-- This includes customers who have no account at all; the Accounts column
-- tells the two cases apart.
-- ---------------------------------------------------------------------
SELECT c.Customer_ID,
       CONCAT(c.First_Name, ' ', c.Last_Name) AS Customer_Name,
       (SELECT COUNT(*) FROM Accounts a WHERE a.Customer_ID = c.Customer_ID) AS Accounts
FROM   Customers c
WHERE  NOT EXISTS (SELECT 1
                   FROM   Accounts a
                   JOIN   Transactions t ON t.Account_ID = a.Account_ID
                   WHERE  a.Customer_ID = c.Customer_ID)
ORDER  BY c.Customer_ID;

-- ---------------------------------------------------------------------
-- Q16. Highest and lowest transaction amounts (Successful only)
-- Subqueries find MAX / MIN; the outer query shows the matching transactions.
-- ---------------------------------------------------------------------
SELECT 'Highest' AS Category, Transaction_ID, Account_ID, Transaction_Type, Transaction_Amount, Transaction_Date
FROM   Transactions
WHERE  Transaction_Status = 'Successful'
  AND  Transaction_Amount = (SELECT MAX(Transaction_Amount) FROM Transactions WHERE Transaction_Status = 'Successful')
UNION ALL
SELECT 'Lowest', Transaction_ID, Account_ID, Transaction_Type, Transaction_Amount, Transaction_Date
FROM   Transactions
WHERE  Transaction_Status = 'Successful'
  AND  Transaction_Amount = (SELECT MIN(Transaction_Amount) FROM Transactions WHERE Transaction_Status = 'Successful');

-- ---------------------------------------------------------------------
-- Q17. Monthly transaction volumes
-- 'Volume' is shown two ways: number of transactions (all statuses) and
-- the money moved by Successful ones. DATE_FORMAT builds a 'YYYY-MM' label
-- that also sorts correctly.
-- ---------------------------------------------------------------------
SELECT DATE_FORMAT(Transaction_Date, '%Y-%m')                                              AS Tx_Month,
       COUNT(*)                                                                            AS Total_Transactions,
       SUM(Transaction_Status = 'Successful')                                              AS Successful_Transactions,
       SUM(CASE WHEN Transaction_Status = 'Successful' THEN Transaction_Amount ELSE 0 END) AS Successful_Amount
FROM   Transactions
GROUP  BY DATE_FORMAT(Transaction_Date, '%Y-%m')
ORDER  BY Tx_Month;

-- ---------------------------------------------------------------------
-- Q18. Most frequently used transaction type
-- ---------------------------------------------------------------------
SELECT Transaction_Type,
       COUNT(*) AS Transactions,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Transactions), 1) AS Percent_Of_All
FROM   Transactions
GROUP  BY Transaction_Type
ORDER  BY Transactions DESC;

-- ---------------------------------------------------------------------
-- Q19. Failed and pending transactions
-- Part A = summary by status and type. Part B = the actual rows to follow up.
-- ---------------------------------------------------------------------
-- Part A
SELECT Transaction_Status, Transaction_Type, COUNT(*) AS Transactions, SUM(Transaction_Amount) AS Amount_Involved
FROM   Transactions
WHERE  Transaction_Status IN ('Failed', 'Pending')
GROUP  BY Transaction_Status, Transaction_Type
ORDER  BY Transaction_Status, Transaction_Type;

-- Part B
SELECT Transaction_ID, Account_ID, Transaction_Type, Transaction_Amount, Transaction_Date, Transaction_Status, Description
FROM   Transactions
WHERE  Transaction_Status IN ('Failed', 'Pending')
ORDER  BY Transaction_Status, Transaction_Date;

-- ---------------------------------------------------------------------
-- Q20. Accounts with unusually frequent transactions
-- Definition used: an account is "unusually frequent" if it has MORE THAN
-- TWICE the average number of transactions per account (average taken
-- over accounts that have at least one transaction).
-- ---------------------------------------------------------------------
WITH tx_per_account AS (
    SELECT Account_ID, COUNT(*) AS Tx_Count
    FROM   Transactions
    GROUP  BY Account_ID
)
SELECT t.Account_ID, a.Customer_ID, t.Tx_Count,
       ROUND((SELECT AVG(Tx_Count) FROM tx_per_account), 2) AS Avg_Tx_Per_Account
FROM   tx_per_account t
JOIN   Accounts a ON a.Account_ID = t.Account_ID
WHERE  t.Tx_Count > 2 * (SELECT AVG(Tx_Count) FROM tx_per_account)
ORDER  BY t.Tx_Count DESC;

-- ---------------------------------------------------------------------
-- Q21. Total transaction amount for each branch (Successful only)
-- Path: Branches -> Accounts -> Transactions. LEFT JOINs keep branches with no activity.
-- The status test sits in the JOIN condition (not in WHERE) so those branches are not lost.
-- ---------------------------------------------------------------------
SELECT b.Branch_ID,
       b.Branch_Name,
       COUNT(t.Transaction_ID)               AS Successful_Transactions,
       COALESCE(SUM(t.Transaction_Amount), 0) AS Total_Transaction_Amount
FROM   Branches b
LEFT JOIN Accounts a     ON a.Branch_ID  = b.Branch_ID
LEFT JOIN Transactions t ON t.Account_ID = a.Account_ID AND t.Transaction_Status = 'Successful'
GROUP  BY b.Branch_ID, b.Branch_Name
ORDER  BY Total_Transaction_Amount DESC;

-- #####################################################################
-- LOAN ANALYSIS
-- #####################################################################

-- ---------------------------------------------------------------------
-- Q22. Total loan amount issued by the bank
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS Loans_Issued, SUM(Loan_Amount) AS Total_Loan_Amount
FROM   Loans;

-- ---------------------------------------------------------------------
-- Q23. Customers with the highest loan amounts
-- SUM per customer (some customers hold two loans), top 5.
-- ---------------------------------------------------------------------
SELECT c.Customer_ID,
       CONCAT(c.First_Name, ' ', c.Last_Name) AS Customer_Name,
       COUNT(l.Loan_ID)                       AS Loans,
       SUM(l.Loan_Amount)                     AS Total_Loan_Amount
FROM   Customers c
JOIN   Loans l ON l.Customer_ID = c.Customer_ID
GROUP  BY c.Customer_ID, c.First_Name, c.Last_Name
ORDER  BY Total_Loan_Amount DESC
LIMIT  5;

-- ---------------------------------------------------------------------
-- Q24. Customers who have multiple loans
-- ---------------------------------------------------------------------
SELECT c.Customer_ID,
       CONCAT(c.First_Name, ' ', c.Last_Name)        AS Customer_Name,
       COUNT(l.Loan_ID)                              AS Loans,
       GROUP_CONCAT(l.Loan_Type ORDER BY l.Loan_ID)  AS Loan_Types,
       SUM(l.Loan_Amount)                            AS Total_Loan_Amount
FROM   Customers c
JOIN   Loans l ON l.Customer_ID = c.Customer_ID
GROUP  BY c.Customer_ID, c.First_Name, c.Last_Name
HAVING COUNT(l.Loan_ID) > 1
ORDER  BY Total_Loan_Amount DESC;

-- ---------------------------------------------------------------------
-- Q25. Average interest rate by loan type
-- ---------------------------------------------------------------------
SELECT Loan_Type,
       COUNT(*)                     AS Loans,
       ROUND(AVG(Interest_Rate), 2) AS Avg_Interest_Rate_Percent,
       MIN(Interest_Rate)           AS Min_Rate,
       MAX(Interest_Rate)           AS Max_Rate
FROM   Loans
GROUP  BY Loan_Type
ORDER  BY Avg_Interest_Rate_Percent DESC;

-- ---------------------------------------------------------------------
-- Q26. Loans that are fully repaid or still active
-- Loan_Status gives the label; the extra columns prove it by comparing
-- instalments received with the instalments required (the loan term).
-- ---------------------------------------------------------------------
SELECT l.Loan_ID,
       l.Customer_ID,
       l.Loan_Type,
       l.Loan_Status,
       l.Loan_Term_Months                                       AS Instalments_Required,
       COALESCE(SUM(p.Payment_Status IN ('Paid', 'Late')), 0)   AS Instalments_Received
FROM   Loans l
LEFT JOIN Loan_Payments p ON p.Loan_ID = l.Loan_ID
WHERE  l.Loan_Status IN ('Closed', 'Active')
GROUP  BY l.Loan_ID, l.Customer_ID, l.Loan_Type, l.Loan_Status, l.Loan_Term_Months
ORDER  BY l.Loan_Status, l.Loan_ID;

-- Summary count by status
SELECT Loan_Status, COUNT(*) AS Loans, SUM(Loan_Amount) AS Total_Loan_Amount
FROM   Loans
GROUP  BY Loan_Status;

-- ---------------------------------------------------------------------
-- Q27. Overdue or unpaid loan payments (uses Assumption 3)
-- Instalments_Due   = months elapsed since the start date (capped at the loan term).
-- Instalments_Received = Paid + Late rows.
-- Overdue = Due - Received; loans with Overdue > 0 are behind schedule.
-- Estimated overdue money = overdue instalments x the loan's EMI (monthly amount).
-- ---------------------------------------------------------------------
-- Part A: loans that are behind schedule as of @as_of_date
WITH due AS (
    SELECT Loan_ID, Customer_ID, Loan_Type, Loan_Status, Loan_Start_Date,
           LEAST(Loan_Term_Months, TIMESTAMPDIFF(MONTH, Loan_Start_Date, @as_of_date)) AS Instalments_Due
    FROM   Loans
),
received AS (
    SELECT Loan_ID,
           SUM(Payment_Status IN ('Paid', 'Late')) AS Instalments_Received,
           MAX(Payment_Amount)                     AS Monthly_EMI
    FROM   Loan_Payments
    GROUP  BY Loan_ID
)
SELECT d.Loan_ID, d.Customer_ID, d.Loan_Type, d.Loan_Status,
       d.Instalments_Due,
       COALESCE(r.Instalments_Received, 0)                               AS Instalments_Received,
       d.Instalments_Due - COALESCE(r.Instalments_Received, 0)           AS Instalments_Overdue,
       (d.Instalments_Due - COALESCE(r.Instalments_Received, 0)) * r.Monthly_EMI AS Est_Overdue_Amount
FROM   due d
LEFT JOIN received r ON r.Loan_ID = d.Loan_ID
WHERE  d.Instalments_Due > COALESCE(r.Instalments_Received, 0)
ORDER  BY Instalments_Overdue DESC, d.Loan_ID;

-- Part B: instalments that were recorded as Late or Missed, per loan
SELECT Loan_ID,
       SUM(Payment_Status = 'Late')   AS Late_Payments,
       SUM(Payment_Status = 'Missed') AS Missed_Payments,
       SUM(CASE WHEN Payment_Status = 'Missed' THEN Payment_Amount ELSE 0 END) AS Missed_Amount
FROM   Loan_Payments
WHERE  Payment_Status IN ('Late', 'Missed')
GROUP  BY Loan_ID
ORDER  BY Missed_Payments DESC, Late_Payments DESC, Loan_ID;

-- ---------------------------------------------------------------------
-- Q28. Total loan repayments received by the bank
-- Only Paid and Late rows count as money received (Assumption 4).
-- ---------------------------------------------------------------------
SELECT Payment_Status, COUNT(*) AS Instalments, SUM(Payment_Amount) AS Amount
FROM   Loan_Payments
GROUP  BY Payment_Status
ORDER  BY Payment_Status;

SELECT SUM(Payment_Amount) AS Total_Repayments_Received
FROM   Loan_Payments
WHERE  Payment_Status IN ('Paid', 'Late');

-- #####################################################################
-- ADVANCED BUSINESS ANALYSIS
-- #####################################################################

-- ---------------------------------------------------------------------
-- Q29. Second-highest account balance (three ways; all give the same answer)
-- ---------------------------------------------------------------------
-- Method 1: ORDER BY + LIMIT/OFFSET (skip the first row, take one).
--           DISTINCT matters when two accounts share the top balance.
SELECT DISTINCT Account_Balance AS Second_Highest_Balance
FROM   Accounts
ORDER  BY Account_Balance DESC
LIMIT  1 OFFSET 1;

-- Method 2: subquery - the highest balance that is smaller than the maximum.
SELECT MAX(Account_Balance) AS Second_Highest_Balance
FROM   Accounts
WHERE  Account_Balance < (SELECT MAX(Account_Balance) FROM Accounts);

-- Method 3: DENSE_RANK - rank 2 means second highest (works for "Nth highest" too).
WITH ranked AS (
    SELECT Account_ID, Customer_ID, Account_Balance,
           DENSE_RANK() OVER (ORDER BY Account_Balance DESC) AS Rnk
    FROM   Accounts
)
SELECT Account_ID, Customer_ID, Account_Balance
FROM   ranked
WHERE  Rnk = 2;

-- ---------------------------------------------------------------------
-- Q30. Rank customers by their total transaction amount (Successful only)
-- RANK leaves gaps after ties; DENSE_RANK does not; both shown. Top 15 listed.
-- ---------------------------------------------------------------------
WITH customer_totals AS (
    SELECT c.Customer_ID,
           CONCAT(c.First_Name, ' ', c.Last_Name) AS Customer_Name,
           SUM(t.Transaction_Amount)              AS Total_Amount
    FROM   Customers c
    JOIN   Accounts a     ON a.Customer_ID = c.Customer_ID
    JOIN   Transactions t ON t.Account_ID  = a.Account_ID
    WHERE  t.Transaction_Status = 'Successful'
    GROUP  BY c.Customer_ID, c.First_Name, c.Last_Name
)
SELECT Customer_ID, Customer_Name, Total_Amount,
       RANK()       OVER (ORDER BY Total_Amount DESC) AS Amount_Rank,
       DENSE_RANK() OVER (ORDER BY Total_Amount DESC) AS Amount_Dense_Rank
FROM   customer_totals
ORDER  BY Amount_Rank
LIMIT  15;

-- ---------------------------------------------------------------------
-- Q31. Top-performing branches by transaction volume
-- Volume = number of Successful transactions (amount shown as a tie-breaker view).
-- ---------------------------------------------------------------------
WITH branch_activity AS (
    SELECT b.Branch_ID, b.Branch_Name,
           COUNT(t.Transaction_ID)                AS Successful_Transactions,
           COALESCE(SUM(t.Transaction_Amount), 0) AS Total_Amount
    FROM   Branches b
    LEFT JOIN Accounts a     ON a.Branch_ID  = b.Branch_ID
    LEFT JOIN Transactions t ON t.Account_ID = a.Account_ID AND t.Transaction_Status = 'Successful'
    GROUP  BY b.Branch_ID, b.Branch_Name
)
SELECT RANK() OVER (ORDER BY Successful_Transactions DESC) AS Volume_Rank,
       Branch_Name, Successful_Transactions, Total_Amount
FROM   branch_activity
ORDER  BY Volume_Rank, Branch_Name;

-- ---------------------------------------------------------------------
-- Q32. Customers whose account balance is higher than the overall average
-- Interpreted at account level: any account whose balance is above the
-- average balance of ALL accounts. A customer with several qualifying
-- accounts appears once per account.
-- ---------------------------------------------------------------------
SELECT c.Customer_ID,
       CONCAT(c.First_Name, ' ', c.Last_Name) AS Customer_Name,
       a.Account_ID, a.Account_Type, a.Account_Balance,
       (SELECT ROUND(AVG(Account_Balance), 2) FROM Accounts) AS Overall_Avg_Balance
FROM   Customers c
JOIN   Accounts  a ON a.Customer_ID = c.Customer_ID
WHERE  a.Account_Balance > (SELECT AVG(Account_Balance) FROM Accounts)
ORDER  BY a.Account_Balance DESC;

-- ---------------------------------------------------------------------
-- Q33. Month-over-month transaction growth (Successful amount)
-- LAG() fetches the previous month's total; growth % = (this - last) / last x 100.
-- January has no previous month, so its growth is NULL.
-- ---------------------------------------------------------------------
WITH monthly AS (
    SELECT DATE_FORMAT(Transaction_Date, '%Y-%m') AS Tx_Month,
           SUM(Transaction_Amount)                AS Total_Amount
    FROM   Transactions
    WHERE  Transaction_Status = 'Successful'
    GROUP  BY DATE_FORMAT(Transaction_Date, '%Y-%m')
)
SELECT Tx_Month,
       Total_Amount,
       LAG(Total_Amount) OVER (ORDER BY Tx_Month)                                        AS Previous_Month_Amount,
       ROUND((Total_Amount - LAG(Total_Amount) OVER (ORDER BY Tx_Month))
             / LAG(Total_Amount) OVER (ORDER BY Tx_Month) * 100, 2)                      AS MoM_Growth_Percent
FROM   monthly
ORDER  BY Tx_Month;

-- ---------------------------------------------------------------------
-- Q34. Percentage of successful versus failed (and pending) transactions
-- The subquery gives the grand total so each status can be shown as a percentage.
-- ---------------------------------------------------------------------
SELECT Transaction_Status,
       COUNT(*) AS Transactions,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Transactions), 2) AS Percentage
FROM   Transactions
GROUP  BY Transaction_Status
ORDER  BY Transactions DESC;

-- Successful vs failed only (pending excluded): "of the transactions that finished, how many worked?"
SELECT ROUND(SUM(Transaction_Status = 'Successful') * 100.0 / COUNT(*), 2) AS Successful_Pct_Of_Finished,
       ROUND(SUM(Transaction_Status = 'Failed')     * 100.0 / COUNT(*), 2) AS Failed_Pct_Of_Finished
FROM   Transactions
WHERE  Transaction_Status IN ('Successful', 'Failed');

-- ---------------------------------------------------------------------
-- Q35. Customers who have both loans and active bank accounts
-- Two EXISTS tests: at least one loan AND at least one Active account.
-- ---------------------------------------------------------------------
SELECT c.Customer_ID,
       CONCAT(c.First_Name, ' ', c.Last_Name) AS Customer_Name,
       (SELECT COUNT(*) FROM Loans l    WHERE l.Customer_ID = c.Customer_ID)                              AS Loans,
       (SELECT COUNT(*) FROM Accounts a WHERE a.Customer_ID = c.Customer_ID AND a.Account_Status = 'Active') AS Active_Accounts
FROM   Customers c
WHERE  EXISTS (SELECT 1 FROM Loans l    WHERE l.Customer_ID = c.Customer_ID)
  AND  EXISTS (SELECT 1 FROM Accounts a WHERE a.Customer_ID = c.Customer_ID AND a.Account_Status = 'Active')
ORDER  BY c.Customer_ID;
