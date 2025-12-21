# Expense Tracker - 3-Tier Architecture Project

[![AWS](https://img.shields.io/badge/AWS-Free%20Tier-orange)](https://aws.amazon.com/free/)
[![Node.js](https://img.shields.io/badge/Node.js-18+-green)](https://nodejs.org/)
[![MySQL](https://img.shields.io/badge/MySQL-8.0-blue)](https://www.mysql.com/)

A full-stack expense tracking web application demonstrating **3-tier architecture** principles with two implementation approaches: traditional VM-based and modern serverless cloud-native.

![Expense Tracker UI](architecture/app-screenshot.png)

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Technology Stack](#technology-stack)
- [Project Structure](#project-structure)
- [Quick Start](#quick-start)
- [Documentation](#documentation)
- [Assignment Requirements](#assignment-requirements)
- [Live Demo](#live-demo)
- [License](#license)

## 🎯 Overview

This project was developed as part of a comprehensive assignment on distributed systems architecture. It implements a personal expense tracker with complete CRUD operations, demonstrating:

- ✅ Clear separation of presentation, application, and data tiers
- ✅ Two distinct architectural approaches (VM-based and serverless)
- ✅ Cost analysis and comparison
- ✅ Production-ready code and deployment procedures
- ✅ Premium modern UI/UX design

**Key Objective:** Understand the trade-offs between traditional infrastructure and cloud-native serverless architectures through hands-on implementation.

## ✨ Features

### Core Functionality
- 📝 **Create** expenses with amount, category, description, and date
- 👀 **View** all expenses in a beautiful card-based layout
- ✏️ **Update** existing expense details
- 🗑️ **Delete** expenses with confirmation
- 🔍 **Filter** by category in real-time
- 📊 **Live statistics** dashboard (total expenses, total amount, categories)

### Technical Features
- 🔐 **API Authentication** via API keys
- 🎨 **Premium UI** with glassmorphism effects and gradient animations
- 📱 **Responsive Design** - works on desktop, tablet, and mobile
- ⚡ **Fast Performance** with optimized database queries
- 🌍 **Global CDN** delivery (serverless approach)
- 🔄 **Real-time Updates** without page refresh

## 🏗️ Architecture

### Approach 1: VM-Based Traditional Architecture

```
User → Nginx (EC2) → Node.js API (EC2) → MySQL (EC2)
```

**Components:**
- **Frontend:** Static files served by Nginx web server
- **Backend:** Express.js REST API on EC2 instance  
- **Database:** MySQL 8.0 on dedicated EC2 instance

**Cost:** $0/month (AWS Free Tier)

[View Detailed Diagram](architecture/approach1-vm-architecture.png)

### Approach 2: Serverless Cloud-Native Architecture ⭐ (Recommended)

```
User → CloudFront → S3 → API Gateway → Lambda → RDS MySQL
```

**Components:**
- **Frontend:** S3 static hosting + CloudFront CDN
- **Backend:** Lambda functions (Node.js) via API Gateway
- **Database:** RDS MySQL (managed database)

**Cost:** $0/month (AWS Free Tier)

[View Detailed Diagram](architecture/approach2-serverless-architecture.png)

### Why Serverless Wins 🏆

| Factor | VM-Based | Serverless |
|--------|----------|------------|
| Setup Time | 4-6 hours | 1-2 hours |
| Scalability | Manual | Automatic |
| Maintenance | High | Low |
| High Availability | Manual setup | Built-in |
| Learning Value | Infrastructure | Cloud-native |

**Detailed comparison available in [Technical Documentation](documentation/TECHNICAL_DOCUMENTATION.md)**

## 🛠️ Technology Stack

### Frontend
- HTML5, CSS3, JavaScript (Vanilla)
- Inter font family
- Glassmorphism design
- CSS Grid & Flexbox

### Backend
- Node.js 18 LTS
- Express.js 4.x
- Lambda functions (serverless)
- API Gateway

### Database
- MySQL 8.0
- Optimized indexes
- Foreign key constraints

### Cloud Services (AWS)
- EC2 t2.micro (VM approach)
- Lambda (serverless approach)
- RDS MySQL
- S3 + CloudFront
- API Gateway

## 📁 Project Structure

```
expense-tracker/
├── frontend/
│   ├── index.html           # Main HTML page
│   ├── css/
│   │   └── style.css        # Premium CSS styling
│   └── js/
│       └── app.js           # Frontend application logic
├── backend/
│   ├── server.js            # Express.js server (VM deployment)
│   ├── config/
│   │   └── db.js            # Database configuration
│   ├── lambda/
│   │   ├── createExpense.js # Create expense function
│   │   ├── getExpenses.js   # Retrieve expenses function
│   │   ├── updateExpense.js # Update expense function
│   │   ├── deleteExpense.js # Delete expense function
│   │   └── package.json     # Dependencies
│   └── .env.example         # Environment variables template
├── database/
│   ├── schema.sql           # Database schema
│   ├── seed.sql             # Sample data
│   └── README.md            # Database setup guide
├── architecture/
│   ├── approach1-vm-architecture.png       # VM architecture diagram
│   └── approach2-serverless-architecture.png # Serverless diagram
├── documentation/
│   └── TECHNICAL_DOCUMENTATION.md  # Complete 30-page technical doc
└── README.md                # This file
```

## 🚀 Quick Start

### Prerequisites

- AWS Account (Free Tier)
- Node.js 18+ installed
- MySQL client (optional, for local testing)

### Option 1: Serverless Deployment (Recommended)

**Step 1:** Set up RDS MySQL database
```bash
# Create RDS instance via AWS Console (db.t2.micro)
# Note the endpoint URL

# Import schema
mysql -h your-rds-endpoint.rds.amazonaws.com -u admin -p < database/schema.sql
```

**Step 2:** Deploy Lambda functions
```bash
cd backend/lambda
npm install
# Create Lambda functions via AWS Console
# Upload code and set environment variables
```

**Step 3:** Upload frontend to S3
```bash
aws s3 mb s3://expense-tracker-yourname
aws s3 cp frontend/ s3://expense-tracker-yourname/ --recursive
# Create CloudFront distribution
```

**Step 4:** Configure API Gateway
- Create REST API
- Link Lambda functions
- Enable CORS
- Deploy to production

**Detailed guide:** See [Technical Documentation](documentation/TECHNICAL_DOCUMENTATION.md) Section 8

### Option 2: Local Development / VM Deployment

**Step 1:** Install dependencies
```bash
cd backend
npm install
```

**Step 2:** Set up environment
```bash
cp .env.example .env
# Edit .env with your database credentials
```

**Step 3:** Start MySQL database
```bash
mysql -u root -p < database/schema.sql
mysql -u root -p < database/seed.sql
```

**Step 4:** Run backend server
```bash
npm start
# Server runs on http://localhost:3000
```

**Step 5:** Serve frontend
```bash
# Option 1: Use http-server
npx http-server frontend -p 8080

# Option 2: Open index.html in browser
# Update CONFIG.API_URL in frontend/js/app.js to http://localhost:3000/api
```

**Visit:** `http://localhost:8080`

## 📚 Documentation

### Complete Documentation
- **[Technical Documentation](documentation/TECHNICAL_DOCUMENTATION.md)** - 30+ page comprehensive guide covering:
  - Introduction & application overview
  - 3-tier architecture explanation
  - Both architectural approaches in detail
  - Cost analysis and comparison
  - Final architecture decision with justification
  - Step-by-step deployment guides
  - Troubleshooting

### Additional Resources
- **[Database README](database/README.md)** - Database setup and schema
- **[Backend Package Info](backend/lambda/package.json)** - Dependencies

## 📝 Assignment Requirements

This project fulfills all assignment requirements:

### Functional Requirements ✅
- ✅ Simple user interface for interaction
- ✅ Backend service with business logic and APIs
- ✅ Database for data storage and retrieval
- ✅ End-to-end workflow (create and view records)

### Non-Functional Requirements ✅
- ✅ Clear separation of tiers
- ✅ Proper folder structure and naming conventions
- ✅ Secure communication (API key authentication)
- ✅ Well-written documentation
- ✅ Realistic cost estimation with justification

### Deliverables ✅
1. ✅ Source code (Frontend, Backend, Database scripts)
2. ✅ Architecture diagrams (both approaches)
3. ✅ Cost estimation and comparison
4. ✅ Final documentation (Markdown)
5. ✅ Git repository

## 🌐 Live Demo

**Serverless Deployment:**
- Frontend: [CloudFront URL - To be added]
- API: [API Gateway URL - To be added]

**Test Credentials:**
- API Key: `expense-tracker-demo-key-2025`

## 📸 Screenshots

### Dashboard
![Dashboard](architecture/dashboard-screenshot.png)

### Add Expense Form
![Add Form](architecture/form-screenshot.png)

### Expense Cards
![Expense Cards](architecture/cards-screenshot.png)

## 🎓 Learning Outcomes

Through this project, I gained hands-on experience with:
- ✅ Designing and implementing 3-tier architectures
- ✅ Building RESTful APIs with Node.js/Express
- ✅ Working with serverless technologies (Lambda, API Gateway)
- ✅ Database design and optimization
- ✅ Cloud cost analysis and optimization
- ✅ Modern frontend development
- ✅ AWS Free Tier services and deployment

## 🤝 Contributing

This is an academic assignment project. However, suggestions and improvements are welcome!

## 📄 License

MIT License - Feel free to use this project for learning purposes.

## 👤 Author

**[Your Name]**
- Email: [your.email@example.com]
- GitHub: [@yourusername](https://github.com/yourusername)
- LinkedIn: [Your LinkedIn](https://linkedin.com/in/yourprofile)

## 🙏 Acknowledgments

- Assignment designed to teach distributed systems architecture
- AWS Free Tier for enabling cost-free learning
- Modern web development community for inspiration

---

**⭐ If you found this project helpful, please give it a star!**

*Built with ❤️ for learning cloud-native architectures*
