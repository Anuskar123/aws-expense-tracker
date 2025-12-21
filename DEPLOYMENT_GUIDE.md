# Quick Deployment Guide - Serverless Approach

This guide will help you deploy the Expense Tracker using AWS CLI in under 2 hours.

## Prerequisites ✅

- [x] AWS Account (Free Tier)
- [x] AWS CLI installed and configured
- [x] Node.js 18+ installed
- [x] MySQL client (for database import)

## Deployment Options

### Option 1: Automated Script 🚀 (Recommended)

We've created an automated deployment script that handles most of the setup.

```bash
cd /home/lufffy/Downloads/aws-project/expense-tracker
./deploy-serverless.sh
```

**The script will:**
1. ✅ Guide you through RDS database creation
2. ✅ Package and deploy all 4 Lambda functions
3. ✅ Create and configure API Gateway
4. ✅ Generate API Key for authentication
5. ✅ Deploy frontend to S3
6. ✅ Provide you with all URLs and keys

**Time:** ~30-45 minutes (mostly waiting for AWS resources)

### Option 2: Manual Step-by-Step

Follow the detailed guide in [`documentation/TECHNICAL_DOCUMENTATION.md`](documentation/TECHNICAL_DOCUMENTATION.md) Section 8.

## Quick Start

### 1. Configure AWS CLI

```bash
aws configure
# Enter your AWS Access Key ID
# Enter your AWS Secret Access Key
# Enter region: us-east-1 (or your preferred region)
# Enter output format: json
```

### 2. Run Deployment Script

```bash
./deploy-serverless.sh
```

### 3. Follow the prompts

The script will guide you through:
- Entering a unique project name
- Creating RDS database
- Importing database schema
- Deploying Lambda functions
- Setting up API Gateway
- Uploading frontend to S3

### 4. Access Your Application

After deployment completes, you'll receive:
- **Frontend URL**: http://your-bucket.s3-website-region.amazonaws.com
- **API Endpoint**: https://xxxxx.execute-api.region.amazonaws.com/prod
- **API Key**: (saved to deployment-info.txt)

## Manual Deployment (Step-by-Step)

If you prefer manual control, here's the quick version:

### A. Create RDS Database

```bash
# Via AWS Console:
# 1. Go to RDS → Create database
# 2. MySQL 8.0, db.t2.micro (Free Tier)
# 3. Set master password
# 4. Enable public access (for setup)
# 5. Wait ~5 minutes

# Import schema:
mysql -h your-endpoint.rds.amazonaws.com -u admin -p < database/schema.sql
mysql -h your-endpoint.rds.amazonaws.com -u admin -p < database/seed.sql
```

### B. Deploy Lambda Functions

```bash
cd backend/lambda
npm install

# Package functions
zip -r ../../createExpense.zip createExpense.js ../config/ node_modules/
zip -r ../../getExpenses.zip getExpenses.js ../config/ node_modules/
zip -r ../../updateExpense.zip updateExpense.js ../config/ node_modules/
zip -r ../../deleteExpense.zip deleteExpense.js ../config/ node_modules/

# Create functions via AWS Console or CLI
aws lambda create-function \
  --function-name expense-createExpense \
  --runtime nodejs18.x \
  --role arn:aws:iam::ACCOUNT_ID:role/lambda-role \
  --handler createExpense.handler \
  --zip-file fileb://createExpense.zip \
  --environment Variables="{DB_HOST=your-rds-endpoint,DB_USER=admin,DB_PASSWORD=yourpassword,DB_NAME=expense_tracker}"

# Repeat for other 3 functions
```

### C. Create API Gateway

```bash
# Via AWS Console (easier):
# 1. Go to API Gateway → Create REST API
# 2. Create resources: /expenses and /expenses/{id}
# 3. Create methods: POST, GET, PUT, DELETE
# 4. Link to Lambda functions
# 5. Enable CORS
# 6. Create API Key and Usage Plan
# 7. Deploy to prod stage
```

### D. Deploy Frontend

```bash
# Create S3 bucket
aws s3 mb s3://your-unique-bucket-name

# Update frontend config
# Edit frontend/js/app.js:
# - API_URL: your API Gateway URL
# - API_KEY: your API key

# Upload files
aws s3 cp frontend/ s3://your-unique-bucket-name/ --recursive

# Enable static hosting
aws s3 website s3://your-unique-bucket-name/ --index-document index.html

# Make public
aws s3api put-bucket-policy --bucket your-unique-bucket-name --policy file://bucket-policy.json
```

## Testing Your Deployment

### 1. Test API Directly

```bash
# Get expenses
curl -X GET https://your-api-id.execute-api.region.amazonaws.com/prod/expenses \
  -H "x-api-key: your-api-key"

# Create expense
curl -X POST https://your-api-id.execute-api.region.amazonaws.com/prod/expenses \
  -H "x-api-key: your-api-key" \
  -H "Content-Type: application/json" \
  -d '{
    "amount": 500,
    "category": "Food",
    "description": "Test expense",
    "expense_date": "2025-12-21"
  }'
```

### 2. Test Frontend

1. Open the S3 website URL in browser
2. Add a new expense
3. View the expense in the list
4. Edit an expense
5. Delete an expense
6. Try category filtering

## Troubleshooting

### Common Issues

| Problem | Solution |
|---------|----------|
| **Lambda timeout** | Increase timeout in Lambda configuration (max 900s) |
| **Database connection failed** | Check RDS security group allows Lambda IPs |
| **CORS errors** | Enable CORS in API Gateway for all methods |
| **API returns 403** | Verify API key is correct in frontend config |
| **Frontend not loading** | Check S3 bucket policy allows public read |

### Check Logs

```bash
# Lambda logs
aws logs tail /aws/lambda/expense-createExpense --follow

# API Gateway logs (if enabled)
aws logs tail /aws/apigateway/your-api-id --follow
```

## Cost Monitoring

Even though it's free tier, monitor your usage:

```bash
# Check current month's estimated charges
aws ce get-cost-and-usage \
  --time-period Start=2025-12-01,End=2025-12-31 \
  --granularity MONTHLY \
  --metrics UnblendedCost
```

## Cleanup (Optional)

To delete all resources and avoid any charges:

```bash
# Delete S3 bucket
aws s3 rb s3://your-bucket-name --force

# Delete API Gateway
aws apigateway delete-rest-api --rest-api-id your-api-id

# Delete Lambda functions
aws lambda delete-function --function-name expense-createExpense
# ... repeat for other functions

# Delete RDS database (via Console - easier)
# Go to RDS → Select instance → Actions → Delete
```

## Next Steps

Once deployed:

1. ✅ Test all CRUD operations
2. ✅ Share the URL with friends/professors
3. ✅ Take screenshots for your report
4. ✅ (Optional) Add custom domain with Route53
5. ✅ (Optional) Enable CloudFront for HTTPS and better performance

## Support

If you encounter issues:
- Check [`documentation/TECHNICAL_DOCUMENTATION.md`](documentation/TECHNICAL_DOCUMENTATION.md)
- Review AWS CloudWatch logs
- Verify all environment variables are set
- Check security group rules

## Resources

- **Main README**: [`README.md`](README.md)
- **Technical Docs**: [`documentation/TECHNICAL_DOCUMENTATION.md`](documentation/TECHNICAL_DOCUMENTATION.md)
- **Backend README**: [`backend/README.md`](backend/README.md)
- **Frontend README**: [`frontend/README.md`](frontend/README.md)

---

**Time to Deploy:** 30-45 minutes (automated) or 1-2 hours (manual)  
**Cost:** $0/month (AWS Free Tier)  
**Difficulty:** ⭐⭐⭐ (Intermediate)

Happy deploying! 🚀
