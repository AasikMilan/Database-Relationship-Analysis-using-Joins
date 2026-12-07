USE ecommerce_db;
SET SQL_SAFE_UPDATES = 0;

-- INNER JOIN
SELECT c.Customer_Name, c.Email, o.Order_ID, o.Order_Date, o.Total_Amount, o.Order_Status
FROM customers c
INNER JOIN orders o ON c.Customer_ID = o.Customer_ID
ORDER BY c.Customer_Name;

SELECT o.Order_ID, o.Order_Date, o.Total_Amount, p.Payment_ID, p.Payment_Mode, p.Payment_Status, p.Transaction_Amount
FROM orders o
INNER JOIN payments p ON o.Order_ID = p.Order_ID
ORDER BY o.Order_ID;

SELECT c.Customer_Name, o.Order_ID, p.Product_Name, od.Quantity, od.Price, (od.Quantity * od.Price) AS Line_Total
FROM customers c
INNER JOIN orders o ON c.Customer_ID = o.Customer_ID
INNER JOIN order_details od ON o.Order_ID = od.Order_ID
INNER JOIN products p ON od.Product_ID = p.Product_ID
ORDER BY c.Customer_Name, o.Order_ID;

-- LEFT JOIN
SELECT c.Customer_ID, c.Customer_Name, o.Order_ID, o.Total_Amount, o.Order_Status
FROM customers c
LEFT JOIN orders o ON c.Customer_ID = o.Customer_ID
ORDER BY c.Customer_Name;

SELECT c.Customer_ID, c.Customer_Name, c.Email
FROM customers c
LEFT JOIN orders o ON c.Customer_ID = o.Customer_ID
WHERE o.Order_ID IS NULL;

SELECT p.Product_ID, p.Product_Name, p.Price, COALESCE(SUM(od.Quantity), 0) AS Total_Sold
FROM products p
LEFT JOIN order_details od ON p.Product_ID = od.Product_ID
GROUP BY p.Product_ID, p.Product_Name, p.Price
ORDER BY Total_Sold DESC, p.Product_Name;

-- RIGHT JOIN
SELECT o.Order_ID, o.Order_Date, o.Total_Amount, o.Order_Status, c.Customer_Name, c.Email
FROM customers c
RIGHT JOIN orders o ON c.Customer_ID = o.Customer_ID
ORDER BY o.Order_ID;

SELECT o.Order_ID, o.Order_Date, o.Total_Amount, o.Customer_ID
FROM customers c
RIGHT JOIN orders o ON c.Customer_ID = o.Customer_ID
WHERE c.Customer_ID IS NULL;

SELECT p.Payment_ID, p.Payment_Mode, p.Payment_Status, p.Transaction_Amount, o.Order_ID, o.Order_Date, o.Total_Amount
FROM orders o
RIGHT JOIN payments p ON o.Order_ID = p.Order_ID
ORDER BY p.Payment_ID;

-- Complete Order Report
SELECT c.Customer_Name AS Customer, p.Product_Name AS Product, od.Quantity AS Quantity, o.Order_Date AS Order_Date, o.Total_Amount AS Amount, pay.Payment_Status AS Payment_Status
FROM customers c
INNER JOIN orders o ON c.Customer_ID = o.Customer_ID
INNER JOIN order_details od ON o.Order_ID = od.Order_ID
INNER JOIN products p ON od.Product_ID = p.Product_ID
INNER JOIN payments pay ON o.Order_ID = pay.Order_ID
ORDER BY o.Order_ID, p.Product_Name;

-- Customer Purchase History
SELECT c.Customer_Name, p.Product_Name, od.Quantity, od.Price, o.Order_Date
FROM customers c
INNER JOIN orders o ON c.Customer_ID = o.Customer_ID
INNER JOIN order_details od ON o.Order_ID = od.Order_ID
INNER JOIN products p ON od.Product_ID = p.Product_ID
ORDER BY c.Customer_Name, o.Order_Date;

SELECT c.Customer_Name, ROUND(SUM(od.Quantity * od.Price), 2) AS Total_Spent
FROM customers c
INNER JOIN orders o ON c.Customer_ID = o.Customer_ID
INNER JOIN order_details od ON o.Order_ID = od.Order_ID
GROUP BY c.Customer_ID, c.Customer_Name
ORDER BY Total_Spent DESC;

SELECT c.Customer_Name, COUNT(DISTINCT o.Order_ID) AS Total_Orders
FROM customers c
INNER JOIN orders o ON c.Customer_ID = o.Customer_ID
GROUP BY c.Customer_ID, c.Customer_Name
ORDER BY Total_Orders DESC;

SELECT c.Customer_Name, o.Order_ID, o.Order_Date, o.Total_Amount, o.Order_Status
FROM customers c
INNER JOIN orders o ON c.Customer_ID = o.Customer_ID
WHERE o.Order_Date = (SELECT MAX(o2.Order_Date) FROM orders o2 WHERE o2.Customer_ID = c.Customer_ID)
ORDER BY o.Order_Date DESC;

-- Report 1: Customer Order Report
SELECT c.Customer_Name, o.Order_ID, o.Order_Date, o.Order_Status
FROM customers c
INNER JOIN orders o ON c.Customer_ID = o.Customer_ID
ORDER BY o.Order_Date DESC;

-- Report 2: Sales Report
SELECT p.Product_Name, SUM(od.Quantity) AS Quantity_Sold, ROUND(SUM(od.Quantity * od.Price), 2) AS Total_Revenue
FROM products p
INNER JOIN order_details od ON p.Product_ID = od.Product_ID
GROUP BY p.Product_ID, p.Product_Name
ORDER BY Total_Revenue DESC;

-- Report 3: Payment Analysis Report
SELECT Payment_Mode, COUNT(*) AS Total_Transactions,
       SUM(CASE WHEN Payment_Status = 'Success' THEN 1 ELSE 0 END) AS Successful_Payments,
       SUM(CASE WHEN Payment_Status = 'Pending' THEN 1 ELSE 0 END) AS Pending_Payments,
       ROUND(SUM(CASE WHEN Payment_Status = 'Success' THEN Transaction_Amount ELSE 0 END), 2) AS Successful_Value
FROM payments
GROUP BY Payment_Mode
ORDER BY Total_Transactions DESC;

-- Report 4: Customer Purchase Analysis
SELECT c.Customer_Name, COUNT(DISTINCT o.Order_ID) AS Orders, SUM(od.Quantity) AS Items_Purchased, ROUND(SUM(od.Quantity * od.Price), 2) AS Total_Spent
FROM customers c
INNER JOIN orders o ON c.Customer_ID = o.Customer_ID
INNER JOIN order_details od ON o.Order_ID = od.Order_ID
GROUP BY c.Customer_ID, c.Customer_Name
ORDER BY Total_Spent DESC
LIMIT 5;

SELECT c.Customer_Name, COUNT(o.Order_ID) AS Order_Count
FROM customers c
INNER JOIN orders o ON c.Customer_ID = o.Customer_ID
GROUP BY c.Customer_ID, c.Customer_Name
HAVING COUNT(o.Order_ID) = (SELECT MAX(cnt) FROM (SELECT COUNT(*) AS cnt FROM orders GROUP BY Customer_ID) AS t);

SELECT c.Customer_Name, ROUND(SUM(od.Quantity * od.Price), 2) AS Total_Spent
FROM customers c
INNER JOIN orders o ON c.Customer_ID = o.Customer_ID
INNER JOIN order_details od ON o.Order_ID = od.Order_ID
GROUP BY c.Customer_ID, c.Customer_Name
ORDER BY Total_Spent DESC
LIMIT 1;