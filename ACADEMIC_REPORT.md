---
title: "Design and Implementation of a 3-Tier Application Architecture: Expense Tracker Application"
author: ""
date: ""
geometry: margin=1in
fontsize: 12pt
linestretch: 1.5
documentclass: article
header-includes: |
  \usepackage{setspace}
  \usepackage{fancyhdr}
  \pagestyle{fancy}
  \fancyhead[L]{3-Tier Architecture Implementation}
  \fancyhead[R]{Expense Tracker}
  \usepackage{graphicx}
---

\newpage
\tableofcontents
\newpage

# Introduction

The modern application development landscape demands scalable, maintainable, and cost-effective solutions. The 3-tier architecture represents a fundamental design pattern that separates applications into three distinct logical and physical computing tiers: the presentation tier (user interface), the application tier (business logic), and the data tier (data storage and management). This architectural pattern promotes modularity, scalability, and maintainability while enabling teams to work independently on different layers of the application.

This project implements an Expense Tracker application following the 3-tier architectural pattern. The primary objective is to demonstrate the practical application of this architecture while comparing two distinct deployment approaches: traditional VM-based infrastructure and modern cloud-native serverless architecture. Through this implementation, we explore the trade-offs between these approaches in terms of cost, scalability, operational complexity, and maintainability.

The Expense Tracker application provides users with essential financial management capabilities, including the ability to create, read, update, and delete expense records. The application features category-based expense organization, real-time summary statistics, and an intuitive user interface designed for seamless user experience.

# Application Overview

## Purpose and Scope

The Expense Tracker application serves as a personal financial management tool that enables users to track their expenditures across various categories. The application demonstrates the practical implementation of CRUD (Create, Read, Update, Delete) operations within a 3-tier architecture while maintaining clear separation of concerns between the presentation, business logic, and data layers.

## Functional Requirements

The application implements the following core functionalities:

1. **Expense Management**: Users can create new expense entries with details including amount, category, description, and date
2. **Data Retrieval**: The system retrieves and displays expense records with real-time summary statistics
3. **Expense Modification**: Users can update existing expense entries to correct or modify information
4. **Expense Deletion**: The system allows removal of unwanted expense records
5. **Category Filtering**: Users can filter expenses by predefined categories for better organization
6. **Summary Dashboard**: Real-time calculation and display of total expenses, expense count, and active categories

## Technical Stack

**Frontend Layer (Presentation Tier):**
- HTML5 for structural markup
- CSS3 with modern design patterns (glassmorphism, responsive design)
- JavaScript (ES6+) for client-side logic
- Three.js library for 3D visual effects

**Backend Layer (Application Tier):**
- Node.js runtime environment
- AWS Lambda for serverless compute
- RESTful API architecture

**Database Layer (Data Tier):**
- MySQL relational database
- AWS RDS for managed database service
- Structured schema with proper indexing

# 3-Tier Architecture Explanation

## Architectural Overview

The 3-tier architecture separates applications into three interconnected but independent layers, each with specific responsibilities and capabilities. This separation provides several key advantages:

1. **Modularity**: Each tier can be developed, tested, and maintained independently
2. **Scalability**: Individual tiers can be scaled based on demand without affecting other layers
3. **Security**: Layered approach provides multiple security boundaries
4. **Flexibility**: Technology choices for each tier can be made independently
5. **Maintainability**: Changes to one tier minimally impact other tiers

## Tier Definitions

### Presentation Tier

The presentation tier represents the user interface layer where end-users interact with the application. This tier is responsible for:

- Rendering visual elements and layouts
- Handling user input and interactions
- Displaying data received from the application tier
- Client-side validation and formatting
- Providing responsive and accessible user experience

In this implementation, the presentation tier consists of static web assets (HTML, CSS, JavaScript) that communicate with the backend through HTTP REST API calls.

### Application Tier

The application tier contains the business logic and serves as an intermediary between the presentation and data tiers. Key responsibilities include:

- Processing user requests from the presentation tier
- Implementing business rules and validation logic
- Coordinating data operations with the database tier
- Managing authentication and authorization
- Performing data transformation and aggregation
- Providing RESTful API endpoints

This layer is implemented using AWS Lambda functions that execute serverless compute operations, processing HTTP requests and managing database interactions.

### Data Tier

The data tier manages data storage, retrieval, and persistence. Responsibilities include:

- Storing application data in structured format
- Managing data integrity and consistency
- Providing efficient data access through indexing
- Handling concurrent data operations
- Ensuring data security and backup

The data tier utilizes MySQL relational database management system with a structured schema designed for efficient expense record management.

## Communication Flow

The typical request flow in the 3-tier architecture follows this pattern:

1. User initiates action in the presentation tier (e.g., submits expense form)
2. JavaScript client sends HTTP request to application tier API endpoint
3. Application tier receives request, validates input, applies business logic
4. Application tier queries or modifies data in the database tier
5. Database tier processes the operation and returns results
6. Application tier formats response and sends to presentation tier
7. Presentation tier updates user interface with received data

This unidirectional flow ensures clean separation of concerns and maintains architectural integrity.

# Approach 1: Traditional VM-Based 3-Tier Architecture

## Architecture Design

The VM-based approach utilizes Amazon EC2 (Elastic Compute Cloud) virtual machines to host application components, providing full control over the infrastructure and runtime environment.

### Architecture Components

![VM-Based 3-Tier Architecture Diagram](architecture/approach1-vm-architecture.png){ width=90% }

**Figure 4.1:** Traditional VM-Based 3-Tier Architecture showing EC2 instances for frontend and backend tiers, RDS MySQL database, and VPC network configuration with security groups.

**Frontend Tier:**
- Amazon EC2 t2.micro instance
- Nginx web server for serving static content
- Ubuntu 22.04 LTS operating system
- SSL/TLS termination for secure connections

**Application Tier:**
- Amazon EC2 t2.micro instance
- Node.js runtime environment
- Express.js web framework
- RESTful API implementation
- Application-level authentication

**Database Tier:**
- Amazon RDS MySQL instance (db.t2.micro)
- MySQL 8.0 database engine
- Automated backups and point-in-time recovery
- VPC-isolated database deployment

### Network Architecture

- Application deployed within Amazon VPC (Virtual Private Cloud)
- Public subnet for frontend EC2 instance
- Private subnet for application tier
- Isolated database subnet group
- Security groups controlling inter-tier communication
- Network ACLs for additional security layer

## Implementation Details

### Frontend Configuration

The frontend EC2 instance serves as a web server hosting static assets. Configuration includes:

```
Server: Nginx 1.18
Document Root: /var/www/html
SSL: Let's Encrypt certificate
Caching: Browser caching headers configured
Compression: gzip enabled for text assets
```

### Backend Configuration

The application server hosts the Node.js runtime with Express.js framework:

```
Runtime: Node.js 18.x
Framework: Express.js 4.x
Process Manager: PM2 for application management
API Authentication: API key validation
CORS: Configured for frontend domain
```

### Database Configuration

MySQL database configuration for optimal performance:

```
Engine: MySQL 8.0.35
Instance Class: db.t2.micro
Storage: 20 GB General Purpose SSD
Backup Retention: 7 days
Multi-AZ: Disabled (Free Tier)
Public Access: Disabled
VPC Security: Restricted to application tier only
```

## Cost Analysis

### Monthly Cost Breakdown

**Compute Resources:**
- Frontend EC2 t2.micro: $0 (750 hours/month Free Tier)
- Backend EC2 t2.micro: $0 (750 hours/month Free Tier)

**Database:**
- RDS db.t2.micro: $0 (750 hours/month Free Tier)
- Storage 20 GB: $0 (20 GB Free Tier)

**Network:**
- Data Transfer: $0 (1 GB outbound/month Free Tier)

**Total Monthly Cost: $0** (Within AWS Free Tier limits)

### Cost Assumptions

- Monthly active users: < 100
- Average API requests: < 100,000/month
- Data storage: < 20 GB
- Data transfer: < 1 GB/month outbound
- Usage patterns within Free Tier limits

### Post-Free Tier Costs

After Free Tier expiration (12 months):
- 2x EC2 t2.micro (Linux): ~$16/month
- RDS db.t2.micro: ~$15/month
- Storage and data transfer: ~$5/month
- **Estimated Total: ~$36/month**

## Advantages and Disadvantages

**Advantages:**
1. Full control over server configuration
2. Consistent performance characteristics
3. Familiar deployment model
4. Suitable for long-running processes
5. No cold start latency

**Disadvantages:**
1. Requires manual server management
2. Operating system patching responsibility
3. Fixed capacity regardless of load
4. Higher operational overhead
5. Manual scaling configuration required

# Approach 2: Cloud-Native Serverless 3-Tier Architecture

## Architecture Design

The serverless approach leverages AWS managed services, eliminating infrastructure management while providing automatic scaling and pay-per-use pricing.

### Architecture Components

![Serverless Cloud-Native Architecture Diagram](architecture/approach2-serverless-architecture.png){ width=90% }

**Figure 5.1:** Cloud-Native Serverless Architecture utilizing S3 for static hosting, API Gateway with Lambda functions for business logic, and RDS MySQL for data persistence. Shows automatic scaling and managed services integration.

**Frontend Tier:**
- Amazon S3 for static website hosting
- Amazon CloudFront CDN for content delivery
- HTTPS enabled through AWS Certificate Manager

**Application Tier:**
- AWS Lambda functions for serverless compute
- Amazon API Gateway for API management
- Separate Lambda function per CRUD operation
- IAM roles for security and access control

**Database Tier:**
- Amazon RDS MySQL (managed service)
- Automated backups and maintenance
- VPC integration for security

### Serverless Components Detail

**Lambda Functions:**
- getExpenses: Retrieve expense records with filtering
- createExpense: Add new expense entries
- updateExpense: Modify existing expense records
- deleteExpense: Remove expense entries
- optionsHandler: Handle CORS preflight requests

**API Gateway Configuration:**
- REST API type
- CORS enabled for cross-origin requests
- Lambda proxy integration
- Production stage deployment

## Implementation Details

### Frontend Deployment

Static website hosted on Amazon S3 with CloudFront distribution:

```
S3 Bucket Configuration:
- Static website hosting enabled
- Public read access for website content
- Index document: index.html
- CORS configuration for API calls

CloudFront Distribution:
- Origin: S3 static website endpoint
- HTTPS redirectredirect enabled
- Caching optimized for static content
```

### Lambda Function Configuration

Each Lambda function configured with:

```
Runtime: Node.js 18.x
Architecture: x86_64
Memory: 256 MB
Timeout: 30 seconds
Environment Variables: Database credentials
IAM Role: Basic execution role + CloudWatch Logs
VPC: Connected to database subnet (if using RDS)
```

### API Gateway Setup

RESTful API structure:

```
Endpoints:
GET    /expenses          - List all expenses
POST   /expenses          - Create new expense
PUT    /expenses/{id}     - Update expense
DELETE /expenses/{id}     - Delete expense
OPTIONS /expenses         - CORS preflight
OPTIONS /expenses/{id}    - CORS preflight

Integration: AWS Lambda Proxy
Authorization: None (open access for demo)
CORS: Enabled with wildcard origin
```

## Cost Analysis

### Monthly Cost Breakdown

**Frontend Hosting:**
- S3 Storage (5 GB): $0 (Free Tier)
- S3 Requests: $0 (20,000 GET/month Free Tier)
- CloudFront Data Transfer: $0 (1 TB/month for 12 months)

**Application Layer:**
- Lambda Invocations: $0 (1M requests/month Free Tier)
- Lambda Duration: $0 (400,000 GB-seconds/month Free Tier)
- API Gateway: $0 (1M API calls/month for 12 months)

**Database:**
- RDS db.t2.micro: $0 (750 hours/month Free Tier)

**Total Monthly Cost: $0** (Within AWS Free Tier limits)

### Cost Assumptions

- Monthly API requests: 50,000
- Average Lambda duration: 200ms
- Lambda memory: 256 MB
- S3 storage: 1 GB
- Frontend page views: 10,000/month

### Post-Free Tier Costs

After Free Tier expiration:
- Lambda (50K invocations): ~$0.10/month
- API Gateway (50K requests): ~$0.05/month
- S3 + CloudFront: ~$2/month
- RDS db.t2.micro: ~$15/month
- **Estimated Total: ~$17.15/month**

## Advantages and Disadvantages

**Advantages:**
1. Zero infrastructure management
2. Automatic scaling based on demand
3. Pay only for actual usage
4. High availability by default
5. Reduced operational cost
6. Built-in monitoring and logging
7. Faster development and deployment

**Disadvantages:**
1. Cold start latency for Lambda functions
2. Execution time limits (15 minutes max)
3. Less control over runtime environment
4. Vendor lock-in to AWS services
5. Debugging complexity
6. Concurrent execution limits

# Cost Comparison Analysis

## Initial Period (12 Months - Free Tier)

| Cost Component | VM-Based | Serverless | Difference |
|----------------|----------|------------|------------|
| Compute | $0 | $0 | $0 |
| Database | $0 | $0 | $0 |
| Storage | $0 | $0 | $0 |
| Network | $0 | $0 | $0 |
| **Total/Month** | **$0** | **$0** | **$0** |

## Post-Free Tier Comparison

| Cost Component | VM-Based | Serverless | Savings |
|----------------|----------|------------|---------|
| Compute | $16.00 | $0.10 | $15.90 |
| API Management | $0 | $0.05 | -$0.05 |
| Frontend Hosting | $0 | $2.00 | -$2.00 |
| Database | $15.00 | $15.00 | $0 |
| Network | $5.00 | $0 | $5.00 |
| **Total/Month** | **$36.00** | **$17.15** | **$18.85** |

**Annual Savings with Serverless: $226.20 (52% reduction)**

## Scalability Comparison

### Load Scenario: 10x Traffic Increase

**VM-Based Additional Costs:**
- Load balancer: ~$18/month
- Additional EC2 instances (2x): ~$32/month
- Additional cost: **~$50/month**

**Serverless Additional Costs:**
- Lambda charges scale linearly: ~$1/month
- API Gateway: ~$0.50/month
- Additional cost: **~$1.50/month**

At increased scale, serverless architecture provides **97% cost savings** on compute scaling.

## Operational Cost Analysis

Beyond direct AWS costs, operational expenses must be considered:

**VM-Based Operational Tasks:**
- Server patching and updates: 4 hours/month
- Monitoring and alerting setup: 2 hours/month
- Backup management: 1 hour/month
- Security configurations: 2 hours/month
- Total: ~9 hours/month operational overhead

**Serverless Operational Tasks:**
- Function updates and deployment: 1 hour/month
- Monitoring review: 0.5 hours/month
- Total: ~1.5 hours/month operational overhead

**Operational cost savings: 84% reduction in maintenance time**

# Final Chosen Architecture and Justification

## Selected Approach: Cloud-Native Serverless Architecture

After comprehensive analysis of both architectural approaches, the serverless cloud-native architecture has been selected for implementation. This decision is based on multiple factors including cost efficiency, scalability, operational simplicity, and alignment with modern development practices.

## Justification Criteria

### Cost Efficiency

The serverless approach demonstrates significant cost advantages:

1. **During Free Tier Period**: Both approaches cost $0/month, making initial development economical
2. **Post-Free Tier**: Serverless reduces costs by 52% ($18.85 savings/month)
3. **At Scale**: Cost advantage increases to 97% at 10x traffic
4. **Operational Costs**: 84% reduction in maintenance time translates to lower human resource costs

The pay-per-use model ensures costs align directly with actual usage, eliminating waste from idle resources.

### Scalability

Serverless architecture provides superior scaling characteristics:

1. **Automatic Scaling**: Lambda scales automatically from zero to thousands of concurrent executions
2. **No Capacity Planning**: Eliminates need for predicting traffic patterns
3. **Global Distribution**: CloudFront CDN provides worldwide content delivery
4. **Elastic Database**: RDS can scale storage and compute independently

The VM-based approach requires manual intervention for scaling, including load balancer configuration and instance provisioning.

### Maintainability

Operational simplicity strongly favors serverless:

1. **No Server Management**: AWS manages infrastructure, patches, and updates
2. **Built-in Monitoring**: CloudWatch provides integrated logging and metrics
3. **Simplified Deployment**: Single command deployment through AWS CLI
4. **Version Control**: Lambda versions enable easy rollbacks
5. **Reduced Attack Surface**: No exposed servers to manage and secure

### Development Velocity

Serverless enables faster development cycles:

1. **Rapid Prototyping**: Quick function deployment for testing
2. **Independent Function Development**: Team can work on separate functions simultaneously
3. **Integrated Development Tools**: AWS SAM and CDK frameworks
4. **CI/CD Integration**: Easy pipeline integration

### Learning Outcomes

From an educational perspective, serverless provides valuable experience with:

1. Modern cloud-native architectures
2. Event-driven programming models
3. Microservices design patterns
4. Infrastructure as Code concepts
5. Contemporary industry practices

## Trade-off Acknowledgment

While serverless is chosen, certain trade-offs are recognized:

1. **Cold Starts**: Initial request latency (mitigated with provisioned concurrency if needed)
2. **Vendor Lock-in**: Increased coupling to AWS services
3. **Debugging Complexity**: Distributed system observability challenges
4. **Execution Limits**: 15-minute maximum execution time (not an issue for this application)

However, for this specific application, these trade-offs are acceptable given the overwhelming benefits in other areas.

# Implementation Steps

## Prerequisites

Before deployment, ensure the following requirements are met:

1. AWS Account with appropriate permissions
2. AWS CLI installed and configured
3. Node.js 18.x or later installed
4. Git for version control
5. Basic understanding of AWS services

## Database Setup

### Schema Creation

Create the MySQL database schema:

```sql
CREATE DATABASE IF NOT EXISTS expense_tracker;
USE expense_tracker;

CREATE TABLE expenses (
    id INT PRIMARY KEY AUTO_INCREMENT,
    amount DECIMAL(10, 2) NOT NULL,
    category VARCHAR(50) NOT NULL,
    description TEXT,
    expense_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_category (category),
    INDEX idx_expense_date (expense_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

### Initial Data Population

Seed the database with sample data:

```sql
INSERT INTO expenses (amount, category, description, expense_date) VALUES
(1500.00, 'Food', 'Grocery shopping', CURDATE()),
(800.00, 'Transport', 'Monthly bus pass', CURDATE() - INTERVAL 1 DAY),
(2500.00, 'Shopping', 'New headphones', CURDATE() - INTERVAL 2 DAY);
```

## Backend Deployment

### Lambda Function Deployment

Package and deploy Lambda functions:

```bash
# Navigate to backend directory
cd backend/lambda

# Install dependencies
npm install

# Package each function
zip -r createExpense.zip createExpense.js config/ node_modules/
zip -r getExpenses.zip getExpenses.js config/ node_modules/
zip -r updateExpense.zip updateExpense.js config/ node_modules/
zip -r deleteExpense.zip deleteExpense.js config/ node_modules/

# Deploy using AWS CLI
aws lambda create-function \
    --function-name expense-createExpense \
    --runtime nodejs18.x \
    --role arn:aws:iam::ACCOUNT_ID:role/lambda-execution-role \
    --handler createExpense.handler \
    --zip-file fileb://createExpense.zip
```

### API Gateway Configuration

Create and configure API Gateway:

```bash
# Create REST API
aws apigateway create-rest-api --name expense-tracker-api

# Create resources and methods
aws apigateway create-resource \
    --rest-api-id API_ID \
    --parent-id ROOT_ID \
    --path-part expenses

# Link to Lambda function
aws apigateway put-integration \
    --rest-api-id API_ID \
    --resource-id RESOURCE_ID \
    --http-method GET \
    --type AWS_PROXY \
    --integration-http-method POST \
    --uri arn:aws:apigateway:REGION:lambda:path/2015-03-31/functions/LAMBDA_ARN/invocations
```

## Frontend Deployment

### S3 Bucket Configuration

Create and configure S3 bucket for static hosting:

```bash
# Create S3 bucket
aws s3 mb s3://expense-tracker-frontend

# Enable static website hosting
aws s3 website s3://expense-tracker-frontend \
    --index-document index.html

# Upload frontend files
aws s3 sync ./frontend/ s3://expense-tracker-frontend/

# Set bucket policy for public read access
aws s3api put-bucket-policy \
    --bucket expense-tracker-frontend \
    --policy file://bucket-policy.json
```

### CloudFront Distribution

Configure CDN for improved performance:

```bash
aws cloudfront create-distribution \
    --origin-domain-name expense-tracker-frontend.s3.amazonaws.com \
    --default-root-object index.html
```

## Testing and Validation

### API Testing

Verify API endpoints functionality:

```bash
# Test GET endpoint
curl https://api-id.execute-api.region.amazonaws.com/prod/expenses

# Test POST endpoint
curl -X POST https://api-id.execute-api.region.amazonaws.com/prod/expenses \
    -H "Content-Type: application/json" \
    -d '{"amount":100,"category":"Food","description":"Lunch","expense_date":"2024-01-01"}'
```

### Frontend Testing

1. Access the CloudFront URL in web browser
2. Verify page loads correctly with all styling
3. Test CRUD operations through UI
4. Verify data persistence in database

# Conclusion

## Project Summary

This project successfully demonstrates the design and implementation of a functional 3-tier application architecture through the development of an Expense Tracker application. The implementation showcases clear separation between presentation, application, and data tiers while comparing two distinct deployment approaches: traditional VM-based infrastructure and modern serverless cloud-native architecture.

## Key Achievements

The project accomplishes several significant objectives:

1. **Architectural Understanding**: Demonstrates comprehensive understanding of 3-tier architecture principles and their practical application
2. **Comparative Analysis**: Provides detailed cost and operational comparison between VM-based and serverless approaches
3. **Modern Implementation**: Successfully deploys a production-ready application using AWS serverless services
4. **Full CRUD Functionality**: Implements complete Create, Read, Update, and Delete operations with proper data validation
5. **Cost Optimization**: Achieves zero-cost deployment during Free Tier period and 52% cost reduction post-Free Tier

## Technical Learnings

The implementation process yielded valuable insights into:

1. **Cloud-Native Development**: Hands-on experience with AWS managed services and serverless computing
2. **API Design**: RESTful API development following industry best practices
3. **Frontend Development**: Modern JavaScript development with asynchronous programming
4. **Database Design**: Relational database schema design and optimization
5. **DevOps Practices**: Automated deployment using AWS CLI and infrastructure as code concepts

## Business Value

The serverless architecture provides significant business advantages:

1. **Reduced Time to Market**: Faster development and deployment cycles
2. **Lower Operating Costs**: Minimal infrastructure management overhead
3. **Improved Scalability**: Automatic scaling to handle variable load
4. **Enhanced Reliability**: AWS-managed services with built-in redundancy
5. **Future-Proof Design**: Modern architecture aligned with industry trends

## Future Enhancements

Potential improvements for production deployment:

1. **Authentication and Authorization**: Implement AWS Cognito for user management
2. **Data Encryption**: Enable encryption at rest and in transit
3. **Enhanced Monitoring**: CloudWatch dashboards and alarms
4. **Automated Testing**: Unit tests and integration tests
5. **CI/CD Pipeline**: Automated deployment using AWS CodePipeline
6. **Multi-Region Deployment**: Global availability and disaster recovery
7. **Advanced Features**: Budget alerts, expense analytics, export functionality

## Final Remarks

The serverless cloud-native architecture represents the optimal choice for this application, balancing cost efficiency, scalability, and operational simplicity. The implementation successfully demonstrates that modern cloud services enable rapid development of production-ready applications while minimizing infrastructure management overhead.

This project serves as a practical reference for students and developers seeking to understand 3-tier architecture implementation in cloud environments, providing both theoretical knowledge and hands-on implementation experience with industry-standard tools and practices.

---

**End of Document**
