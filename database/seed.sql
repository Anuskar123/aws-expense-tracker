-- =============================================
-- Expense Tracker Sample Data
-- Purpose: Seed database with sample expenses for testing
-- =============================================

USE expense_tracker;

-- Insert sample expenses
INSERT INTO expenses (amount, category, description, expense_date) VALUES
    (450.00, 'Food', 'Grocery shopping for the week', '2025-12-15'),
    (1200.00, 'Bills', 'Monthly electricity bill', '2025-12-10'),
    (350.00, 'Transport', 'Fuel for motorcycle', '2025-12-18'),
    (800.00, 'Entertainment', 'Movie tickets and dinner', '2025-12-19'),
    (2500.00, 'Healthcare', 'Doctor consultation and medicines', '2025-12-12'),
    (150.00, 'Food', 'Lunch at restaurant', '2025-12-20'),
    (1800.00, 'Shopping', 'New pair of shoes', '2025-12-16'),
    (5000.00, 'Education', 'Online course subscription', '2025-12-14'),
    (200.00, 'Transport', 'Bus pass monthly subscription', '2025-12-11'),
    (600.00, 'Bills', 'Internet bill', '2025-12-13');

-- Verify data inserted
SELECT COUNT(*) as total_expenses FROM expenses;
SELECT category, COUNT(*) as count, SUM(amount) as total 
FROM expenses 
GROUP BY category 
ORDER BY total DESC;
