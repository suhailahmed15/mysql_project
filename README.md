# mysql_project

E-Commerce Database Management System

This project is a MySQL-based E-Commerce Database Management System designed to manage customers, products, categories, orders, order items, and payments.

The database demonstrates the implementation of a real-world e-commerce system using relational database concepts, including primary keys, foreign keys, constraints, joins, aggregate functions, subqueries, views, and many-to-many relationships.

Features
Customer management
Product and category management
Order and order-item management
Payment tracking
Product stock management
Order status tracking
Revenue calculation
Best-selling product analysis
Customer order analysis
Identification of products that have never been ordered
Detection of orders without payment records
Reusable VIEW for order summaries
SQL queries using JOIN, GROUP BY, ORDER BY, SUM, COUNT, AVG, and subqueries
Database Structure

The database consists of six main tables:

Customers – Stores customer information.
Categories – Stores product categories.
Products – Stores product details, pricing, and stock.
Orders – Stores customer orders and their status.
Order_Items – Connects orders with products and stores quantity and unit price.
Payments – Stores payment information for orders.
Relationships
One customer can have multiple orders.
One order can contain multiple products.
One product can appear in multiple orders.
order_items acts as a junction table between orders and products.
One category can contain multiple products.
An order can have associated payment records.
SQL Concepts Demonstrated

This project covers the following MySQL concepts:

DDL
├── CREATE DATABASE
├── CREATE TABLE
└── CREATE VIEW


DML
├── INSERT
└── UPDATE


Queries
├── SELECT
├── WHERE
├── ORDER BY
├── GROUP BY
├── JOIN
├── LEFT JOIN
├── Aggregate Functions
└── Subqueries


Constraints
├── PRIMARY KEY
├── FOREIGN KEY
├── NOT NULL
├── UNIQUE
├── DEFAULT
└── CHECK
Example Analysis

The project includes queries to answer common business questions such as:

Which customers are from Karachi?
Which products cost less than 1000?
How many products are available in each category?
How many orders has each customer placed?
What is the total value of each order?
What is the overall revenue excluding cancelled orders?
Which product has sold the most units?
Which products have never been ordered?
Which orders do not have a payment record?
Technologies Used
MySQL
SQL
Relational Database Management System (RDBMS)
Purpose

The main purpose of this project is to practice and demonstrate SQL and relational database design skills by building a realistic e-commerce database and performing business-oriented data analysis using SQL queries.
