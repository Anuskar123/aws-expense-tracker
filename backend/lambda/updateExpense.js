/**
 * Update Expense Lambda Function
 * 
 * Handles PUT /api/expenses/{id}
 * Updates an existing expense record
 */

const db = require('../config/db');

/**
 * Validate expense data
 */
function validateExpense(data) {
    const errors = [];
    
    if (data.amount !== undefined && (isNaN(data.amount) || data.amount <= 0)) {
        errors.push('Amount must be a positive number');
    }
    
    if (data.category !== undefined && data.category.trim() === '') {
        errors.push('Category cannot be empty');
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
        'Access-Control-Allow-Methods': 'PUT,OPTIONS',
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
        // Get expense ID from path parameters
        const id = event.pathParameters?.id;
        
        if (!id) {
            return {
                statusCode: 400,
                headers,
                body: JSON.stringify({
                    success: false,
                    message: 'Expense ID is required'
                })
            };
        }
        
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
        
        // Check if expense exists
        const [existing] = await db.query(
            'SELECT id FROM expenses WHERE id = ?',
            [id]
        );
        
        if (!existing) {
            return {
                statusCode: 404,
                headers,
                body: JSON.stringify({
                    success: false,
                    message: 'Expense not found'
                })
            };
        }
        
        // Build update query dynamically
        const updates = [];
        const params = [];
        
        if (body.amount !== undefined) {
            updates.push('amount = ?');
            params.push(parseFloat(body.amount));
        }
        if (body.category !== undefined) {
            updates.push('category = ?');
            params.push(body.category.trim());
        }
        if (body.description !== undefined) {
            updates.push('description = ?');
            params.push(body.description?.trim() || null);
        }
        if (body.expense_date !== undefined) {
            updates.push('expense_date = ?');
            params.push(body.expense_date);
        }
        
        if (updates.length === 0) {
            return {
                statusCode: 400,
                headers,
                body: JSON.stringify({
                    success: false,
                    message: 'No fields to update'
                })
            };
        }
        
        // Add ID to params
        params.push(id);
        
        // Update expense
        const sql = `UPDATE expenses SET ${updates.join(', ')} WHERE id = ?`;
        await db.query(sql, params);
        
        // Fetch updated expense
        const [expense] = await db.query(
            'SELECT * FROM expenses WHERE id = ?',
            [id]
        );
        
        return {
            statusCode: 200,
            headers,
            body: JSON.stringify({
                success: true,
                message: 'Expense updated successfully',
                data: expense
            })
        };
        
    } catch (error) {
        console.error('Error updating expense:', error);
        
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
        pathParameters: { id: req.params.id },
        body: JSON.stringify(req.body)
    };
    
    const response = await exports.handler(event);
    res.status(response.statusCode).json(JSON.parse(response.body));
};
