# Backend Layer

This directory contains the backend application layer for the Expense Tracker, implementing the business logic and REST API.

## Structure

```
backend/
├── server.js              # Express.js server (for VM deployment)
├── config/
│   └── db.js             # Database configuration and connection pool
├── lambda/               # Lambda functions (for serverless deployment)
│   ├── createExpense.js  # POST /api/expenses
│   ├── getExpenses.js    # GET /api/expenses
│   ├── updateExpense.js  # PUT /api/expenses/:id
│   ├── deleteExpense.js  # DELETE /api/expenses/:id
│   └── package.json      # Dependencies
└── .env.example          # Environment variables template
```

## API Endpoints

### Create Expense
- **Endpoint:** `POST /api/expenses`
- **Authentication:** API Key required (`X-Api-Key` header)
- **Request Body:**
```json
{
  "amount": 500.00,
  "category": "Food",
  "description": "Grocery shopping",
  "expense_date": "2025-12-21"
}
```
- **Response:**
```json
{
  "success": true,
  "message": "Expense created successfully",
  "data": { "id": 1, "amount": 500, ... }
}
```

### Get All Expenses
- **Endpoint:** `GET /api/expenses?category=Food`
- **Authentication:** API Key required
- **Query Parameters:** `category` (optional)
- **Response:**
```json
{
  "success": true,
  "data": [...],
  "summary": {
    "total_expenses": 10,
    "total_amount": 5000.00,
    "categories": ["Food", "Transport"]
  }
}
```

### Update Expense
- **Endpoint:** `PUT /api/expenses/:id`
- **Authentication:** API Key required
- **Request Body:** (all fields optional)
```json
{
  "amount": 600.00,
  "category": "Shopping",
  "description": "Updated description",
  "expense_date": "2025-12-22"
}
```

### Delete Expense
- **Endpoint:** `DELETE /api/expenses/:id`
- **Authentication:** API Key required
- **Response:**
```json
{
  "success": true,
  "message": "Expense deleted successfully"
}
```

## Deployment Options

### Option 1: VM-Based (Express.js Server)

**Install dependencies:**
```bash
cd backend
npm install
```

**Configure environment:**
```bash
cp .env.example .env
# Edit .env with your database credentials
```

**Run server:**
```bash
npm start
# or for development with auto-reload:
npm run dev
```

**Server will start on port 3000** (configurable in `.env`)

### Option 2: Serverless (AWS Lambda)

**Package functions:**
```bash
cd lambda
npm install
zip -r createExpense.zip createExpense.js ../config/ node_modules/
zip -r getExpenses.zip getExpenses.js ../config/ node_modules/
zip -r updateExpense.zip updateExpense.js ../config/ node_modules/
zip -r deleteExpense.zip deleteExpense.js ../config/ node_modules/
```

**Create Lambda functions via AWS Console:**
1. Runtime: Node.js 18
2. Upload ZIP files
3. Set environment variables:
   - `DB_HOST`: RDS endpoint
   - `DB_USER`: Database username
   - `DB_PASSWORD`: Database password
   - `DB_NAME`: expense_tracker

**Configure API Gateway:**
- Create REST API
- Link each endpoint to corresponding Lambda function
- Enable CORS
- Create API Key and Usage Plan

## Environment Variables

Create a `.env` file with the following:

```bash
# Database Configuration
DB_HOST=localhost           # or RDS endpoint
DB_USER=root
DB_PASSWORD=your_password
DB_NAME=expense_tracker
DB_PORT=3306

# Server Configuration
PORT=3000
API_KEY=expense-tracker-demo-key-2025
NODE_ENV=development
```

## Authentication

All API endpoints require an API key passed via the `X-Api-Key` header:

```bash
curl -X GET http://localhost:3000/api/expenses \
  -H "X-Api-Key: expense-tracker-demo-key-2025"
```

## Testing

**Test health endpoint:**
```bash
curl http://localhost:3000/health
```

**Test create expense:**
```bash
curl -X POST http://localhost:3000/api/expenses \
  -H "X-Api-Key: expense-tracker-demo-key-2025" \
  -H "Content-Type: application/json" \
  -d '{
    "amount": 500,
    "category": "Food",
    "description": "Test expense",
    "expense_date": "2025-12-21"
  }'
```

## Dependencies

```json
{
  "express": "^4.18.2",      // Web framework
  "mysql2": "^3.6.5",        // MySQL driver
  "cors": "^2.8.5",          // CORS middleware
  "dotenv": "^16.3.1"        // Environment variables
}
```

## Error Handling

The API returns consistent error responses:

```json
{
  "success": false,
  "message": "Error description",
  "errors": ["Validation error 1", "..."]
}
```

**HTTP Status Codes:**
- `200` - Success
- `201` - Created
- `400` - Bad Request (validation errors)
- `401` - Unauthorized (missing/invalid API key)
- `404` - Not Found
- `500` - Internal Server Error

## Development

**Start with auto-reload:**
```bash
npm install nodemon --save-dev
npm run dev
```

**View logs:**
```bash
# Server logs to console
# For production, implement logging to file or CloudWatch
```

## Production Deployment

**VM-Based:**
1. Use `pm2` or systemd to run as service
2. Set up Nginx reverse proxy
3. Enable HTTPS with Let's Encrypt
4. Configure firewall rules

**Serverless:**
1. Deploy Lambda functions
2. Configure API Gateway with custom domain
3. Enable CloudWatch logging
4. Set up API usage plans and throttling

## Security Best Practices

- ✅ API key authentication
- ✅ Input validation on all endpoints
- ✅ SQL injection prevention (parameterized queries)
- ✅ CORS configuration
- ✅ Environment variables for secrets
- ⚠️ For production: Add rate limiting, HTTPS only, more robust auth

## Notes

- Lambda functions include `.express()` wrapper for local testing
- Database connection pooling enabled for performance
- All database queries use prepared statements
- CORS is configured to allow all origins (restrict in production)
