/**
 * Lambda Function - Update Expense (Demo Mode)  
 * Returns success response without requiring database
 */

exports.handler = async (event) => {
    // CORS headers
    const headers = {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Headers': 'Content-Type,X-Api-Key',
        'Access-Control-Allow-Methods': 'PUT,OPTIONS',
        'Content-Type': 'application/json'
    };
    
    // Handle OPTIONS request
    if (event.httpMethod === 'OPTIONS') {
        return {
            statusCode: 200,
            headers,
            body: ''
        };
    }
    
    try {
        const expenseId = event.pathParameters?.id;
        const body = JSON.parse(event.body || '{}');
        
        if (!expenseId) {
            return {
                statusCode: 400,
                headers,
                body: JSON.stringify({
                    success: false,
                    message: 'Expense ID is required'
                })
            };
        }
        
        // Return simulated success
        return {
            statusCode: 200,
            headers,
            body: JSON.stringify({
                success: true,
                message: 'Expense updated successfully (Demo Mode)',
                data: {
                    id: expenseId,
                    ...body,
                    updated_at: new Date().toISOString()
                },
                demo_mode: true
            })
        };
        
    } catch (error) {
        console.error('Error:', error);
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
