-- =====================================================================
-- 01_Create_Database.sql
-- Purpose : Create (or re-create) the BankingAnalysis database.
-- Run     : First. Safe to re-run: it drops the old copy and starts clean.
-- =====================================================================

-- WHAT IT DOES: removes the database if it already exists, so that running the
-- whole project again always starts from a clean, known state.
-- WARNING: DROP DATABASE deletes everything inside it. Fine for a practice project,
-- never run casually on a real system.
DROP DATABASE IF EXISTS BankingAnalysis;

-- WHAT IT DOES: creates the database. utf8mb4 is MySQL's full UTF-8 character set,
-- so any name or symbol (including the rupee sign) is stored correctly.
CREATE DATABASE BankingAnalysis
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

-- WHAT IT DOES: tells MySQL "all following statements apply to this database".
USE BankingAnalysis;

-- Quick check that the database exists and is selected.
SELECT DATABASE() AS Current_Database;
