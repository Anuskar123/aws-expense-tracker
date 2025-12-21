#!/bin/bash

###############################################################################
# AWS Serverless Deployment Script for Expense Tracker
# This script automates the deployment of the serverless architecture
###############################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}"
echo "╔════════════════════════════════════════════════════════════╗"
echo "║   Expense Tracker - Serverless Deployment Script          ║"
echo "║   AWS Free Tier Compatible                                 ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Configuration
read -p "Enter a unique name for your project (e.g., yourname-expense-tracker): " PROJECT_NAME
read -p "Enter AWS region (default: us-east-1): " AWS_REGION
AWS_REGION=${AWS_REGION:-us-east-1}

S3_BUCKET="${PROJECT_NAME}-frontend"
API_NAME="${PROJECT_NAME}-api"

echo -e "\n${YELLOW}Configuration:${NC}"
echo "  Project Name: $PROJECT_NAME"
echo "  AWS Region: $AWS_REGION"
echo "  S3 Bucket: $S3_BUCKET"

read -p $'\nContinue with deployment? (y/n): ' CONFIRM
if [ "$CONFIRM" != "y" ]; then
    echo "Deployment cancelled."
    exit 0
fi

###############################################################################
# Step 1: Create and Configure RDS MySQL Database
###############################################################################
echo -e "\n${BLUE}[1/6] Creating RDS MySQL Database...${NC}"
echo "⚠️  This step requires manual configuration via AWS Console"
echo ""
echo "Please do the following:"
echo "1. Go to AWS RDS Console: https://console.aws.amazon.com/rds"
echo "2. Click 'Create database'"
echo "3. Configuration:"
echo "   - Engine: MySQL 8.0"
echo "   - Template: Free tier"
echo "   - DB instance: db.t2.micro"
echo "   - DB instance identifier: ${PROJECT_NAME}-db"
echo "   - Master username: admin"
echo "   - Master password: (create a secure password)"
echo "   - Public access: Yes (for setup only)"
echo "   - Create new security group: ${PROJECT_NAME}-db-sg"
echo "4. Click 'Create database'"
echo "5. Wait ~5 minutes for creation"
echo ""
read -p "Press Enter once RDS instance is created..."
read -p "Enter RDS endpoint (e.g., xxx.rds.amazonaws.com): " RDS_ENDPOINT
read -sp "Enter RDS master password: " RDS_PASSWORD
echo ""

# Import database schema
echo -e "\n${YELLOW}Importing database schema...${NC}"
echo "Run these commands on your local machine:"
echo ""
echo "mysql -h $RDS_ENDPOINT -u admin -p < database/schema.sql"
echo "mysql -h $RDS_ENDPOINT -u admin -p < database/seed.sql"
echo ""
read -p "Press Enter once schema is imported..."

###############################################################################
# Step 2: Package and Deploy Lambda Functions
###############################################################################
echo -e "\n${BLUE}[2/6] Packaging Lambda Functions...${NC}"

cd backend/lambda
npm install

# Create deployment packages
echo "Creating ZIP files..."
mkdir -p ../../deploy
zip -q -r ../../deploy/createExpense.zip createExpense.js ../config/ node_modules/
zip -q -r ../../deploy/getExpenses.zip getExpenses.js ../config/ node_modules/
zip -q -r ../../deploy/updateExpense.zip updateExpense.js ../config/ node_modules/
zip -q -r ../../deploy/deleteExpense.zip deleteExpense.js ../config/ node_modules/

cd ../..

echo -e "${GREEN}✓ Lambda packages created${NC}"

# Create Lambda execution role
echo -e "\n${YELLOW}Creating Lambda execution role...${NC}"

TRUST_POLICY='{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {"Service": "lambda.amazonaws.com"},
    "Action": "sts:AssumeRole"
  }]
}'

ROLE_ARN=$(aws iam create-role \
    --role-name ${PROJECT_NAME}-lambda-role \
    --assume-role-policy-document "$TRUST_POLICY" \
    --query 'Role.Arn' \
    --output text 2>/dev/null || \
    aws iam get-role --role-name ${PROJECT_NAME}-lambda-role --query 'Role.Arn' --output text)

aws iam attach-role-policy \
    --role-name ${PROJECT_NAME}-lambda-role \
    --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole

echo -e "${GREEN}✓ IAM role created: $ROLE_ARN${NC}"

# Wait for role to propagate
echo "Waiting for IAM role to propagate..."
sleep 10

# Create Lambda functions
echo -e "\n${YELLOW}Creating Lambda functions...${NC}"

LAMBDA_FUNCTIONS=("createExpense" "getExpenses" "updateExpense" "deleteExpense")

for FUNC in "${LAMBDA_FUNCTIONS[@]}"; do
    echo "Creating function: $FUNC"
    
    aws lambda create-function \
        --function-name ${PROJECT_NAME}-${FUNC} \
        --runtime nodejs18.x \
        --role $ROLE_ARN \
        --handler ${FUNC}.handler \
        --zip-file fileb://deploy/${FUNC}.zip \
        --timeout 30 \
        --memory-size 256 \
        --environment Variables="{DB_HOST=$RDS_ENDPOINT,DB_USER=admin,DB_PASSWORD=$RDS_PASSWORD,DB_NAME=expense_tracker}" \
        --region $AWS_REGION \
        2>/dev/null || \
    aws lambda update-function-code \
        --function-name ${PROJECT_NAME}-${FUNC} \
        --zip-file fileb://deploy/${FUNC}.zip \
        --region $AWS_REGION
done

echo -e "${GREEN}✓ Lambda functions deployed${NC}"

###############################################################################
# Step 3: Create API Gateway
###############################################################################
echo -e "\n${BLUE}[3/6] Creating API Gateway...${NC}"

# Create REST API
API_ID=$(aws apigateway create-rest-api \
    --name $API_NAME \
    --region $AWS_REGION \
    --query 'id' \
    --output text)

echo "API ID: $API_ID"

# Get root resource
ROOT_ID=$(aws apigateway get-resources \
    --rest-api-id $API_ID \
    --region $AWS_REGION \
    --query 'items[0].id' \
    --output text)

# Create /expenses resource
EXPENSES_ID=$(aws apigateway create-resource \
    --rest-api-id $API_ID \
    --parent-id $ROOT_ID \
    --path-part expenses \
    --region $AWS_REGION \
    --query 'id' \
    --output text)

# Create /expenses/{id} resource
EXPENSE_ID_RESOURCE=$(aws apigateway create-resource \
    --rest-api-id $API_ID \
    --parent-id $EXPENSES_ID \
    --path-part '{id}' \
    --region $AWS_REGION \
    --query 'id' \
    --output text)

# Get AWS Account ID
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# Create methods and integrations
echo "Setting up API methods..."

# POST /expenses -> createExpense
aws apigateway put-method \
    --rest-api-id $API_ID \
    --resource-id $EXPENSES_ID \
    --http-method POST \
    --authorization-type NONE \
    --api-key-required \
    --region $AWS_REGION

aws apigateway put-integration \
    --rest-api-id $API_ID \
    --resource-id $EXPENSES_ID \
    --http-method POST \
    --type AWS_PROXY \
    --integration-http-method POST \
    --uri arn:aws:apigateway:${AWS_REGION}:lambda:path/2015-03-31/functions/arn:aws:lambda:${AWS_REGION}:${AWS_ACCOUNT_ID}:function:${PROJECT_NAME}-createExpense/invocations \
    --region $AWS_REGION

# GET /expenses -> getExpenses
aws apigateway put-method \
    --rest-api-id $API_ID \
    --resource-id $EXPENSES_ID \
    --http-method GET \
    --authorization-type NONE \
    --api-key-required \
    --region $AWS_REGION

aws apigateway put-integration \
    --rest-api-id $API_ID \
    --resource-id $EXPENSES_ID \
    --http-method GET \
    --type AWS_PROXY \
    --integration-http-method POST \
    --uri arn:aws:apigateway:${AWS_REGION}:lambda:path/2015-03-31/functions/arn:aws:lambda:${AWS_REGION}:${AWS_ACCOUNT_ID}:function:${PROJECT_NAME}-getExpenses/invocations \
    --region $AWS_REGION

# PUT /expenses/{id} -> updateExpense
aws apigateway put-method \
    --rest-api-id $API_ID \
    --resource-id $EXPENSE_ID_RESOURCE \
    --http-method PUT \
    --authorization-type NONE \
    --api-key-required \
    --region $AWS_REGION

aws apigateway put-integration \
    --rest-api-id $API_ID \
    --resource-id $EXPENSE_ID_RESOURCE \
    --http-method PUT \
    --type AWS_PROXY \
    --integration-http-method POST \
    --uri arn:aws:apigateway:${AWS_REGION}:lambda:path/2015-03-31/functions/arn:aws:lambda:${AWS_REGION}:${AWS_ACCOUNT_ID}:function:${PROJECT_NAME}-updateExpense/invocations \
    --region $AWS_REGION

# DELETE /expenses/{id} -> deleteExpense
aws apigateway put-method \
    --rest-api-id $API_ID \
    --resource-id $EXPENSE_ID_RESOURCE \
    --http-method DELETE \
    --authorization-type NONE \
    --api-key-required \
    --region $AWS_REGION

aws apigateway put-integration \
    --rest-api-id $API_ID \
    --resource-id $EXPENSE_ID_RESOURCE \
    --http-method DELETE \
    --type AWS_PROXY \
    --integration-http-method POST \
    --uri arn:aws:apigateway:${AWS_REGION}:lambda:path/2015-03-31/functions/arn:aws:lambda:${AWS_REGION}:${AWS_ACCOUNT_ID}:function:${PROJECT_NAME}-deleteExpense/invocations \
    --region $AWS_REGION

# Grant API Gateway permission to invoke Lambda functions
for FUNC in "${LAMBDA_FUNCTIONS[@]}"; do
    aws lambda add-permission \
        --function-name ${PROJECT_NAME}-${FUNC} \
        --statement-id apigateway-invoke \
        --action lambda:InvokeFunction \
        --principal apigateway.amazonaws.com \
        --source-arn "arn:aws:execute-api:${AWS_REGION}:${AWS_ACCOUNT_ID}:${API_ID}/*/*" \
        --region $AWS_REGION 2>/dev/null || true
done

# Deploy API
aws apigateway create-deployment \
    --rest-api-id $API_ID \
    --stage-name prod \
    --region $AWS_REGION

API_URL="https://${API_ID}.execute-api.${AWS_REGION}.amazonaws.com/prod"

echo -e "${GREEN}✓ API Gateway created${NC}"
echo "API URL: $API_URL"

###############################################################################
# Step 4: Create API Key
###############################################################################
echo -e "\n${BLUE}[4/6] Creating API Key...${NC}"

API_KEY_ID=$(aws apigateway create-api-key \
    --name ${PROJECT_NAME}-key \
    --enabled \
    --region $AWS_REGION \
    --query 'id' \
    --output text)

USAGE_PLAN_ID=$(aws apigateway create-usage-plan \
    --name ${PROJECT_NAME}-plan \
    --api-stages apiId=$API_ID,stage=prod \
    --throttle rateLimit=100,burstLimit=200 \
    --quota limit=10000,period=MONTH \
    --region $AWS_REGION \
    --query 'id' \
    --output text)

aws apigateway create-usage-plan-key \
    --usage-plan-id $USAGE_PLAN_ID \
    --key-id $API_KEY_ID \
    --key-type API_KEY \
    --region $AWS_REGION

API_KEY=$(aws apigateway get-api-key \
    --api-key $API_KEY_ID \
    --include-value \
    --region $AWS_REGION \
    --query 'value' \
    --output text)

echo -e "${GREEN}✓ API Key created${NC}"

###############################################################################
# Step 5: Deploy Frontend to S3
###############################################################################
echo -e "\n${BLUE}[5/6] Deploying Frontend to S3...${NC}"

# Create S3 bucket
aws s3 mb s3://$S3_BUCKET --region $AWS_REGION 2>/dev/null || \
    echo "Bucket already exists"

# Update frontend with API URL
cp frontend/js/app.js frontend/js/app.js.bak
sed -i "s|API_URL: .*|API_URL: '${API_URL}',|" frontend/js/app.js
sed -i "s|API_KEY: .*|API_KEY: '${API_KEY}'|" frontend/js/app.js

# Upload frontend files
aws s3 cp frontend/ s3://$S3_BUCKET/ --recursive

# Restore original file
mv frontend/js/app.js.bak frontend/js/app.js

# Enable static website hosting
aws s3 website s3://$S3_BUCKET/ \
    --index-document index.html

# Make bucket public
BUCKET_POLICY='{
  "Version": "2012-10-17",
  "Statement": [{
    "Sid": "PublicReadGetObject",
    "Effect": "Allow",
    "Principal": "*",
    "Action": "s3:GetObject",
    "Resource": "arn:aws:s3:::'${S3_BUCKET}'/*"
  }]
}'

echo "$BUCKET_POLICY" > /tmp/bucket-policy.json
aws s3api put-bucket-policy \
    --bucket $S3_BUCKET \
    --policy file:///tmp/bucket-policy.json

WEBSITE_URL="http://${S3_BUCKET}.s3-website-${AWS_REGION}.amazonaws.com"

echo -e "${GREEN}✓ Frontend deployed to S3${NC}"
echo "Website URL: $WEBSITE_URL"

###############################################################################
# Step 6: Create CloudFront Distribution (Optional)
###############################################################################
echo -e "\n${BLUE}[6/6] CloudFront Distribution${NC}"
echo "⚠️  Creating CloudFront distribution (optional for better performance)"
read -p "Create CloudFront distribution? (y/n): " CREATE_CF

if [ "$CREATE_CF" == "y" ]; then
    echo "Note: This can be done via AWS Console for easier configuration"
    echo "Go to: https://console.aws.amazon.com/cloudfront"
    echo "Origin: $WEBSITE_URL"
fi

###############################################################################
# Deployment Complete
###############################################################################
echo -e "\n${GREEN}"
echo "╔════════════════════════════════════════════════════════════╗"
echo "║          🎉 DEPLOYMENT SUCCESSFUL! 🎉                      ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "\n${BLUE}📋 Deployment Summary:${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "🌐 Frontend URL:"
echo "   $WEBSITE_URL"
echo ""
echo "🔌 API Endpoint:"
echo "   $API_URL"
echo ""
echo "🔑 API Key:"
echo "   $API_KEY"
echo ""
echo "💾 Database:"
echo "   $RDS_ENDPOINT"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo -e "\n${YELLOW}Next Steps:${NC}"
echo "1. Open the frontend URL in your browser"
echo "2. Add some expenses to test the application"
echo "3. Try filtering by category"
echo "4. Test edit and delete functions"
echo ""
echo "💡 Tip: Bookmark your API key for future reference!"

# Save deployment info
cat > deployment-info.txt <<EOF
Expense Tracker - Serverless Deployment
========================================

Deployment Date: $(date)
AWS Region: $AWS_REGION

Frontend URL: $WEBSITE_URL
API Endpoint: $API_URL
API Key: $API_KEY
Database: $RDS_ENDPOINT

AWS Resources:
- S3 Bucket: $S3_BUCKET
- API Gateway: $API_ID
- Lambda Functions:
  * ${PROJECT_NAME}-createExpense
  * ${PROJECT_NAME}-getExpenses
  * ${PROJECT_NAME}-updateExpense
  * ${PROJECT_NAME}-deleteExpense
- RDS Instance: ${PROJECT_NAME}-db

Monthly Cost: \$0 (AWS Free Tier)

To delete all resources:
aws cloudformation delete-stack --stack-name $PROJECT_NAME --region $AWS_REGION

Or manually delete each resource via AWS Console.
EOF

echo -e "\n${GREEN}✓ Deployment info saved to deployment-info.txt${NC}"
echo ""
echo "Happy expense tracking! 💰"
