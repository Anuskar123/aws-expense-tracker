# Database Layer

This directory contains all database-related files for the Expense Tracker application.

## Files

- **schema.sql**: Database schema definition with tables and indexes
- **seed.sql**: Sample data for testing and demonstration

## Database Schema

### Tables

#### `expenses`
Primary table storing all expense records.

| Column | Type | Description |
|--------|------|-------------|
| id | INT | Primary key, auto-increment |
| amount | DECIMAL(10,2) | Expense amount (must be positive) |
| category | VARCHAR(50) | Expense category |
| description | VARCHAR(255) | Optional description |
| expense_date | DATE | Date of expense |
| created_at | TIMESTAMP | Record creation timestamp |
| updated_at | TIMESTAMP | Record update timestamp |

#### `categories`
Reference table for predefined expense categories.

| Column | Type | Description |
|--------|------|-------------|
| id | INT | Primary key, auto-increment |
| name | VARCHAR(50) | Category name (unique) |
| description | VARCHAR(255) | Category description |
| created_at | TIMESTAMP | Record creation timestamp |

## Setup Instructions

### For VM-Based Approach (EC2)

1. **Install MySQL on Ubuntu EC2 instance**:
```bash
sudo apt update
sudo apt install mysql-server -y
sudo systemctl start mysql
sudo systemctl enable mysql
```

2. **Secure MySQL installation**:
```bash
sudo mysql_secure_installation
```

3. **Create database and import schema**:
```bash
mysql -u root -p < schema.sql
```

4. **Import sample data** (optional):
```bash
mysql -u root -p < seed.sql
```

5. **Create database user for application**:
```sql
CREATE USER 'expense_app'@'%' IDENTIFIED BY 'your_secure_password';
GRANT ALL PRIVILEGES ON expense_tracker.* TO 'expense_app'@'%';
FLUSH PRIVILEGES;
```

### For Serverless Approach (RDS)

1. **Create RDS MySQL instance** via AWS Console:
   - Engine: MySQL 8.0
   - Instance class: db.t2.micro (Free Tier)
   - Storage: 20 GB
   - Public access: Yes (for development)
   - Security group: Allow port 3306 from your IP

2. **Connect to RDS instance**:
```bash
mysql -h your-rds-endpoint.rds.amazonaws.com -u admin -p
```

3. **Import schema**:
```bash
mysql -h your-rds-endpoint.rds.amazonaws.com -u admin -p < schema.sql
```

4. **Import sample data** (optional):
```bash
mysql -h your-rds-endpoint.rds.amazonaws.com -u admin -p < seed.sql
```

## Database Configuration

Update the backend configuration file with your database credentials:

```javascript
{
  host: 'your-database-host',
  user: 'your-username',
  password: 'your-password',
  database: 'expense_tracker',
  port: 3306
}
```

## Indexes

The schema includes the following indexes for optimized queries:
- `idx_category`: Faster filtering by category
- `idx_date`: Faster filtering by date range
- `idx_created_at`: Faster sorting by creation time

## Notes

- The `expenses` table uses `DECIMAL(10,2)` for precise monetary calculations
- All tables use UTF8MB4 charset for full Unicode support
- Timestamps are automatically managed by MySQL
- Category validation can be enforced at application level
