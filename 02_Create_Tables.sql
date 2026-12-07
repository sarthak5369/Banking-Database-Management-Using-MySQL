-- =====================================================================
-- 02_Create_Tables.sql
-- Purpose : Create the six tables, their keys and data-integrity rules.
-- Run     : After 01_Create_Database.sql.
--
-- RELATIONSHIPS (one-to-many unless stated)
--   Customers 1---* Accounts          (a customer can own many accounts)
--   Branches  1---* Accounts          (a branch holds many accounts)
--   Accounts  1---* Transactions      (an account has many transactions)
--   Customers 1---* Loans             (a customer can take many loans)
--   Loans     1---* Loan_Payments     (a loan is repaid in many instalments)
--
-- DESIGN NOTES (good to mention in an interview)
--   * PRIMARY KEY  = uniquely identifies each row.
--   * FOREIGN KEY  = guarantees a child row always points to a real parent row
--                    (referential integrity). ON DELETE RESTRICT (the default
--                    behaviour, written out here) blocks deleting a parent that
--                    still has children, e.g. you cannot delete a customer who
--                    still owns an account.
--   * CHECK        = rejects invalid values (negative balances, zero amounts...).
--                    CHECK constraints are enforced from MySQL 8.0.16 onwards.
--   * DECIMAL(15,2) is used for money because FLOAT/DOUBLE can introduce
--     rounding errors, which is unacceptable for financial data.
--   * Loan_Term_Months is one small addition to the brief: without the loan
--     length we could not say how many instalments are due (see Question 27).
-- =====================================================================

USE BankingAnalysis;

-- ---------------------------------------------------------------------
-- Table 1: Customers
-- ---------------------------------------------------------------------
CREATE TABLE Customers (
    Customer_ID        INT            NOT NULL AUTO_INCREMENT,
    First_Name         VARCHAR(50)    NOT NULL,
    Last_Name          VARCHAR(50)    NOT NULL,
    Email              VARCHAR(100)   NOT NULL,
    Phone              VARCHAR(15)    NOT NULL,
    Age                TINYINT UNSIGNED NOT NULL,
    Gender             VARCHAR(10)    NOT NULL,
    City               VARCHAR(50)    NOT NULL,
    Registration_Date  DATE           NOT NULL,
    CONSTRAINT pk_customers        PRIMARY KEY (Customer_ID),
    CONSTRAINT uq_customers_email  UNIQUE (Email),
    CONSTRAINT uq_customers_phone  UNIQUE (Phone),
    CONSTRAINT chk_customers_age   CHECK (Age BETWEEN 18 AND 100),
    CONSTRAINT chk_customers_gender CHECK (Gender IN ('Male', 'Female', 'Other'))
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Table 2: Branches
-- ---------------------------------------------------------------------
CREATE TABLE Branches (
    Branch_ID       INT          NOT NULL AUTO_INCREMENT,
    Branch_Name     VARCHAR(100) NOT NULL,
    City            VARCHAR(50)  NOT NULL,
    State           VARCHAR(50)  NOT NULL,
    Branch_Manager  VARCHAR(100) NOT NULL,
    CONSTRAINT pk_branches        PRIMARY KEY (Branch_ID),
    CONSTRAINT uq_branches_name   UNIQUE (Branch_Name)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Table 3: Accounts
-- ---------------------------------------------------------------------
CREATE TABLE Accounts (
    Account_ID         INT            NOT NULL AUTO_INCREMENT,
    Customer_ID        INT            NOT NULL,
    Branch_ID          INT            NOT NULL,
    Account_Type       VARCHAR(10)    NOT NULL,
    Account_Balance    DECIMAL(15,2)  NOT NULL DEFAULT 0.00,
    Account_Open_Date  DATE           NOT NULL,
    Account_Status     VARCHAR(10)    NOT NULL DEFAULT 'Active',
    CONSTRAINT pk_accounts          PRIMARY KEY (Account_ID),
    CONSTRAINT fk_accounts_customer FOREIGN KEY (Customer_ID)
        REFERENCES Customers (Customer_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_accounts_branch   FOREIGN KEY (Branch_ID)
        REFERENCES Branches (Branch_ID)    ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_accounts_type    CHECK (Account_Type IN ('Savings', 'Current', 'Salary')),
    CONSTRAINT chk_accounts_balance CHECK (Account_Balance >= 0),
    CONSTRAINT chk_accounts_status  CHECK (Account_Status IN ('Active', 'Inactive', 'Closed'))
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Table 4: Transactions
-- ---------------------------------------------------------------------
CREATE TABLE Transactions (
    Transaction_ID      INT            NOT NULL AUTO_INCREMENT,
    Account_ID          INT            NOT NULL,
    Transaction_Type    VARCHAR(10)    NOT NULL,
    Transaction_Amount  DECIMAL(15,2)  NOT NULL,
    Transaction_Date    DATETIME       NOT NULL,
    Transaction_Status  VARCHAR(10)    NOT NULL,
    Description         VARCHAR(150)   NULL,
    CONSTRAINT pk_transactions       PRIMARY KEY (Transaction_ID),
    CONSTRAINT fk_transactions_acct  FOREIGN KEY (Account_ID)
        REFERENCES Accounts (Account_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_tx_type    CHECK (Transaction_Type IN ('Deposit', 'Withdrawal', 'Transfer')),
    CONSTRAINT chk_tx_amount  CHECK (Transaction_Amount > 0),          -- prevents zero / negative amounts
    CONSTRAINT chk_tx_status  CHECK (Transaction_Status IN ('Successful', 'Failed', 'Pending'))
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Table 5: Loans
-- ---------------------------------------------------------------------
CREATE TABLE Loans (
    Loan_ID            INT            NOT NULL AUTO_INCREMENT,
    Customer_ID        INT            NOT NULL,
    Loan_Type          VARCHAR(20)    NOT NULL,
    Loan_Amount        DECIMAL(15,2)  NOT NULL,
    Interest_Rate      DECIMAL(5,2)   NOT NULL,           -- yearly rate in percent, e.g. 9.50
    Loan_Start_Date    DATE           NOT NULL,
    Loan_Term_Months   SMALLINT UNSIGNED NOT NULL,        -- total number of monthly instalments
    Loan_Status        VARCHAR(10)    NOT NULL DEFAULT 'Active',
    CONSTRAINT pk_loans          PRIMARY KEY (Loan_ID),
    CONSTRAINT fk_loans_customer FOREIGN KEY (Customer_ID)
        REFERENCES Customers (Customer_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_loans_type    CHECK (Loan_Type IN ('Home', 'Car', 'Personal', 'Education', 'Business')),
    CONSTRAINT chk_loans_amount  CHECK (Loan_Amount > 0),
    CONSTRAINT chk_loans_rate    CHECK (Interest_Rate > 0 AND Interest_Rate <= 36),
    CONSTRAINT chk_loans_term    CHECK (Loan_Term_Months > 0),
    CONSTRAINT chk_loans_status  CHECK (Loan_Status IN ('Active', 'Closed', 'Defaulted'))
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Table 6: Loan_Payments
-- One row = one monthly instalment.
--   Paid   = received on or within 5 days after the due date
--   Late   = received more than 5 days after the due date
--   Missed = due date passed and the money was NOT received
--            (Payment_Date then holds the DUE date, Payment_Amount the amount owed)
-- ---------------------------------------------------------------------
CREATE TABLE Loan_Payments (
    Payment_ID      INT            NOT NULL AUTO_INCREMENT,
    Loan_ID         INT            NOT NULL,
    Payment_Amount  DECIMAL(15,2)  NOT NULL,
    Payment_Date    DATE           NOT NULL,
    Payment_Status  VARCHAR(10)    NOT NULL,
    CONSTRAINT pk_loan_payments   PRIMARY KEY (Payment_ID),
    CONSTRAINT fk_payments_loan   FOREIGN KEY (Loan_ID)
        REFERENCES Loans (Loan_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_payment_amount CHECK (Payment_Amount > 0),
    CONSTRAINT chk_payment_status CHECK (Payment_Status IN ('Paid', 'Late', 'Missed'))
) ENGINE = InnoDB;

-- Verify: list the six tables just created.
SHOW TABLES;
