-- =============================================
-- Expense Tracker Database Schema
-- Database: expense_tracker
-- =============================================

-- Create database
CREATE DATABASE IF NOT EXISTS expense_tracker;
USE expense_tracker;

-- =============================================
-- Table: expenses
-- Purpose: Store all expense records
-- =============================================
CREATE TABLE IF NOT EXISTS expenses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    amount DECIMAL(10, 2) NOT NULL CHECK (amount > 0),
    category VARCHAR(50) NOT NULL,
    description VARCHAR(255),
    expense_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Indexes for better query performance
    INDEX idx_category (category),
    INDEX idx_date (expense_date),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- Table: categories (Optional - for reference)
-- Purpose: Predefined expense categories
-- =============================================
CREATE TABLE IF NOT EXISTS categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert default categories
INSERT INTO categories (name, description) VALUES
    ('Food', 'Food and dining expenses'),
    ('Transport', 'Transportation and commute'),
    ('Shopping', 'Shopping and retail'),
    ('Entertainment', 'Entertainment and leisure'),
    ('Bills', 'Utility bills and services'),
    ('Healthcare', 'Medical and health expenses'),
    ('Education', 'Education and learning'),
    ('Other', 'Miscellaneous expenses')
ON DUPLICATE KEY UPDATE name=name;
