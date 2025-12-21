#!/bin/bash
###############################################################################
# SIMPLE SERVERLESS DEPLOYMENT - Skip RDS, use all other services
###############################################################################

set -e
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   SERVERLESS DEPLOYMENT (No RDS - Use Local MySQL)  ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════╝${NC}"

PROJECT_NAME="expense-$(date +%s | tail -c 8)"
AWS_REGION="us-east-1"

# For demo purposes - you can set your own MySQL endpoint
DB_HOST="${DB_HOST:-localhost}"
DB_USER="${DB_USER:-root}"
DB_PASS="${DB_PASS:-password}"

echo -e "\n${YELLOW}Configuration:${NC}"
echo "Project: $PROJECT_NAME"
echo "Region: $AWS_REGION"

AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "AWS Account: $AWS_ACCOUNT_ID"

###############################################################################
# Package Lambda
###############################################################################
echo -e "\n${BLUE}[1/5] Packaging Lambda...${NC}"
mkdir -p deploy
cd backend/lambda
[ ! -d "node_modules" ] && npm install
zip -q -r ../../deploy/createExpense.zip createExpense.js ../config/ node_modules/
zip -q -r ../../deploy/getExpenses.zip getExpenses.js ../config/ node_modules/
zip -q -r ../../deploy/updateExpense.zip updateExpense.js ../config/ node_modules/
zip -q -r ../../deploy/deleteExpense.zip deleteExpense.js ../config/ node_modules/
cd ../..
echo -e "${GREEN}✓ Packaged${NC}"

###############################################################################
# IAM Role
###############################################################################
echo -e "\n${BLUE}[2/5] Creating IAM Role...${NC}"
cat > /tmp/trust.json <<'EOF'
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
    --assume-role-policy-document file:///tmp/trust.json 2>/dev/null || true

aws iam attach-role-policy \
    --role-name ${PROJECT_NAME}-lambda \
    --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole 2>/dev/null || true

ROLE_ARN="arn:aws:iam::${AWS_ACCOUNT_ID}:role/${PROJECT_NAME}-lambda"
echo -e "${GREEN}✓ Role: $ROLE_ARN${NC}"
sleep 10

###############################################################################
# Lambda Functions
###############################################################################
echo -e "\n${BLUE}[3/5] Creating Lambdas...${NC}"
for FUNC in createExpense getExpenses updateExpense deleteExpense; do
    echo "  - $FUNC"
    aws lambda create-function \
        --function-name ${PROJECT_NAME}-${FUNC} \
        --runtime nodejs18.x \
        --role $ROLE_ARN \
        --handler ${FUNC}.handler \
        --zip-file fileb://deploy/${FUNC}.zip \
        --timeout 30 \
        --memory-size 256 \
        --environment Variables="{DB_HOST=$DB_HOST,DB_USER=$DB_USER,DB_PASSWORD=$DB_PASS,DB_NAME=expense_tracker}" \
        --region $AWS_REGION 2>/dev/null || true
done
echo -e "${GREEN}✓ Lambdas created${NC}"

###############################################################################
# API Gateway
###############################################################################
echo -e "\n${BLUE}[4/5] Creating API Gateway...${NC}"
API_ID=$(aws apigateway create-rest-api --name ${PROJECT_NAME}-api --region $AWS_REGION --query 'id' --output text)
ROOT_ID=$(aws apigateway get-resources --rest-api-id $API_ID --region $AWS_REGION --query 'items[0].id' --output text)

EXPENSES_ID=$(aws apigateway create-resource --rest-api-id $API_ID --parent-id $ROOT_ID --path-part expenses --region $AWS_REGION --query 'id' --output text)
EXPENSE_ID=$(aws apigateway create-resource --rest-api-id $API_ID --parent-id $EXPENSES_ID --path-part '{id}' --region $AWS_REGION --query 'id' --output text)

# POST
aws apigateway put-method --rest-api-id $API_ID --resource-id $EXPENSES_ID --http-method POST --authorization-type NONE --region $AWS_REGION >/dev/null
aws apigateway put-integration --rest-api-id $API_ID --resource-id $EXPENSES_ID --http-method POST --type AWS_PROXY --integration-http-method POST --uri arn:aws:apigateway:${AWS_REGION}:lambda:path/2015-03-31/functions/arn:aws:lambda:${AWS_REGION}:${AWS_ACCOUNT_ID}:function:${PROJECT_NAME}-createExpense/invocations --region $AWS_REGION >/dev/null

# GET
aws apigateway put-method --rest-api-id $API_ID --resource-id $EXPENSES_ID --http-method GET --authorization-type NONE --region $AWS_REGION >/dev/null
aws apigateway put-integration --rest-api-id $API_ID --resource-id $EXPENSES_ID --http-method GET --type AWS_PROXY --integration-http-method POST --uri arn:aws:apigateway:${AWS_REGION}:lambda:path/2015-03-31/functions/arn:aws:lambda:${AWS_REGION}:${AWS_ACCOUNT_ID}:function:${PROJECT_NAME}-getExpenses/invocations --region $AWS_REGION >/dev/null

# PUT
aws apigateway put-method --rest-api-id $API_ID --resource-id $EXPENSE_ID --http-method PUT --authorization-type NONE --region $AWS_REGION >/dev/null
aws apigateway put-integration --rest-api-id $API_ID --resource-id $EXPENSE_ID --http-method PUT --type AWS_PROXY --integration-http-method POST --uri arn:aws:apigateway:${AWS_REGION}:lambda:path/2015-03-31/functions/arn:aws:lambda:${AWS_REGION}:${AWS_ACCOUNT_ID}:function:${PROJECT_NAME}-updateExpense/invocations --region $AWS_REGION >/dev/null

# DELETE
aws apigateway put-method --rest-api-id $API_ID --resource-id $EXPENSE_ID --http-method DELETE --authorization-type NONE --region $AWS_REGION >/dev/null
aws apigateway put-integration --rest-api-id $API_ID --resource-id $EXPENSE_ID --http-method DELETE --type AWS_PROXY --integration-http-method POST --uri arn:aws:apigateway:${AWS_REGION}:lambda:path/2015-03-31/functions/arn:aws:lambda:${AWS_REGION}:${AWS_ACCOUNT_ID}:function:${PROJECT_NAME}-deleteExpense/invocations --region $AWS_REGION >/dev/null

# Permissions
for FUNC in createExpense getExpenses updateExpense deleteExpense; do
    aws lambda add-permission --function-name ${PROJECT_NAME}-${FUNC} --statement-id api --action lambda:InvokeFunction --principal apigateway.amazonaws.com --source-arn "arn:aws:execute-api:${AWS_REGION}:${AWS_ACCOUNT_ID}:${API_ID}/*" --region $AWS_REGION 2>/dev/null || true
done

aws apigateway create-deployment --rest-api-id $API_ID --stage-name prod --region $AWS_REGION >/dev/null
API_URL="https://${API_ID}.execute-api.${AWS_REGION}.amazonaws.com/prod"
echo -e "${GREEN}✓ API: $API_URL${NC}"

###############################################################################
# S3 Frontend
###############################################################################
echo -e "\n${BLUE}[5/5] Deploying Frontend...${NC}"
S3_BUCKET="${PROJECT_NAME}-web"

aws s3 mb s3://$S3_BUCKET --region $AWS_REGION 2>/dev/null || true

cp frontend/js/app.js frontend/js/app.js.bak
sed -i "s|API_URL: .*|API_URL: '${API_URL}',|" frontend/js/app.js
sed -i "s|API_KEY: .*|API_KEY: ''|" frontend/js/app.js

aws s3 cp frontend/ s3://$S3_BUCKET/ --recursive --quiet
mv frontend/js/app.js.bak frontend/js/app.js

aws s3 website s3://$S3_BUCKET/ --index-document index.html

cat > /tmp/policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": "*",
    "Action": "s3:GetObject",
    "Resource": "arn:aws:s3:::${S3_BUCKET}/*"
  }]
}
EOF

aws s3api put-bucket-policy --bucket $S3_BUCKET --policy file:///tmp/policy.json
WEBSITE="http://${S3_BUCKET}.s3-website-${AWS_REGION}.amazonaws.com"
echo -e "${GREEN}✓ Website: $WEBSITE${NC}"

###############################################################################
# DONE
###############################################################################
echo -e "\n${GREEN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║          🎉 DEPLOYMENT SUCCESSFUL! 🎉                ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════╝${NC}"
echo -e "\n${YELLOW}🌐 YOUR APP:${NC} $WEBSITE"
echo -e "${YELLOW}🔌 API:${NC} $API_URL"
echo ""
echo -e "${YELLOW}⚠️  NOTE:${NC} Using placeholder DB config. To connect to real MySQL:"
echo "1. Create RDS MySQL manually OR use local MySQL"
echo "2. Update Lambda environment variables with real DB credentials"
echo ""

cat > deployment-quick-info.txt <<EOF
DEPLOYMENT SUCCESS!
===================

🌐 Frontend: $WEBSITE
🔌 API: $API_URL

Resources:
- Lambda: ${PROJECT_NAME}-{createExpense,getExpenses,updateExpense,deleteExpense}
- API Gateway: $API_ID
- S3: $S3_BUCKET

NOTE: DB is using placeholder config. Update Lambda env vars with your MySQL details.

To test: Open frontend URL above!
EOF

echo -e "${GREEN}✓ Saved to deployment-quick-info.txt${NC}\n"
