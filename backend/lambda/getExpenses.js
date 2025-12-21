/**
 * Lambda Function - Get Expenses (Mock Data Only - No DB Required)
 * Returns mock expense data for demo purposes
 */

// Mock expense data
const MOCK_EXPENSES = [
    {
        id: 1,
        amount: 1500.00,
        category: 'Food',
        description: 'Grocery shopping at supermarket',
        expense_date: new Date().toISOString().split('T')[0],
        created_at: new Date().toISOString()
    },
    {
        id: 2,
        amount: 800.00,
        category: 'Transport',
        description: 'Monthly bus pass',
        expense_date: new Date(Date.now() - 86400000).toISOString().split('T')[0],
        created_at: new Date().toISOString()
    },
    {
        id: 3,
        amount: 2500.00,
        category: 'Shopping',
        description: 'New wireless headphones',
        expense_date: new Date(Date.now() - 172800000).toISOString().split('T')[0],
        created_at: new Date().toISOString()
    },
    {
        id: 4,
        amount: 500.00,
        category: 'Entertainment',
        description: 'Movie tickets and dinner',
        expense_date: new Date(Date.now() - 259200000).toISOString().split('T')[0],
        created_at: new Date().toISOString()
    },
    {
        id: 5,
        amount: 3500.00,
        category: 'Bills',
        description: 'Monthly electricity bill',
        expense_date: new Date(Date.now() - 345600000).toISOString().split('T')[0],
        created_at: new Date().toISOString()
    },
    {
        id: 6,
        amount: 1200.00,
        category: 'Healthcare',
        description: 'Doctor visit and medicine',
        expense_date: new Date(Date.now() - 432000000).toISOString().split('T')[0],
        created_at: new Date().toISOString()
    },
    {
        id: 7,
        amount: 4500.00,
        category: 'Education',
        description: 'Online course subscription',
        expense_date: new Date(Date.now() - 518400000).toISOString().split('T')[0],
        created_at: new Date().toISOString()
    }
];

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
        
        let expenses = [...MOCK_EXPENSES];
        
        // Filter by category if requested
        if (category && category !== 'all') {
            expenses = expenses.filter(exp => exp.category === category);
        }
        
        // Calculate summary statistics
        const summary = {
            total_expenses: expenses.length,
            total_amount: expenses.reduce((sum, exp) => sum + parseFloat(exp.amount), 0),
            categories: [...new Set(MOCK_EXPENSES.map(exp => exp.category))]
        };
        
        return {
            statusCode: 200,
            headers,
            body: JSON.stringify({
                success: true,
                message: 'Expenses retrieved successfully (Demo Mode)',
                data: expenses,
                summary,
                demo_mode: true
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
