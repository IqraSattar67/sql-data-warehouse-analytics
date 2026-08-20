# SQL Data Warehouse Analytics

## Project Overview

This project demonstrates an end-to-end SQL Server data analytics workflow using a sales data warehouse.

The project focuses on exploring customer, product, and sales data to generate business insights through SQL-based analysis.

The analysis covers customer behavior, product performance, sales trends, revenue contribution, customer segmentation, and key business metrics.

## Project Objectives

* Explore the structure of a SQL Server database
* Analyze customers, products, and sales transactions
* Calculate important business KPIs
* Identify top and low-performing products
* Analyze sales performance over time
* Compare yearly product performance
* Analyze category contribution to total revenue
* Segment customers based on purchasing behavior
* Build a customer-level analytical report

## Tools & Technologies

* Microsoft SQL Server
* SQL Server Management Studio (SSMS)
* SQL
* CSV datasets

## Data Model

The project uses three main tables:

### Dimension Tables

**dim_customers**

Contains customer information such as:

* Customer ID
* Customer Number
* Name
* Country
* Gender
* Marital Status
* Birthdate

**dim_products**

Contains product information such as:

* Product ID
* Product Name
* Category
* Subcategory
* Product Cost
* Product Line

### Fact Table

**fact_sales**

Contains sales transaction information such as:

* Order Number
* Product
* Customer
* Order Date
* Shipping Date
* Due Date
* Sales Amount
* Quantity
* Price

## Analysis Performed

### 1. Database Exploration

* Explored database tables
* Examined available columns
* Inspected table structures

### 2. Dimension Exploration

* Analyzed customer countries
* Explored product categories and subcategories

### 3. Date Exploration

* Identified available sales date range
* Analyzed customer age range
* Examined sales history

### 4. Measure Exploration

Calculated:

* Total Sales
* Total Quantity Sold
* Average Selling Price
* Total Orders
* Total Products
* Total Customers

### 5. Magnitude Analysis

Analyzed:

* Customers by country
* Customers by gender
* Products by category
* Average product cost
* Revenue by category
* Revenue by customer
* Quantity sold across countries

### 6. Ranking Analysis

Identified:

* Top-performing products
* Lowest-performing products
* Product revenue rankings

### 7. Change Over Time Analysis

Analyzed:

* Monthly sales
* Customer counts
* Quantity sold
* Sales trends over time

### 8. Cumulative Analysis

Calculated:

* Monthly sales
* Running total sales
* Moving average price

### 9. Performance Analysis

Compared product performance using:

* Average sales
* Previous-year sales
* Year-over-year changes
* Increasing/decreasing performance

### 10. Part-to-Whole Analysis

Analyzed each product category's contribution to overall sales.

### 11. Customer & Product Segmentation

Products were segmented according to cost ranges.

Customers were segmented into:

* VIP
* Regular
* New

based on purchasing behavior and customer lifespan.

### 12. Customer Report

Created a customer-level analytical view containing:

* Customer information
* Age
* Age group
* Customer type
* Last order date
* Recency
* Total sales
* Total orders
* Total quantity purchased
* Total products purchased
* Customer lifespan
* Average order value
* Average monthly spending

## SQL Concepts Demonstrated

This project demonstrates practical use of:

* SELECT
* WHERE
* DISTINCT
* ORDER BY
* GROUP BY
* JOINs
* UNION ALL
* Aggregate Functions
* CASE Statements
* CTEs
* Window Functions
* ROW_NUMBER()
* LAG()
* Running Totals
* Moving Averages
* Date Functions
* DATEDIFF()
* DATETRUNC()
* Conditional Aggregation
* Views
* Database & Schema Creation
* BULK INSERT

## Project Structure

```text
sql-data-warehouse-analytics/
│
├── README.md
├── SQL_Project.sql
└── screenshots/
```

## How to Run

1. Install Microsoft SQL Server.
2. Open SQL Server Management Studio (SSMS).
3. Open `SQL_Project.sql`.
4. Update the CSV file paths in the `BULK INSERT` statements according to your local environment.
5. Execute the script.
6. The script creates the `DataWarehouseAnalytics` database.
7. The `gold` schema and required tables are created.
8. CSV data is loaded into the tables.
9. The analytical queries can then be executed.

>The database setup script drops and recreates the `DataWarehouseAnalytics` database. Do not run it against a database containing important data.

## Key Outcomes

The project provides hands-on experience in transforming raw sales data into meaningful business analysis using SQL.

It demonstrates how SQL can be used to:

* Understand customer behavior
* Evaluate product performance
* Track revenue trends
* Identify high-value customers
* Compare business performance over time
* Generate analytical reports

## Author

**Iqra Sattar**

BS Computer Science Graduate | Aspiring Data Analyst

Skills: SQL | Excel | Python | Data Analysis

## 📚 Dataset Source

[Data with Baraa — SQL Data Analytics Project](https://www.datawithbaraa.com/wiki/sql)

---
If you found this project useful, feel free to explore the SQL queries and analysis.

