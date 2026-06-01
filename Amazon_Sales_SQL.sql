-- CREATE DATABASE E_Commerce_db;
-- USE e_commerce_db;

SELECT * FROM SALES_DF ORDER BY Date DESC;

# Delete Column MyUnknownColumn 
-- ALTER TABLE sales_df
-- DROP COLUMN MyUnknownColumn;

-- # Rename Order Id TO Remove Space
-- ALTER TABLE sales_df
-- RENAME COLUMN `Order ID` TO order_id,
-- RENAME COLUMN `ship-city` TO ship_city,
-- RENAME COLUMN `ship-state` TO ship_state,
-- RENAME COLUMN `ship-postal-code` TO ship_postal_code,
-- RENAME COLUMN `Courier Status` TO courier_status;

-- SET SQL_SAFE_UPDATES = 0;
-- DELETE FROM amazon_sales
-- WHERE Qty = 0;

# SELECT 
select Order_ID, Date, Category, Qty, Amount, ship_state, courier_status from sales_df ORDER BY Date;

# Analyze Returned/Cancelled Orders Percentage
# Total Order Shipped and Unshipped or Cancelled
SELECT 100 * count(CASE WHEN courier_Status='Shipped' THEN 1 END )/COUNT(*) AS Delivered
From sales_df;

# Total Order Cancelled
SELECT 100 * COUNT(CASE WHEN courier_status='Cancelled' THEN 1 END)/COUNT(*) AS Cancel
From sales_df;

# Total Order Not Shipped
SELECT 
100 - (
    (100 * COUNT(CASE WHEN Courier_Status like '%Shipped%' THEN 1 END) / COUNT(*))
    +
    (100 * COUNT(CASE WHEN Courier_Status like '%Cancelled%' THEN 1 END) / COUNT(*))
) AS Un_Shipped
FROM sales_df;

SELECT Courier_Status, 100 * count(*)/(select count(*) from sales_df) AS Status_percentage FROM sales_df 
Group by Courier_Status;

select max(amount) from sales_df;

# Which State Has Highest Sales Contribution
SELECT ship_state, 
count(ship_state) no_of_Orders,
Max(amount) Max_Amt_Per_Order,  
SUM(amount*qty) Sales_Contribution,
round(AVG(order_id)) Avg_Order,
round(AVG(amount)) Avg_Amount
from sales_df where Status = 'Shipped'
GROUP BY ship_state ;

# Which State Has Highest Sales Contribution
SELECT ship_state, 
count(DISTINCT order_id) no_of_Orders,
Max(amount) Max_Amt_Per_Order,  
SUM(amount*qty) Sales_Contribution,
round(AVG(qty)) Avg_Order,
round(AVG(amount)) Avg_Amount ,
Max(Category) Top_Product,
round(100 * (SUM(amount*qty))/ (select sum(amount*qty) from sales_df where courier_status='Shipped'), 3) Revenue_percentage
from sales_df where courier_Status = 'Shipped'
GROUP BY Ship_State
ORDER BY Revenue_percentage DESC , ship_State;

# Which City Has Highest Sales Contribution
SELECT ship_city,
count(DISTINCT order_id) no_of_Orders,
Max(amount) Max_Amt_Per_Order,  
SUM(amount*qty) Sales_Contribution,
round(AVG(qty)) Avg_Order,
round(AVG(amount)) Avg_Amount ,
Max(Category) Top_Product,
round(100 * (SUM(amount*qty))/ (select sum(amount*qty) from sales_df where courier_status='Shipped'), 3) Revenue_percentage
from sales_df where courier_Status = 'Shipped'
GROUP BY Ship_city
ORDER BY Revenue_percentage DESC , Ship_city;

# Daily Amazon Sales Performance Analysis
SELECT Date,
COUNT(order_id) total_order,
SUM(Qty) total_quant_sold,
SUM(Amount*QTY) Total_Revenue,
COUNT(CASE WHEN Courier_status = 'Cancelled' THEN 1 END) Cancel_order,
100 * COUNT(CASE WHEN Courier_Status='Cancelled' THEN 1 END)/count(Courier_Status) Cancel_percentage,
100 * COUNT(CASE WHEN Courier_Status='Shipped' THEN 1 END)/count(Courier_Status) Shipped_percentage
FROM sales_df 
GROUP BY date;

# Compare Product Categories with Courier Performance
SELECT Category,
COUNT(Order_id) Total_Order,
SUM(qty*Amount) Total_Revenue,
COUNT(CASE WHEN Courier_Status='Shipped' THEN 1 END) Shipped_Order,
COUNT(CASE WHEN Courier_Status='Cancelled' THEN 1 END) Cancelled_Order,
ROUND(100* COUNT(CASE WHEN Courier_Status='Shipped' THEN 1 END) / (SELECT count(courier_status) from sales_df where Courier_Status='Shipped'), 3) Shipped_Percentage,
ROUND(100* COUNT(CASE WHEN Courier_Status='Cancelled' THEN 1 END) / (SELECT count(courier_status) from sales_df where Courier_Status='Cancelled'), 3) Cancelled_Percentage
FROM Sales_df
Group By Category Order By Category ;


# Running Revenue Growth Over Time (Rolling Sales Analysis)
WITH CTE_data AS
(SELECT Date,
SUM(QTY*Amount) Daily_Revenue,
SUM(SUM(QTY*Amount)) OVER (ORDER BY DATE) Cumulative_Revenue,
SUM(SUM(QTY)) OVER (ORDER BY DATE) Cumulative_QTY_Sold,
SUM(COUNT(CASE WHEN Courier_Status='Shipped' THEN Order_id END)) OVER (ORDER BY Date) Running_Shipped_Order
FROM Sales_df 
Group BY Date)
Select Date, Daily_Revenue, Cumulative_Revenue from CTE_data;

# Tempory Table
CREATE TEMPORARY TABLE Temp_Table
(Date Date,
Daily_Revenue Float,
Cumulative_Revenue Float,
Cumulative_QTY_Sold INT,
Running_Shipped_Order INT);

INSERT INTO Temp_Table
SELECT Date,
SUM(QTY*Amount) Daily_Revenue,
SUM(SUM(QTY*Amount)) OVER (PARTITION BY DATE) Cumulative_Revenue,
SUM(SUM(QTY)) OVER (PARTITION BY DATE) Cumulative_QTY_Sold,
SUM(COUNT(CASE WHEN Courier_Status='Shipped' THEN Order_id END)) OVER (ORDER BY Date) Running_Shipped_Order
FROM Sales_df 
Group BY Date;

SELECT * FROM Temp_Table;

Drop TEMPORARY TABLE IF EXISTS Temp_Table;

-- Date
-- Total Orders
-- Total Revenue
-- Total Quantity Sold
-- Cancelled Orders
-- Shipped Orders
-- Cancellation Percentage
-- Revenue Growth
-- Running Revenue

# Create View for later Visulization
CREATE VIEW for_visulization AS
SELECT Category,
DATE,
COUNT(Order_id) Total_Orders,
SUM(QTY*Amount) Total_Revenue,
SUM(QTY) Total_QTY_Sold,
COUNT(CASE WHEN Courier_Status = 'Cancelled' THEN 1 END) Cancelled_Order,
COUNT(CASE WHEN Courier_Status = 'Shipped' THEN 1 END) Shipped_Order,
ROUND(100 *COUNT(CASE WHEN Courier_Status = 'Cancelled' THEN 1 END) / (SELECT COUNT(Courier_Status) from sales_df)) Cancelled_Percentage,
SUM(SUM(QTY*Amount)) OVER (ORDER BY DATE) Running_Revenue,
LAG(SUM(QTY*Amount)) OVER (ORDER BY DATE) Revenue_Growth
FROM Sales_df Group by Category;

select * From for_visulization;

DROP VIEW IF Exists for_visulization;
