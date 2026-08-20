/*
=============================================================
Create Database and Schemas
=============================================================
Script Purpose:
    This script creates a new database named 'DataWarehouseAnalytics' after checking if it already exists. 
    If the database exists, it is dropped and recreated. Additionally, this script creates a schema called gold
	
WARNING:
    Running this script will drop the entire 'DataWarehouseAnalytics' database if it exists. 
    All data in the database will be permanently deleted. Proceed with caution 
    and ensure you have proper backups before running this script.
*/

USE master;
GO

-- Drop and recreate the 'DataWarehouseAnalytics' database
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'DataWarehouseAnalytics')
BEGIN
    ALTER DATABASE DataWarehouseAnalytics SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DataWarehouseAnalytics;
END;
GO

-- Create the 'DataWarehouseAnalytics' database
CREATE DATABASE DataWarehouseAnalytics;
GO

USE DataWarehouseAnalytics;
GO

-- Create Schemas

CREATE SCHEMA gold;
GO

CREATE TABLE gold.dim_customers(
	customer_key int,
	customer_id int,
	customer_number nvarchar(50),
	first_name nvarchar(50),
	last_name nvarchar(50),
	country nvarchar(50),
	marital_status nvarchar(50),
	gender nvarchar(50),
	birthdate date,
	create_date date
);
GO

CREATE TABLE gold.dim_products(
	product_key int ,
	product_id int ,
	product_number nvarchar(50) ,
	product_name nvarchar(50) ,
	category_id nvarchar(50) ,
	category nvarchar(50) ,
	subcategory nvarchar(50) ,
	maintenance nvarchar(50) ,
	cost int,
	product_line nvarchar(50),
	start_date date 
);
GO

CREATE TABLE gold.fact_sales(
	order_number nvarchar(50),
	product_key int,
	customer_key int,
	order_date date,
	shipping_date date,
	due_date date,
	sales_amount int,
	quantity tinyint,
	price int 
);
GO

TRUNCATE TABLE gold.dim_customers;
GO

BULK INSERT gold.dim_customers
FROM 'C:\Users\LAPTOP\Downloads\sql-data-analytics-project\sql-data-analytics-project\datasets\flat-files\dim_customers.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ',',
	TABLOCK
);
GO

TRUNCATE TABLE gold.dim_products;
GO

BULK INSERT gold.dim_products
FROM 'C:\Users\LAPTOP\Downloads\sql-data-analytics-project\sql-data-analytics-project\datasets\flat-files\dim_products.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ',',
	TABLOCK
);
GO

TRUNCATE TABLE gold.fact_sales;
GO

BULK INSERT gold.fact_sales
FROM 'C:\Users\LAPTOP\Downloads\sql-data-analytics-project\sql-data-analytics-project\datasets\flat-files\fact_sales.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ',',
	TABLOCK
);
GO



USE DataWarehouseAnalytics;

SELECT DISTINCT 
*
FROM gold.fact_sales;

SELECT DISTINCT 
*
FROM gold.dim_products

--STEP 1:(Database Exploration)
--Explore All Objects in the Database
SELECT * FROM
INFORMATION_SCHEMA.TABLES

--Explore all columns in th database
SELECT * FROM
INFORMATION_SCHEMA.COLUMNS

--And can also filter columns by table
SELECT * FROM
INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME='dim_products'

--STEP 2:(Dimention Exploration)
--Explore all countries our customer comes from
SELECT DISTINCT country
FROM gold.dim_customers

--Explore all products categories "The Major Dimentions"
SELECT DISTINCT category,subcategory,product_name
FROM gold.dim_products
ORDER BY 1,2,3                         -- ORDER BY 1,2,3 means sort by the 1st, then 2nd, then 3rd column from SELECT.

--STEP 3:(Date Exploration)
--Find earlier and older date from order_date
SELECT
MIN(order_date) AS Earlier_Date,
MAX(order_date) AS Older_Date,
--How many year of sales are available
DATEDIFF(year,MIN(order_date),MAX(order_date)) AS Order_Year,
DATEDIFF(month,MIN(order_date),MAX(order_date)) AS Order_Month
FROM gold.fact_sales

--Find the youngest and oldest customers
SELECT
MIN(birthdate) AS Youngest_age,
MAX(birthdate) AS Oldest_age,
DATEDIFF(year,MIN(birthdate),GETDATE()) AS Total_age_youngest,
DATEDIFF(year,MAX(birthdate),GETDATE()) AS Total_age_oldest
FROM gold.dim_customers

--STEP3:(Measure Exploration)
--Find the total sales
SELECT SUM(sales_amount) AS Total_sales 
FROM gold.fact_sales

--Find how many items are sold
SELECT SUM(quantity) AS Total_sales 
FROM gold.fact_sales

--Find the average selling price
SELECT AVG(price) AS Avg_Price
FROM gold.fact_sales

--Find total number of orders
SELECT COUNT(DISTINCT order_number) AS Total_Orders
FROM gold.fact_sales

--Find the total number of products
SELECT COUNT(DISTINCT product_id) AS Total_Products
FROM gold.dim_products

--Find the total number of customers
SELECT COUNT(DISTINCT customer_id) AS Total_Customers
FROM gold.dim_customers


--Find the total number of customers who palced  order
SELECT COUNT(DISTINCT customer_key) AS Total_Orders
FROM gold.fact_sales

--Generate a report that shows all metrics of business
SELECT 'Total Sales' AS Measuere_Name, SUM(sales_amount) AS Measuere_Value FROM gold.fact_sales
UNION ALL
SELECT 'Total Quantity' AS Measuere_Name,SUM(quantity) AS Measuere_Value FROM gold.fact_sales
UNION ALL
SELECT 'Total Avg' AS Measuere_Name,AVG(price) AS Measuere_Value FROM gold.fact_sales
UNION ALL
SELECT 'Total Products' AS Measuere_Name,COUNT(DISTINCT product_id) AS Measuere_Value FROM gold.dim_products
UNION ALL
SELECT 'Total Customers' AS Measuere_Name,COUNT(DISTINCT customer_id) AS Measuere_Value FROM gold.dim_customers

--STEP 4:(Magnitude Analysis)
--Find total customers by countries
SELECT country,COUNT(DISTINCT customer_id) AS [Total Customers by Country]
FROM gold.dim_customers
GROUP BY country
ORDER BY [Total Customers by Country] DESC

--Find total customers by genders
SELECT gender,COUNT(DISTINCT customer_id) AS Customer_By_Gender
FROM gold.dim_customers
GROUP BY gender
ORDER BY Customer_By_Gender DESC

--Find total products by categories
SELECT category,COUNT(DISTINCT product_id) AS Product_By_Category
FROM gold.dim_products
GROUP BY category
ORDER BY Product_By_Category DESC

--What is the average cost in each category
SELECT category,AVG(cost) AS AvgCost
FROM gold.dim_products


--What is the total revnue generated for each category
SELECT category,SUM(sales_amount) AS revnue 
FROM gold.fact_sales AS fs
INNER JOIN gold.dim_products AS p   
ON fs.product_key=p.product_key
GROUP BY category
ORDER BY category DESC

--Find total revnue is generated by each customers
select c.customer_id,c.first_name,
SUM(sales_amount) AS Total_Revnue
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_customers AS c
ON fs.customer_key=c.customer_key
GROUP BY c.customer_id,c.first_name
ORDER BY Total_Revnue DESC

--What is the distribution of sold items accross countries
SELECT country,
SUM(quantity) AS Total_Quantity
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_customers AS c
ON fs.customer_key=c.customer_key
GROUP BY country
ORDER BY country DESC 


--STEP 6:(Ranking)
--which 5 products generate the highest revnue?
SELECT TOP 5 p.product_name,SUM(fs.sales_amount) AS revnue,
ROW_NUMBER()OVER(ORDER BY SUM(fs.sales_amount)) AS Rank
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_products AS p   
ON fs.product_key=p.product_key
GROUP BY p.product_name


--What are 5 wrost performing products in terms of sales?
SELECT TOP 5 p.subcategory,SUM(fs.sales_amount) AS revnue 
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_products AS p   
ON fs.product_key=p.product_key
GROUP BY p.subcategory
ORDER BY revnue DESC

--STEP 7:(Change Over Time Analysis)
--Analyze sales performance over time(by year and month)
SELECT  FORMAT(order_date,'MMM-yyyy') AS year_month,
--year(order_date)AS Year,
--MONTH(order_date)AS Month,    -- can also use DATETRUNC(month,order_date)
SUM(sales_amount) AS Total_Amount,
COUNT(DISTINCT customer_key) AS Total_Customer,
SUM(quantity) AS Total_Quantity
FROM gold.fact_sales 
WHERE order_date IS NOT NULL
GROUP BY FORMAT(order_date,'MMM-yyyy')
ORDER BY FORMAT(order_date,'MMM-yyyy') ASC


--STEP 7:(Cumulative Analysis)
--Aggregate the data progressively over time

--Calculate the total sales per month and 
--the running total of sales over time
SELECT Month_date,Total_Sales,
SUM(Total_Sales) OVER(ORDER BY Month_date) AS Running_total_sales,
AVG(Avg_Price) OVER(ORDER BY Month_date) AS Moving_Average
FROM(
SELECT DATETRUNC(MONTH,order_date) AS Month_date,
SUM(sales_amount) AS Total_Sales,
AVG(price) AS Avg_Price
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(MONTH,order_date))t



--STEP 8:(Performance Analysis)
--Analyze the yearly performance of products by comapring their sales
--to both the average sales performance of product and previous year's sales.
WITH Yearly_Product_sales AS(
SELECT YEAR(order_date) AS Order_Year,SUM(sales_amount)AS Curent_sales,p.product_name
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_products AS p
ON fs.product_key=p.product_key
WHERE order_date IS NOT NULL
GROUP BY  YEAR(order_date),p.product_name)

SELECT Order_Year,Curent_sales,product_name,
AVG(Curent_sales) OVER(PARTITION BY product_name) AS avg_sales,
Curent_sales-AVG(Curent_sales) OVER(PARTITION BY product_name)AS avg_diff,
CASE 
    WHEN Curent_sales-AVG(Curent_sales) OVER(PARTITION BY product_name)>0 THEN 'Above Avg'
	WHEN Curent_sales-AVG(Curent_sales) OVER(PARTITION BY product_name)<0 THEN 'Below Avg'
ELSE 'Avg'
END AVG_CHANGE,
--year over year analysis
LAG(Curent_sales) OVER(PARTITION BY product_name ORDER BY Order_Year) AS py_Year,
Curent_sales-LAG(Curent_sales) OVER(PARTITION BY product_name ORDER BY Order_Year) AS diff_py,
CASE 
    WHEN Curent_sales-LAG(Curent_sales) OVER(PARTITION BY product_name ORDER BY Order_Year)>0 THEN 'Increasing'
	WHEN Curent_sales-LAG(Curent_sales) OVER(PARTITION BY product_name ORDER BY Order_Year)<0 THEN 'Decreasing'
ELSE 'No Change'
END Diff_Sales
FROM Yearly_Product_sales
ORDER BY product_name,Order_Year

--STEP 9:(Part to whole Analysis)
 --which categories contribute the most to overall sales
 WITH Category_Sales AS(
 SELECT category,SUM(sales_amount) AS Total_Sales
 FROM gold.dim_products AS p
 LEFT JOIN gold.fact_sales AS fs
 ON fs.product_key=p.product_key
 WHERE category IS NOT NULL
 GROUP BY category
)

 SELECT category,Total_Sales,
 SUM(Total_Sales) OVER() AS Overall_Sales,
 CONCAT(ROUND((CAST (Total_Sales AS FLOAT)/ SUM(Total_Sales) OVER())*100,2),'%') AS Percentage_Of_Total
 FROM Category_Sales
 ORDER BY Total_Sales DESC


 --STEP 10:(Data Segmentation)
 --segment products into cost range and count how many products falls into each segment
 WITH Product_Segment AS(
 SELECT product_key,product_name,cost,
 CASE
     WHEN cost<100 THEN 'Below 100'
	 WHEN cost BETWEEN 100 AND 500 THEN '100-500'
	 WHEN cost BETWEEN 500 AND 1000 THEN 'Below 500-1000'
 ELSE 'Above 1000'
 END cost_range
 FROM gold.dim_products)

SELECT cost_range,
COUNT(product_key) AS Total_Products
FROM Product_Segment
GROUP BY cost_range
ORDER BY Total_Products DESC

--Group customers into three segment based on thier spending behaviour.
--VIP:at least 12 month of history and spending and more than 5000
--Regular:at least 12 month of history but spending 5000 or less than
--New: lifespan less than 12 month

WITH customer_behavior AS(
SELECT customer_key,SUM(sales_amount) AS Total_sales,
MIN(order_date) AS First_Order_Date,
MAX(order_date) AS Last_Order_Date,
DATEDIFF(MONTH,MIN(order_date),MAX(order_date)) AS Customer_Lifespan
FROM gold.fact_sales
GROUP BY customer_key),

customer_segment AS(
SELECT customer_key,
Total_sales,Customer_Lifespan,
CASE 
   WHEN Customer_Lifespan>=12 AND Total_sales>5000 THEN 'VIP'
   WHEN Customer_Lifespan>=12 AND Total_sales<=5000 THEN 'Regular'
ELSE 'New'
END Customer_type
FROM customer_behavior)

SELECT
    Customer_type,
    COUNT(*) AS Total_Customers
FROM customer_segment
GROUP BY Customer_type;

--Building Customer Report
--Customer Report
--Purpose:
--This report consolidates key customer metrics and behaviors
--Highlights:
--1. Gathers essential fields such as names, ages, and transaction details.
--2. Segments customers into categories (VIP, Regular, New) and age groups.
--3. Aggregates customer-level metrics:
--total orders
--total sales
--total quantity purchased
--total products
--lifespan (in months)
--4. Calculates valuable KPIs:
--recency (months since last order)
--average order value
--average monthly spend

--Base Query:retrieve core columns from tabels
CREATE VIEW gold.customer_report AS
WITH Base_Query AS(
SELECT 
order_number,product_key,order_date,c.customer_key,sales_amount,customer_number,quantity,price,
birthdate,DATEDIFF(YEAR,birthdate,GETDATE()) AS Age,
first_name,last_name,CONCAT(first_name,' ',last_name) AS Customer_Name
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_customers AS c
ON fs.customer_key=c.customer_key
WHERE order_date IS NOT NULL ),
Customer_Aggregation AS(
--Aggregates customer-level metrics
SELECT customer_key,
customer_number,
Customer_Name,
age,
MAX(order_date) AS Last_order_date,
COUNT(DISTINCT order_number) AS Total_Orders,
SUM(sales_amount) AS Total_Sales,
SUM(quantity) AS Toatl_quantity,
COUNT(DISTINCT product_key) AS Total_products,
DATEDIFF(MONTH,MIN(order_date),MAX(order_date)) AS Customer_Lifespan
FROM Base_Query
GROUP BY customer_key,
customer_number,
Customer_Name,
age)


SELECT customer_key,
customer_number,
Customer_Name,
age,
Last_order_date,
DATEDIFF(MONTH,Last_order_date,GETDATE()) AS Receny,
CASE 
    WHEN age<20 THEN 'Under 20'
	WHEN age BETWEEN 20 AND 29 THEN  '20-29'
	WHEN age BETWEEN 30 AND 39 THEN  '30-39'
    WHEN age BETWEEN 40 AND 49 THEN  '40-49'
ELSE '50 And Above'
END age_groups,
CASE 
   WHEN Customer_Lifespan>=12 AND Total_sales>5000 THEN 'VIP'
   WHEN Customer_Lifespan>=12 AND Total_sales<=5000 THEN 'Regular'
ELSE 'New'
END Customer_type,
Total_Sales,
Total_Orders,
Toatl_quantity,
Total_products,
Customer_Lifespan,
--compute average order value
Total_Sales/Total_Orders AS avg_order_value,
CASE 
   WHEN Total_Orders=0 THEN 0
 ELSE Total_Sales/Total_Orders
END avg_order_val,
--compute average monthly spend
CASE 
    WHEN Customer_Lifespan=0 THEN Total_Sales
ELSE Total_Sales/Customer_Lifespan  
END avg_order_monthly_value
FROM Customer_Aggregation


SELECT 
Customer_type,
COUNT(customer_name) AS Total_customer,
SUM(Total_Sales)AS Total_Sales
FROM gold.customer_report
GROUP BY Customer_type
