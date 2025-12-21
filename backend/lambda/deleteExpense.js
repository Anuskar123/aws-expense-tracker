/**
 * Delete Expense Lambda Function
 * 
 * Handles DELETE /api/expenses/{id}
 * Deletes an expense record from the database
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
        'Access-Control-Allow-Methods': 'DELETE,OPTIONS',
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
        
        // Check if expense exists
        const [existing] = await db.query(
            'SELECT * FROM expenses WHERE id = ?',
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
        
        // Delete expense
        await db.query('DELETE FROM expenses WHERE id = ?', [id]);
        
        return {
            statusCode: 200,
            headers,
            body: JSON.stringify({
                success: true,
                message: 'Expense deleted successfully',
                data: existing
            })
        };
        
    } catch (error) {
        console.error('Error deleting expense:', error);
        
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
        pathParameters: { id: req.params.id }
    };
    
    const response = await exports.handler(event);
    res.status(response.statusCode).json(JSON.parse(response.body));
};
