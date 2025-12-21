/**
 * Get Expenses Lambda Function
 * 
 * Handles GET /api/expenses
 * Retrieves all expenses with optional category filtering
 */

const db = require('../config/db');

/**
 * Lambda handler function
 */
exports.handler = async (event) => {
    // CORS headers
    const headers = {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Headers': 'Content-Type,X-Api-Key',
        'Access-Control-Allow-Methods': 'GET,OPTIONS',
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
        // Get query parameters
        const category = event.queryStringParameters?.category;
        
        let sql = 'SELECT * FROM expenses';
        const params = [];
        
        // Filter by category if provided
        if (category) {
            sql += ' WHERE category = ?';
            params.push(category);
        }
        
        // Order by date (newest first)
        sql += ' ORDER BY expense_date DESC, created_at DESC';
        
        // Execute query
        const expenses = await db.query(sql, params);
        
        // Calculate summary statistics
        const summary = {
            total_expenses: expenses.length,
            total_amount: expenses.reduce((sum, exp) => sum + parseFloat(exp.amount), 0),
            categories: [...new Set(expenses.map(exp => exp.category))]
        };
        
        return {
            statusCode: 200,
            headers,
            body: JSON.stringify({
                success: true,
                message: 'Expenses retrieved successfully',
                data: expenses,
                summary
            })
        };
        
    } catch (error) {
        console.error('Error fetching expenses:', error);
        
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
        queryStringParameters: req.query
    };
    
    const response = await exports.handler(event);
    res.status(response.statusCode).json(JSON.parse(response.body));
};
