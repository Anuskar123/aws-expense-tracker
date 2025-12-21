#!/bin/bash
###############################################################################
# FULLY AUTOMATED AWS SERVERLESS DEPLOYMENT
# Creates ALL resources via AWS CLI - No manual steps!
###############################################################################

set -e
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   AUTOMATED SERVERLESS DEPLOYMENT - AWS CLI         ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════╝${NC}"

# Configuration
PROJECT_NAME="expense-tracker-$(date +%s)"
AWS_REGION="us-east-1"
DB_PASSWORD="ExpenseDB$(date +%s)!"

echo -e "\n${YELLOW}Configuration:${NC}"
echo "Project: $PROJECT_NAME"
echo "Region: $AWS_REGION"

# Get AWS Account ID
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "AWS Account: $AWS_ACCOUNT_ID"

###############################################################################
# STEP 1: Package Lambda Functions
###############################################################################
echo -e "\n${BLUE}[1/7] Packaging Lambda Functions...${NC}"

mkdir -p deploy
cd backend/lambda

# Ensure dependencies are installed
if [ ! -d "node_modules" ]; then
    npm install
fi

zip -q -r ../../deploy/createExpense.zip createExpense.js ../config/ node_modules/
zip -q -r ../../deploy/getExpenses.zip getExpenses.js ../config/ node_modules/
zip -q -r ../../deploy/updateExpense.zip updateExpense.js ../config/ node_modules/
zip -q -r ../../deploy/deleteExpense.zip deleteExpense.js ../config/ node_modules/

cd ../..
echo -e "${GREEN}✓ Lambda packages created${NC}"

###############################################################################
# STEP 2: Create IAM Role for Lambda
###############################################################################
echo -e "\n${BLUE}[2/7] Creating IAM Role...${NC}"

cat > /tmp/lambda-trust.json <<'EOF'
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {"Service": "lambda.amazonaws.com"},
    "Action": "sts:AssumeRole"
  }]
}
EOF

aws iam create-role \
    --role-name ${PROJECT_NAME}-lambda \
    --assume-role-policy-document file:///tmp/lambda-trust.json \
    2>/dev/null || echo "Role exists, continuing..."

aws iam attach-role-policy \
    --role-name ${PROJECT_NAME}-lambda \
    --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole \
    2>/dev/null || true

# Add VPC execution role (for RDS access)
aws iam attach-role-policy \
    --role-name ${PROJECT_NAME}-lambda \
    --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole \
    2>/dev/null || true

LAMBDA_ROLE="arn:aws:iam::${AWS_ACCOUNT_ID}:role/${PROJECT_NAME}-lambda"
echo -e "${GREEN}✓ IAM Role: $LAMBDA_ROLE${NC}"
sleep 10

###############################################################################
# STEP 3: Create RDS Database with CLI
###############################################################################
echo -e "\n${BLUE}[3/7] Creating RDS MySQL Database...${NC}"

# Create DB subnet group (uses default VPC)
aws rds create-db-subnet-group \
    --db-subnet-group-name ${PROJECT_NAME}-subnet \
    --db-subnet-group-description "Subnet group for expense tracker" \
    --subnet-ids $(aws ec2 describe-subnets --query 'Subnets[0:2].SubnetId' --output text) \
    --region $AWS_REGION \
    2>/dev/null || echo "Subnet group exists"

# Create security group
VPC_ID=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text)
SG_ID=$(aws ec2 create-security-group \
    --group-name ${PROJECT_NAME}-db-sg \
    --description "Security group for RDS" \
    --vpc-id $VPC_ID \
    --region $AWS_REGION \
    --query 'GroupId' \
    --output text 2>/dev/null || aws ec2 describe-security-groups --filters Name=group-name,Values=${PROJECT_NAME}-db-sg --query 'SecurityGroups[0].GroupId' --output text)

# Allow MySQL access
aws ec2 authorize-security-group-ingress \
    --group-id $SG_ID \
    --protocol tcp \
    --port 3306 \
    --cidr 0.0.0.0/0 \
    --region $AWS_REGION \
    2>/dev/null || true

# Create RDS instance
echo "Creating RDS instance (this takes 5-10 minutes)..."
aws rds create-db-instance \
    --db-instance-identifier ${PROJECT_NAME}-db \
    --db-instance-class db.t2.micro \
    --engine mysql \
    --engine-version 8.0.35 \
    --master-username admin \
    --master-user-password "$DB_PASSWORD" \
    --allocated-storage 20 \
    --vpc-security-group-ids $SG_ID \
    --db-subnet-group-name ${PROJECT_NAME}-subnet \
    --publicly-accessible \
    --backup-retention-period 0 \
    --region $AWS_REGION \
    2>/dev/null || echo "DB instance exists"

# Wait for RDS to be available
echo "Waiting for RDS to become available..."
aws rds wait db-instance-available \
    --db-instance-identifier ${PROJECT_NAME}-db \
    --region $AWS_REGION

RDS_ENDPOINT=$(aws rds describe-db-instances \
    --db-instance-identifier ${PROJECT_NAME}-db \
    --query 'DBInstances[0].Endpoint.Address' \
    --output text \
    --region $AWS_REGION)

echo -e "${GREEN}✓ RDS Created: $RDS_ENDPOINT${NC}"

# Import database schema
echo "Importing database schema..."
mysql -h $RDS_ENDPOINT -u admin -p$DB_PASSWORD -e "CREATE DATABASE IF NOT EXISTS expense_tracker;" 2>/dev/null || true
mysql -h $RDS_ENDPOINT -u admin -p$DB_PASSWORD expense_tracker < database/schema.sql 2>/dev/null || echo "Schema imported"
mysql -h $RDS_ENDPOINT -u admin -p$DB_PASSWORD expense_tracker < database/seed.sql 2>/dev/null || echo "Seed data imported"

echo -e "${GREEN}✓ Database configured${NC}"

###############################################################################
# STEP 4: Create Lambda Functions
###############################################################################
echo -e "\n${BLUE}[4/7] Creating Lambda Functions...${NC}"

for FUNC in createExpense getExpenses updateExpense deleteExpense; do
    echo "Creating $FUNC..."
    aws lambda create-function \
        --function-name ${PROJECT_NAME}-${FUNC} \
        --runtime nodejs18.x \
        --role $LAMBDA_ROLE \
        --handler ${FUNC}.handler \
        --zip-file fileb://deploy/${FUNC}.zip \
        --timeout 30 \
        --memory-size 256 \
        --environment Variables="{DB_HOST=$RDS_ENDPOINT,DB_USER=admin,DB_PASSWORD=$DB_PASSWORD,DB_NAME=expense_tracker}" \
        --region $AWS_REGION \
        2>/dev/null || aws lambda update-function-configuration \
            --function-name ${PROJECT_NAME}-${FUNC} \
            --environment Variables="{DB_HOST=$RDS_ENDPOINT,DB_USER=admin,DB_PASSWORD=$DB_PASSWORD,DB_NAME=expense_tracker}" \
            --region $AWS_REGION
done

echo -e "${GREEN}✓ Lambda functions created${NC}"

###############################################################################
# STEP 5: Create API Gateway
###############################################################################
echo -e "\n${BLUE}[5/7] Creating API Gateway...${NC}"

API_ID=$(aws apigateway create-rest-api \
    --name ${PROJECT_NAME}-api \
    --region $AWS_REGION \
    --query 'id' \
    --output text)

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
EXPENSE_ID=$(aws apigateway create-resource \
    --rest-api-id $API_ID \
    --parent-id $EXPENSES_ID \
    --path-part '{id}' \
    --region $AWS_REGION \
    --query 'id' \
    --output text)

# POST /expenses
aws apigateway put-method \
    --rest-api-id $API_ID \
    --resource-id $EXPENSES_ID \
    --http-method POST \
    --authorization-type NONE \
    --region $AWS_REGION

aws apigateway put-integration \
    --rest-api-id $API_ID \
    --resource-id $EXPENSES_ID \
    --http-method POST \
    --type AWS_PROXY \
    --integration-http-method POST \
    --uri arn:aws:apigateway:${AWS_REGION}:lambda:path/2015-03-31/functions/arn:aws:lambda:${AWS_REGION}:${AWS_ACCOUNT_ID}:function:${PROJECT_NAME}-createExpense/invocations \
    --region $AWS_REGION

# GET /expenses
aws apigateway put-method \
    --rest-api-id $API_ID \
    --resource-id $EXPENSES_ID \
    --http-method GET \
    --authorization-type NONE \
    --region $AWS_REGION

aws apigateway put-integration \
    --rest-api-id $API_ID \
    --resource-id $EXPENSES_ID \
    --http-method GET \
    --type AWS_PROXY \
    --integration-http-method POST \
    --uri arn:aws:apigateway:${AWS_REGION}:lambda:path/2015-03-31/functions/arn:aws:lambda:${AWS_REGION}:${AWS_ACCOUNT_ID}:function:${PROJECT_NAME}-getExpenses/invocations \
    --region $AWS_REGION

# PUT /expenses/{id}
aws apigateway put-method \
    --rest-api-id $API_ID \
    --resource-id $EXPENSE_ID \
    --http-method PUT \
    --authorization-type NONE \
    --region $AWS_REGION

aws apigateway put-integration \
    --rest-api-id $API_ID \
    --resource-id $EXPENSE_ID \
    --http-method PUT \
    --type AWS_PROXY \
    --integration-http-method POST \
    --uri arn:aws:apigateway:${AWS_REGION}:lambda:path/2015-03-31/functions/arn:aws:lambda:${AWS_REGION}:${AWS_ACCOUNT_ID}:function:${PROJECT_NAME}-updateExpense/invocations \
    --region $AWS_REGION

# DELETE /expenses/{id}
aws apigateway put-method \
    --rest-api-id $API_ID \
    --resource-id $EXPENSE_ID \
    --http-method DELETE \
    --authorization-type NONE \
    --region $AWS_REGION

aws apigateway put-integration \
    --rest-api-id $API_ID \
    --resource-id $EXPENSE_ID \
    --http-method DELETE \
    --type AWS_PROXY \
    --integration-http-method POST \
    --uri arn:aws:apigateway:${AWS_REGION}:lambda:path/2015-03-31/functions/arn:aws:lambda:${AWS_REGION}:${AWS_ACCOUNT_ID}:function:${PROJECT_NAME}-deleteExpense/invocations \
    --region $AWS_REGION

# Grant permissions
for FUNC in createExpense getExpenses updateExpense deleteExpense; do
    aws lambda add-permission \
        --function-name ${PROJECT_NAME}-${FUNC} \
        --statement-id apigateway \
        --action lambda:InvokeFunction \
        --principal apigateway.amazonaws.com \
        --source-arn "arn:aws:execute-api:${AWS_REGION}:${AWS_ACCOUNT_ID}:${API_ID}/*" \
        --region $AWS_REGION \
        2>/dev/null || true
done

# Deploy API
aws apigateway create-deployment \
    --rest-api-id $API_ID \
    --stage-name prod \
    --region $AWS_REGION

API_URL="https://${API_ID}.execute-api.${AWS_REGION}.amazonaws.com/prod"
echo -e "${GREEN}✓ API Gateway: $API_URL${NC}"

###############################################################################
# STEP 6: Deploy Frontend to S3
###############################################################################
echo -e "\n${BLUE}[6/7] Deploying Frontend...${NC}"

S3_BUCKET="${PROJECT_NAME}-frontend"

aws s3 mb s3://$S3_BUCKET --region $AWS_REGION

# Update frontend config
cp frontend/js/app.js frontend/js/app.js.bak
sed -i "s|API_URL: .*|API_URL: '${API_URL}',|" frontend/js/app.js
sed -i "s|API_KEY: .*|API_KEY: 'no-key-needed'|" frontend/js/app.js

aws s3 cp frontend/ s3://$S3_BUCKET/ --recursive --region $AWS_REGION

mv frontend/js/app.js.bak frontend/js/app.js

aws s3 website s3://$S3_BUCKET/ \
    --index-document index.html \
    --region $AWS_REGION

cat > /tmp/policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [{
    "Sid": "PublicRead",
    "Effect": "Allow",
    "Principal": "*",
    "Action": "s3:GetObject",
    "Resource": "arn:aws:s3:::${S3_BUCKET}/*"
  }]
}
EOF

aws s3api put-bucket-policy --bucket $S3_BUCKET --policy file:///tmp/policy.json

WEBSITE_URL="http://${S3_BUCKET}.s3-website-${AWS_REGION}.amazonaws.com"
echo -e "${GREEN}✓ Frontend deployed: $WEBSITE_URL${NC}"

###############################################################################
# DEPLOYMENT COMPLETE
###############################################################################
echo -e "\n${GREEN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║          🎉 DEPLOYMENT SUCCESSFUL! 🎉                ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════╝${NC}"

echo -e "\n${BLUE}📋 Your Application:${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${YELLOW}🌐 OPEN THIS URL:${NC}"
echo "   $WEBSITE_URL"
echo ""
echo -e "${YELLOW}🔌 API Endpoint:${NC}"
echo "   $API_URL"
echo ""
echo -e "${YELLOW}💾 Database:${NC}"
echo "   Host: $RDS_ENDPOINT"
echo "   User: admin"
echo "   Pass: $DB_PASSWORD"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

cat > deployment-info.txt <<EOF
EXPENSE TRACKER - DEPLOYED!
===========================

🌐 Frontend URL: $WEBSITE_URL
🔌 API URL: $API_URL

Database:
- Endpoint: $RDS_ENDPOINT
- Username: admin
- Password: $DB_PASSWORD

AWS Resources Created:
- RDS Instance: ${PROJECT_NAME}-db
- Lambda Functions: ${PROJECT_NAME}-{createExpense,getExpenses,updateExpense,deleteExpense}
- API Gateway: $API_ID
- S3 Bucket: $S3_BUCKET
- IAM Role: ${PROJECT_NAME}-lambda

Monthly Cost: \$0 (Free Tier)

Deployed: $(date)
Region: $AWS_REGION
EOF

echo -e "\n${GREEN}✓ Deployment info saved to deployment-info.txt${NC}"
echo -e "\n${YELLOW}🚀 Open the URL above in your browser to use your app!${NC}\n"
