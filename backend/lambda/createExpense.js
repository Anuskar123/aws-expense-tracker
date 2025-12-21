/**
 * Lambda Function - Create Expense (Demo Mode)
 * Returns success response without requiring database
 */

exports.handler = async (event) => {
    // CORS headers
    const headers = {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Headers': 'Content-Type,X-Api-Key',
        'Access-Control-Allow-Methods': 'POST,OPTIONS',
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
        const body = JSON.parse(event.body || '{}');
        
        // Validate required fields
        if (!body.amount || !body.category || !body.expense_date) {
            return {
                statusCode: 400,
                headers,
                body: JSON.stringify({
                    success: false,
                    message: 'Missing required fields: amount, category, expense_date'
                })
            };
        }
        
        // Return simulated success with new ID
        const newExpense = {
            id: Math.floor(Math.random() * 10000),
            amount: parseFloat(body.amount),
            category: body.category,
            description: body.description || '',
            expense_date: body.expense_date,
            created_at: new Date().toISOString()
        };
        
        return {
            statusCode: 201,
            headers,
            body: JSON.stringify({
                success: true,
                message: 'Expense created successfully (Demo Mode - will not persist)',
                data: newExpense,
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
