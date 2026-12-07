# Banking-Database-Management-Using-MySQL

## Project Overview

This project focuses on designing and analysing a relational banking database using MySQL. It simulates a banking environment where customer information, bank branches, accounts, financial transactions, loans, and loan repayments are stored and managed.

The project uses SQL queries to perform data analysis, identify business insights, manage database relationships, and solve real-world banking-related business questions.

The main objective is to demonstrate practical SQL knowledge, relational database design, data manipulation, data analysis, and query optimization.

## Objectives

- Design a relational banking database with multiple interconnected tables.
- Store and manage customer, account, transaction, branch, and loan information.
- Perform data retrieval and manipulation using SQL.
- Analyse banking transactions and customer account activities.
- Identify business insights using SQL queries.
- Apply database constraints to maintain data integrity.
- Demonstrate advanced SQL concepts such as CTEs, subqueries, and window functions.
- Understand database indexing and query optimization.

## Technologies Used

| Technology | Purpose |
|---|---|
| MySQL 8.0+ | Database management |
| MySQL Workbench | SQL development and execution |
| SQL | Database creation, management and analysis |
| GitHub | Project hosting and version control |

**Note:** This is a SQL-only project. No Python, Java, Excel, Power BI, or other programming languages were used.

## Database Structure

The database is named `BankingAnalysis` and contains six relational tables.

| Table Name | Description |
|---|---|
| Customers | Stores customer personal information. |
| Branches | Stores bank branch information. |
| Accounts | Stores customer account details and balances. |
| Transactions | Stores deposits, withdrawals and transfers. |
| Loans | Stores customer loan information. |
| Loan_Payments | Stores loan repayment records. 


### Database Relationships

- One customer can have multiple bank accounts.
- One branch can manage multiple accounts.
- One account can have multiple transactions.
- One customer can have multiple loans.
- One loan can have multiple repayment records.

## Dataset Information

The project contains the following sample records:

| Table | Number of Records |
|---|---:|
| Customers | 60 |
| Branches | 12 |
| Accounts | 75 |
| Transactions | 420 |
| Loans | 25 |
| Loan_Payments | 308 |

The dataset contains fictional customer information and simulated banking transactions created for database analysis and learning purposes.

## SQL Concepts Implemented

### 1. Basic SQL
- CREATE DATABASE
- CREATE TABLE
- INSERT INTO
- SELECT
- WHERE
- DISTINCT
- ORDER BY
- LIMIT
- UPDATE
- DELETE
- ALTER TABLE

### 2. Filtering and Aggregate Functions
- AND, OR, NOT
- BETWEEN
- IN
- LIKE
- COUNT()
- SUM()
- AVG()
- MIN()
- MAX()

### 3. Intermediate SQL
- INNER JOIN
- LEFT JOIN
- RIGHT JOIN
- GROUP BY
- HAVING
- CASE WHEN
- Date and Time Functions
- String Functions

### 4. Advanced SQL
- Subqueries
- Correlated Subqueries
- Common Table Expressions (CTEs)
- ROW_NUMBER()
- RANK()
- DENSE_RANK()
- LAG()
- NTILE()
- Window Functions
- Views
- Indexes
- Stored Procedures
- EXPLAIN

### 5. Database Management
- Primary Keys
- Foreign Keys
- UNIQUE Constraints
- CHECK Constraints
- NOT NULL Constraints
- Referential Integrity
- COMMIT and ROLLBACK
- SAVEPOINT

## Business Analysis Performed

The project answers 35 business-related questions using SQL queries.

### Customer Analysis
1. Find the total number of registered customers.
2. Analyse customer distribution by city.
3. Identify the oldest and youngest customers.
4. Find customers registered during a specific period.
5. Identify customers who own multiple accounts.
6. Find customers who do not have any bank accounts.

### Account Analysis
7. Calculate active, inactive, and closed accounts.
8. Find the top 10 customers with the highest total account balances.
9. Calculate the average account balance.
10. Identify accounts with balances below ₹5,000.
11. Find the most popular account type.
12. Calculate the total account balance managed by each branch.

### Transaction Analysis
13. Calculate total deposits and withdrawals.
14. Find the top 10 customers based on successful transaction amounts.
15. Identify customers who have never made a transaction.
16. Find the highest and lowest successful transaction amounts.
17. Analyse monthly transaction volumes.
18. Identify the most frequently used transaction type.
19. Find failed and pending transactions.
20. Identify accounts with unusually frequent transactions.
21. Calculate transaction amounts for each bank branch.

### Loan Analysis
22. Calculate the total loan amount issued.
23. Identify customers with the highest loan amounts.
24. Find customers with multiple loans.
25. Calculate average interest rates by loan type.
26. Identify active, closed, and defaulted loans.
27. Find loans with overdue or missed instalments.
28. Calculate total loan repayments received.

### Advanced Business Analysis
29. Find the second-highest account balance.
30. Rank customers based on transaction amounts.
31. Identify top-performing bank branches based on transaction volume.
32. Find accounts with balances higher than the overall average.
33. Calculate month-over-month transaction growth.
34. Calculate successful, failed, and pending transaction percentages.
35. Identify customers who have both loans and active accounts.

## Key Findings from the Sample Dataset

Some important results obtained from the SQL analysis:

- Total registered customers: 60.
- Total bank accounts: 75.
- Total transactions: 420.
- Total loans: 25.
- Total loan repayments: 308.
- Savings accounts are the most popular account type, with 38 accounts.
- Delhi Connaught Place Branch has the highest successful transaction volume.
- 88.33% of all transactions are successful.
- 28 transactions failed and 21 transactions are pending.
- 19 customers own multiple bank accounts.
- 7 customers do not have any bank accounts.

These findings are based on the fictional sample dataset included in the project.

## Project Folder Structure

```text
BankingAnalysis_Project/
│
├── 01_Create_Database.sql
├── 02_Create_Tables.sql
├── 03_Insert_Sample_Data.sql
├── 04_Basic_Queries.sql
├── 05_Intermediate_Queries.sql
├── 06_Advanced_Queries.sql
├── 07_Business_Analysis.sql
├── 08_Views_Indexes.sql
│
├── ER_Diagram.png
│
├── Query_Results/
│   ├── 04_Basic_Queries_output.txt
│   ├── 05_Intermediate_Queries_output.txt
│   ├── 06_Advanced_Queries_output.txt
│   ├── 07_Business_Analysis_output.txt
│   ├── 08_Constraint_Tests_output.txt
│   └── 08_Views_Indexes_output.txt
│
└── README.md
```

## How to Run the Project

1. Install MySQL Server 8.0 or later.
2. Install and open MySQL Workbench.
3. Connect to your local MySQL server.
4. Open the project SQL files in MySQL Workbench.
5. Execute the SQL scripts in the following order:

   - 01_Create_Database.sql
   - 02_Create_Tables.sql
   - 03_Insert_Sample_Data.sql
   - 04_Basic_Queries.sql
   - 05_Intermediate_Queries.sql
   - 06_Advanced_Queries.sql
   - 07_Business_Analysis.sql
   - 08_Views_Indexes.sql

6. Execute the queries and review their outputs.

**Important:** The first script drops and recreates the BankingAnalysis database. Do not run it if you want to preserve existing changes in your database. The constraint tests in the last script are intentionally commented out.

## Database Integrity and Optimization

The project also demonstrates database management practices:

- Primary and foreign keys to establish relationships.
- CHECK constraints to prevent invalid data.
- UNIQUE constraints to avoid duplicate email addresses and phone numbers.
- Indexing to improve data retrieval.
- EXPLAIN to compare query execution plans.
- Transactions using COMMIT and ROLLBACK to demonstrate safe database operations.

## Limitations

- The project uses fictional sample data rather than real banking information.
- Account balances are stored separately and are not reconciled against transaction records.
- Transfer transactions record only one side of a transfer.
- Loan repayment due dates use a defined assumption for analytical purposes.
- The dataset is relatively small and intended for SQL learning and demonstration.

## What I Learned

Through this project, I gained practical experience in:

- Designing relational databases.
- Creating and managing multiple interconnected tables.
- Writing basic, intermediate, and advanced SQL queries.
- Analysing customer and financial transaction data.
- Using joins, subqueries, CTEs, and window functions.
- Maintaining data integrity using constraints.
- Understanding database indexing and query optimization.
- Solving business-related problems using SQL.

## Author
Sarthak Negi



**Project:** Banking Database Management and Analysis Using MySQL

**Domain:** SQL | Database Management | Data Analysis
