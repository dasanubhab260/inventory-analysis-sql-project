# Inventory Forecasting SQL Database

-- This project is a sample SQL database and query collection designed for inventory management, sales analysis, and replenishment forecasting. Built to demonstrate SQL skills from beginner to advanced level.

## What's Included

-- MySQL database schema (products, sales, inventory, suppliers, replenishment orders)
-- Sample data inserts
-- SQL queries from basic SELECT to advanced (JOINs, aggregation, window functions, CTEs)
-- Use case queries: stockout detection, reorder analysis, average sales, cumulative sales
-- Demo data for testing in MySQL Workbench, phpMyAdmin, or other MySQL environments

## Project Use Cases

-- Identify products below reorder point
-- Calculate average daily sales
-- Estimate stockout risk
-- Analyze sales performance
-- Monitor inventory KPIs
-- Build SQL data source for BI dashboards

## How to Use

-- 1. Clone/download this repository
-- 2. Run `inventory_management.sql` in your MySQL environment to create schema & load data
-- 3. Execute queries in `queries.sql` or write your own

## Tech Stack

-- MySQL
-- SQL (ANSI)


CREATE DATABASE inventory_management;
USE inventory_management;

-- Products table
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50)
);

-- Sales table
CREATE TABLE sales (
    sale_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    sale_date DATE,
    quantity_sold INT,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Inventory table
CREATE TABLE inventory (
    product_id INT PRIMARY KEY,
    current_stock INT,
    reorder_point INT,
    safety_stock INT,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Suppliers table
CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY,
    supplier_name VARCHAR(100),
    lead_time_days INT
);

-- Replenishment orders table
CREATE TABLE replenishment_orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    order_date DATE,
    quantity_ordered INT,
    supplier_id INT,
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

-- INSERTING DATA ___

-- Products
INSERT INTO products VALUES
(1, 'Wireless Mouse', 'Electronics'),
(2, 'Laptop Stand', 'Accessories'),
(3, 'Bluetooth Speaker', 'Electronics');

-- Sales
INSERT INTO sales (product_id, sale_date, quantity_sold) VALUES
(1, '2025-05-01', 20),
(1, '2025-05-02', 25),
(2, '2025-05-01', 10),
(2, '2025-05-02', 12),
(3, '2025-05-01', 15),
(3, '2025-05-02', 18);

-- Inventory
INSERT INTO inventory VALUES
(1, 150, 50, 20),
(2, 80, 30, 10),
(3, 100, 40, 15);

-- Suppliers
INSERT INTO suppliers VALUES
(1, 'Tech Supplier Inc.', 7),
(2, 'Accessory Hub', 5);

-- Replenishment Orders
INSERT INTO replenishment_orders (product_id, order_date, quantity_ordered, supplier_id) VALUES
(1, '2025-04-25', 200, 1),
(2, '2025-04-20', 100, 2);


-- Select all records from a table:

SELECT * FROM products;

SELECT product_name, category FROM products;

SELECT product_name, category FROM products
WHERE category = 'Electronics';

SELECT product_id, current_stock FROM inventory
ORDER BY current_stock ASC;

--  Total units sold per product

SELECT product_id, SUM(quantity_sold) AS total_units_sold
FROM sales
GROUP BY product_id;

--  show product name instead of ID

SELECT p.product_name, s.sale_date, s.quantity_sold
FROM sales s
JOIN products p ON s.product_id = p.product_id;

-- Products with more than 30 units sold total

SELECT product_id, SUM(quantity_sold) AS total_sold
FROM sales
GROUP BY product_id
HAVING total_sold > 30;

--  Shows product status (needs reorder or not).

SELECT product_name,
       current_stock,
       CASE
         WHEN current_stock <= reorder_point THEN 'Needs Reorder'
         ELSE 'Stock OK'
       END AS stock_status
FROM inventory
JOIN products ON inventory.product_id = products.product_id;

--  Total sales + current stock per product. 

SELECT p.product_name,
       SUM(s.quantity_sold) AS total_sales,
       i.current_stock
FROM sales s
JOIN products p ON s.product_id = p.product_id
JOIN inventory i ON s.product_id = i.product_id
GROUP BY p.product_name, i.current_stock;

--  Rank sales from newest to oldest per product.

SELECT *,
       ROW_NUMBER() OVER (PARTITION BY product_id 
       ORDER BY sale_date DESC) AS sale_rank
FROM sales;

--  Define an intermediate table

WITH product_sales AS (
  SELECT product_id, SUM(quantity_sold) AS total_sales
  FROM sales
  GROUP BY product_id
)
SELECT p.product_name, ps.total_sales
FROM product_sales ps
JOIN products p ON ps.product_id = p.product_id;

-- products needing reorder OR with high sales.

SELECT product_name, 'Inventory' AS source
FROM products
WHERE product_id IN (SELECT product_id FROM inventory WHERE current_stock < reorder_point)
UNION
SELECT product_name, 'Sales' AS source
FROM products
WHERE product_id IN (SELECT product_id FROM sales WHERE quantity_sold > 20);

-- Shows cumulative sales over time for each product.

SELECT product_id,
       sale_date,
       quantity_sold,
       SUM(quantity_sold) OVER (PARTITION BY product_id ORDER BY sale_date) AS cumulative_sales
FROM sales;

