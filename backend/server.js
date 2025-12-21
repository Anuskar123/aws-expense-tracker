/**
 * Express.js Server for VM-Based Deployment
 * 
 * This server wraps the Lambda functions for local/VM deployment
 * Can also be used for local testing before deploying to AWS
 */

const express = require('express');
const cors = require('cors');
require('dotenv').config();

const db = require('./config/db');
const createExpense = require('./lambda/createExpense');
const getExpenses = require('./lambda/getExpenses');
const updateExpense = require('./lambda/updateExpense');
const deleteExpense = require('./lambda/deleteExpense');

const app = express();
const PORT = process.env.PORT || 3000;

// API Key for simple authentication
const API_KEY = process.env.API_KEY || 'expense-tracker-demo-key-2025';

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Request logging
app.use((req, res, next) => {
    console.log(`${new Date().toISOString()} - ${req.method} ${req.path}`);
    next();
});

// API Key authentication middleware
const authenticateApiKey = (req, res, next) => {
    const apiKey = req.headers['x-api-key'];
    
    if (!apiKey || apiKey !== API_KEY) {
        return res.status(401).json({
            success: false,
            message: 'Unauthorized - Invalid or missing API key'
        });
    }
    
    next();
};

// Apply API key authentication to all /api routes
app.use('/api', authenticateApiKey);

// Health check endpoint (no auth required)
app.get('/health', async (req, res) => {
    const dbConnected = await db.testConnection();
    
    res.json({
        status: 'ok',
        timestamp: new Date().toISOString(),
        database: dbConnected ? 'connected' : 'disconnected',
        version: '1.0.0'
    });
});

// API Routes
app.post('/api/expenses', createExpense.express);
app.get('/api/expenses', getExpenses.express);
app.put('/api/expenses/:id', updateExpense.express);
app.delete('/api/expenses/:id', deleteExpense.express);

// Get expense categories
app.get('/api/categories', async (req, res) => {
    try {
        const categories = await db.query('SELECT * FROM categories ORDER BY name');
        res.json({
            success: true,
            data: categories
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Failed to fetch categories',
            error: error.message
        });
    }
});

// 404 handler
app.use((req, res) => {
    res.status(404).json({
        success: false,
        message: 'Route not found'
    });
});

// Error handler
app.use((err, req, res, next) => {
    console.error('Server error:', err);
    res.status(500).json({
        success: false,
        message: 'Internal server error',
        error: process.env.NODE_ENV === 'development' ? err.message : undefined
    });
});

// Start server
async function startServer() {
    try {
        // Test database connection
        const dbConnected = await db.testConnection();
        
        if (!dbConnected) {
            console.error('Failed to connect to database. Please check your configuration.');
            process.exit(1);
        }
        
        app.listen(PORT, () => {
            console.log(`
╔════════════════════════════════════════╗
║   Expense Tracker API Server          ║
╚════════════════════════════════════════╝

Server running on port: ${PORT}
Environment: ${process.env.NODE_ENV || 'development'}
API Key: ${API_KEY}

Database: Connected ✓

API Endpoints:
  POST   /api/expenses      - Create expense
  GET    /api/expenses      - Get all expenses
  PUT    /api/expenses/:id  - Update expense
  DELETE /api/expenses/:id  - Delete expense
  GET    /api/categories    - Get categories
  
Health Check:
  GET    /health

Press Ctrl+C to stop
            `);
        });
    } catch (error) {
        console.error('Failed to start server:', error);
        process.exit(1);
    }
}

// Graceful shutdown
process.on('SIGTERM', async () => {
    console.log('SIGTERM received, closing server...');
    await db.closePool();
    process.exit(0);
});

process.on('SIGINT', async () => {
    console.log('\nSIGINT received, closing server...');
    await db.closePool();
    process.exit(0);
});

// Start the server
startServer();

module.exports = app;
