/**
 * Create Expense Lambda Function
 * 
 * Handles POST /api/expenses
 * Creates a new expense record in the database
 */

const db = require('../config/db');

/**
 * Validate expense data
 */
function validateExpense(data) {
    const errors = [];
    
    if (!data.amount || isNaN(data.amount) || data.amount <= 0) {
        errors.push('Amount must be a positive number');
    }
    
    if (!data.category || data.category.trim() === '') {
        errors.push('Category is required');
    }
    
    if (!data.expense_date) {
        errors.push('Expense date is required');
    }
    
    return errors;
}

/**
 * Lambda handler function
 */
exports.handler = async (event) => {
    // CORS headers
    const headers = {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Headers': 'Content-Type,X-Api-Key',
        'Access-Control-Allow-Methods': 'POST,OPTIONS',
        'Content-Type': 'application/json'
    };
    
    // Handle OPTIONS request (CORS preflight)
    if (event.httpMethod === 'OPTIONS') {
        return {
            statusCode: 200,
            headers,
            body: ''
        };
    }
    
    try {
        // Parse request body
        const body = JSON.parse(event.body || '{}');
        
        // Validate input
        const errors = validateExpense(body);
        if (errors.length > 0) {
            return {
                statusCode: 400,
                headers,
                body: JSON.stringify({
                    success: false,
                    message: 'Validation failed',
                    errors
                })
            };
        }
        
        // Insert expense into database
        const sql = `
            INSERT INTO expenses (amount, category, description, expense_date)
            VALUES (?, ?, ?, ?)
        `;
        
        const params = [
            parseFloat(body.amount),
            body.category.trim(),
            body.description?.trim() || null,
            body.expense_date
        ];
        
        const result = await db.query(sql, params);
        
        // Fetch the created expense
        const [expense] = await db.query(
            'SELECT * FROM expenses WHERE id = ?',
            [result.insertId]
        );
        
        return {
            statusCode: 201,
            headers,
            body: JSON.stringify({
                success: true,
                message: 'Expense created successfully',
                data: expense
            })
        };
        
    } catch (error) {
        console.error('Error creating expense:', error);
        
        return {
            statusCode: 500,
            headers,
            body: JSON.stringify({
                success: false,
                message: 'Internal server error',
                error: error.message
            })
        };
    }
};

/**
 * For local testing with Express.js (VM-based approach)
 */
exports.express = async (req, res) => {
    const event = {
        httpMethod: req.method,
        body: JSON.stringify(req.body)
    };
    
    const response = await exports.handler(event);
    res.status(response.statusCode).json(JSON.parse(response.body));
};
