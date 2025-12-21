# AWS CLI Deployment Commands - Serverless Expense Tracker
# Copy and paste these commands step by step

# ============================================================================
# STEP 1: Configuration
# ============================================================================
# Set your project name and region
export PROJECT_NAME="myexpense"  # Change this to something unique
export AWS_REGION="us-east-1"    # Or your preferred region
export S3_BUCKET="${PROJECT_NAME}-frontend-$(date +%s)"

# Get your AWS Account ID
export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

echo "Project: $PROJECT_NAME"
echo "Region: $AWS_REGION"
echo "Account: $AWS_ACCOUNT_ID"

# ============================================================================
# STEP 2: Create RDS Database (MANUAL - Use AWS Console)
# ============================================================================
# Go to: https://console.aws.amazon.com/rds
# Click "Create database"
# Settings:
#   - Engine: MySQL 8.0
#   - Template: Free tier
#   - Instance: db.t2.micro
#   - DB name: ${PROJECT_NAME}-db
#   - Master username: admin
#   - Master password: YourSecurePassword123!
#   - Public access: Yes
#   - VPC security group: Create new (allow 3306)
# 
# After creation (5-10 mins), note the endpoint URL

# Set your RDS endpoint and password
export RDS_ENDPOINT="your-db.region.rds.amazonaws.com"  # Update this
export RDS_PASSWORD="YourSecurePassword123!"             # Update this

# Import database schema
mysql -h $RDS_ENDPOINT -u admin -p$RDS_PASSWORD < database/schema.sql
mysql -h $RDS_ENDPOINT -u admin -p$RDS_PASSWORD < database/seed.sql

# ============================================================================
# STEP 3: Package Lambda Functions
# ============================================================================
cd backend/lambda
npm install

# Create deployment directory
mkdir -p ../../deploy

# Package each function
zip -q -r ../../deploy/createExpense.zip createExpense.js ../config/ node_modules/
zip -q -r ../../deploy/getExpenses.zip getExpenses.js ../config/ node_modules/
zip -q -r ../../deploy/updateExpense.zip updateExpense.js ../config/ node_modules/
zip -q -r ../../deploy/deleteExpense.zip deleteExpense.js ../config/ node_modules/

cd ../..

echo "✓ Lambda packages created"

# ============================================================================
# STEP 4: Create IAM Role for Lambda
# ============================================================================
# Create trust policy
cat > /tmp/lambda-trust-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {"Service": "lambda.amazonaws.com"},
    "Action": "sts:AssumeRole"
  }]
}
EOF

# Create role
aws iam create-role \
    --role-name ${PROJECT_NAME}-lambda-role \
    --assume-role-policy-document file:///tmp/lambda-trust-policy.json \
    2>/dev/null || echo "Role already exists"

# Attach basic execution policy
aws iam attach-role-policy \
    --role-name ${PROJECT_NAME}-lambda-role \
    --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole

export LAMBDA_ROLE_ARN="arn:aws:iam::${AWS_ACCOUNT_ID}:role/${PROJECT_NAME}-lambda-role"

echo "✓ IAM role created: $LAMBDA_ROLE_ARN"
echo "Waiting 10 seconds for role propagation..."
sleep 10

# ============================================================================
# STEP 5: Create Lambda Functions
# ============================================================================
# Function 1: createExpense
aws lambda create-function \
    --function-name ${PROJECT_NAME}-createExpense \
    --runtime nodejs18.x \
    --role $LAMBDA_ROLE_ARN \
    --handler createExpense.handler \
    --zip-file fileb://deploy/createExpense.zip \
    --timeout 30 \
    --memory-size 256 \
    --environment Variables="{DB_HOST=${RDS_ENDPOINT},DB_USER=admin,DB_PASSWORD=${RDS_PASSWORD},DB_NAME=expense_tracker}" \
    --region $AWS_REGION

# Function 2: getExpenses
aws lambda create-function \
    --function-name ${PROJECT_NAME}-getExpenses \
    --runtime nodejs18.x \
    --role $LAMBDA_ROLE_ARN \
    --handler getExpenses.handler \
    --zip-file fileb://deploy/getExpenses.zip \
    --timeout 30 \
    --memory-size 256 \
    --environment Variables="{DB_HOST=${RDS_ENDPOINT},DB_USER=admin,DB_PASSWORD=${RDS_PASSWORD},DB_NAME=expense_tracker}" \
    --region $AWS_REGION

# Function 3: updateExpense
aws lambda create-function \
    --function-name ${PROJECT_NAME}-updateExpense \
    --runtime nodejs18.x \
    --role $LAMBDA_ROLE_ARN \
    --handler updateExpense.handler \
    --zip-file fileb://deploy/updateExpense.zip \
    --timeout 30 \
    --memory-size 256 \
    --environment Variables="{DB_HOST=${RDS_ENDPOINT},DB_USER=admin,DB_PASSWORD=${RDS_PASSWORD},DB_NAME=expense_tracker}" \
    --region $AWS_REGION

# Function 4: deleteExpense
aws lambda create-function \
    --function-name ${PROJECT_NAME}-deleteExpense \
    --runtime nodejs18.x \
    --role $LAMBDA_ROLE_ARN \
    --handler deleteExpense.handler \
    --zip-file fileb://deploy/deleteExpense.zip \
    --timeout 30 \
    --memory-size 256 \
    --environment Variables="{DB_HOST=${RDS_ENDPOINT},DB_USER=admin,DB_PASSWORD=${RDS_PASSWORD},DB_NAME=expense_tracker}" \
    --region $AWS_REGION

echo "✓ Lambda functions created"

# ============================================================================
# STEP 6: Create API Gateway (Use AWS Console - Easier!)
# ============================================================================
# Go to: https://console.aws.amazon.com/apigateway
# 
# 1. Click "Create API" → REST API → Build
# 2. API name: ${PROJECT_NAME}-api
# 3. Create resources:
#    - Create resource: /expenses
#    - Under /expenses, create resource: /{id}
# 
# 4. Create methods:
#    - /expenses → POST → Lambda: ${PROJECT_NAME}-createExpense
#    - /expenses → GET → Lambda: ${PROJECT_NAME}-getExpenses
#    - /expenses/{id} → PUT → Lambda: ${PROJECT_NAME}-updateExpense
#    - /expenses/{id} → DELETE → Lambda: ${PROJECT_NAME}-deleteExpense
# 
# 5. Enable CORS:
#    - Select each method → Actions → Enable CORS → Yes
# 
# 6. Deploy API:
#    - Actions → Deploy API
#    - Stage: prod
#    - Note the Invoke URL
# 
# 7. Create API Key:
#    - API Keys → Create API Key
#    - Name: ${PROJECT_NAME}-key
#    - Copy the API Key value
# 
# 8. Create Usage Plan:
#    - Usage Plans → Create
#    - Add API stage: ${PROJECT_NAME}-api / prod
#    - Add API Key
# 
# Save these values:
export API_URL="https://YOUR-API-ID.execute-api.${AWS_REGION}.amazonaws.com/prod"
export API_KEY="YOUR-API-KEY-HERE"

# ============================================================================
# STEP 7: Deploy Frontend to S3
# ============================================================================
# Create S3 bucket
aws s3 mb s3://$S3_BUCKET --region $AWS_REGION

# Update frontend configuration
cat > frontend/js/config-temp.js <<EOF
const CONFIG = {
    API_URL: '${API_URL}',
    API_KEY: '${API_KEY}'
};
EOF

# Backup original and update
cp frontend/js/app.js frontend/js/app.js.backup
sed -i "s|API_URL: .*|API_URL: '${API_URL}',|" frontend/js/app.js
sed -i "s|API_KEY: .*|API_KEY: '${API_KEY}'|" frontend/js/app.js

# Upload to S3
aws s3 cp frontend/ s3://$S3_BUCKET/ --recursive

# Enable static website hosting
aws s3 website s3://$S3_BUCKET/ \
    --index-document index.html \
    --error-document index.html

# Make bucket public
cat > /tmp/bucket-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [{
    "Sid": "PublicReadGetObject",
    "Effect": "Allow",
    "Principal": "*",
    "Action": "s3:GetObject",
    "Resource": "arn:aws:s3:::${S3_BUCKET}/*"
  }]
}
EOF

aws s3api put-bucket-policy \
    --bucket $S3_BUCKET \
    --policy file:///tmp/bucket-policy.json

# Get website URL
export WEBSITE_URL="http://${S3_BUCKET}.s3-website-${AWS_REGION}.amazonaws.com"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎉 DEPLOYMENT COMPLETE!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "🌐 Frontend: $WEBSITE_URL"
echo "🔌 API: $API_URL"
echo "🔑 API Key: $API_KEY"
echo "💾 Database: $RDS_ENDPOINT"
echo ""
echo "Open the frontend URL in your browser!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Store deployment info
cat > deployment-info.txt <<EOF
Expense Tracker - Deployment Info
==================================

Deployed: $(date)
Region: $AWS_REGION

URLs:
- Frontend: $WEBSITE_URL
- API: $API_URL

Credentials:
- API Key: $API_KEY
- RDS Endpoint: $RDS_ENDPOINT
- RDS User: admin
- RDS Password: $RDS_PASSWORD

AWS Resources:
- S3 Bucket: $S3_BUCKET
- Lambda Functions: 
  * ${PROJECT_NAME}-createExpense
  * ${PROJECT_NAME}-getExpenses
  * ${PROJECT_NAME}-updateExpense
  * ${PROJECT_NAME}-deleteExpense
- IAM Role: ${PROJECT_NAME}-lambda-role

Monthly Cost: \$0 (Free Tier)
EOF

echo "✓ Deployment info saved to deployment-info.txt"
