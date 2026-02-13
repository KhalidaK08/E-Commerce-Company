------- E-Commerce Compnay ------
--- Problem statement

---- 1. Analyze the Data

/* You can analyze all the tables by describing their contents.

Task: Describe the Tables:

Customers
Products
Orders
OrderDetails
*/

use e_commerce_company;
USE `e-commerce company`;

describe Customers;
describe Products;
describe Orders;
describe OrderDetails;

------ 2. Market Segmentation Analysis
/*Identify the top 3 cities with the highest number of customers to determine key markets for targeted marketing and logistic optimization.

Hint:
Use the “Customers” Table.
Return the result table limited to top 3 locations in descending order

Output Format:
location      number_of_customers
City1           NUM
City2           NUM
City3           NUM

Note: NUM in the output format denotes a numerical value
*/

select location, count(*) as number_of_customers
from Customers
group by location
order by number_of_customers desc 
limit 3;

------- 3. Top Cities

/*As per the last query's result, Which of the cities must be focused as a part of marketing strategies?

Delhi,
Chennai,
jaipur.
*/

---- 4. Engagement Depth Analysis

/*Determine the distribution of customers by the number of orders placed. This insight will help in segmenting customers into one-time buyers, 
occasional shoppers, and regular customers for tailored marketing strategies.

Hint:
Use the “Orders” table.
Return the result table which helps you to segment customers on the basis of the number of orders in ascending order.
Consider the following:

NumberOfOrders          Terms
1                       One-Time buyer.
2-4                     Occasional Shoppers.
>4                       Regular Customers.

Output Format:

NumberOfOrders        CustomerCount
NUM                       NUM
NUM                       NUM
NUM                       NUM

Note: NUM in the output format denotes a numerical value
*/

select * from orders;

with segment_customers as
(
select customer_id, count(order_id) AS NumberOfOrders
from orders
group by customer_id
),
distribution_details as
(
    select NumberOfOrders, COUNT(*) as CustomerCount
    from segment_customers
    group by NumberOfOrders
)
 select *
    from distribution_details
    order by NumberOfOrders;
    
--- 5. Purchase High-Value Products

/*dentify products where the average purchase quantity per order is 2 but with a high total revenue, suggesting premium product trends.

Hint:
Use “OrderDetails”.
Return the result table which includes average quantity and the total revenue in descending order.
*/

select product_id, avg(quantity) AS AvgQuantity, sum(price_per_unit* quantity) as TotalRevenue
from orderdetails
group by product_id
having AvgQuantity = 2
order by TotalRevenue desc;

---- 6. Category-wise Customer Reach

/*
For each product category, calculate the unique number of customers purchasing from it. This will help understand which 
categories have wider appeal across the customer base.

Hint:
Use the “Products”, “OrderDetails” and “Orders” table.
Return the result table which will help you count the unique number of customers in descending order.
*/

SELECT 
    p.Category AS category,
    COUNT(DISTINCT o.customer_id) AS Unique_customers
FROM Products p
JOIN OrderDetails od 
    ON p.product_id = od.product_id
JOIN Orders o 
    ON od.order_id = o.order_id
GROUP BY p.Category
ORDER BY Unique_customers DESC;

----- 7. Sales Trend analysis

/*Analyze the month-on-month percentage change in total sales to identify growth trends.

Hint:
Use the “Orders” table.
Return the result table which will help you get the month (YYYY-MM), Total Sales and Percent Change of the 
total amount (Present month value- Previous month value/ Previous month value)*100.
The resulting change in percentage should be rounded to 2 decimal places.
*/

WITH sales AS (
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m') AS Month,
        SUM(total_amount) AS TotalSales
    FROM Orders
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
),
monthly_sales as
(
SELECT 
    Month,
    TotalSales, LAG(TotalSales) over(order by month) as prev_month_sales
FROM sales
)
SELECT Month, TotalSales, ROUND((TotalSales - prev_month_sales)/prev_month_sales *100,2) as
PercentChange
from monthly_sales;

----- 8. Average order-value

/*
Examine how the average order value changes month-on-month. Insights can guide pricing and promotional strategies to enhance order value.

Hint:
Use the “Orders” Table.
Return the result table which will help you get the month (YYYY-MM), Average order value and Change in the average order value (Present month value- Previous month value).
Both the resulting AvgOrderValue and ChangeInValue column should be rounded to two decimal places, with the final results ordered in descending order by ChangeInValue.
*/

with Avg_value as
(
select DATE_FORMAT(order_date, '%Y-%m') as Month,
round(avg(total_amount),2) as AvgOrderValue
from orders
group by DATE_FORMAT(order_date, '%Y-%m')
),
changed_value as
(
select Month, AvgOrderValue, lag(AvgOrderValue) over(order by month) as prev_avgvalue
from Avg_value
)
select Month, AvgOrderValue,
round((AvgOrderValue - prev_avgvalue),2) as ChangeInValue
from changed_value
order by ChangeInValue desc;

------- 9. Inventory referesh rate

/*
Based on sales data, identify products with the fastest turnover rates, suggesting high demand and the need for frequent restocking.

Hint:
Use the “OrderDetails” table.
Return the result table limited to top 5 product according to the SalesFrequency column in descending order.
*/

select product_id, count(*) as SalesFrequency 
from orderdetails
group by product_id
order by SalesFrequency desc limit 5;

--- 10. Low Engagement products

/*
List products purchased by less than 40% of the customer base, indicating potential mismatches between inventory and customer interest.

Hint:
Use the “Products”, “Orders”, “OrderDetails” and “Customers” table.
Return the result table which will help you get the product names along with the count of unique customers who belong to the lower 40% of the customer pool.
*/

select p.product_id, p.Name , COUNT(DISTINCT o.customer_id ) AS Uniquecustomercount
from Products p
join orderdetails od 
on p.product_id = od.product_id
join orders o
on od.order_id = o.order_id
group by p.product_id, p.Name
having Uniquecustomercount < (select count(*) from customers) * 0.40;

--- 11. Customer Acquisition Trends

/*
Evaluate the month-on-month growth rate in the customer base to understand the effectiveness of marketing campaigns and market expansion efforts.

Hint:
Use the “Orders” table.
Return the result table which will help you get the count of the number of customers who made the first purchase on monthly basis.
The resulting table should be ascendingly ordered according to the month.
*/

with Months_trend as
(
select customer_id , DATE_FORMAT(min(order_date), '%Y-%m') as FirstPurchaseMonth
from orders
group by customer_id
)
select FirstPurchaseMonth,
count(customer_id) as TotalNewCustomers
from Months_trend
group by FirstPurchaseMonth
order by FirstPurchaseMonth ;

---- 12. Peak Sales Period Identification

/*
Identify the months with the highest sales volume, aiding in planning for stock levels, marketing efforts, and staffing in anticipation of peak demand periods.

Hint:
Use the “Orders” table.
Return the result table which will help you get the month (YYYY-MM) and the Total sales made by the company limiting to top 3 months.
The resulting table should be in descending order suggesting the highest sales month.
*/

select DATE_FORMAT(order_date, '%Y-%m') as Month,
sum(total_amount) as TotalSales
from orders
group by DATE_FORMAT(order_date, '%Y-%m')
order by TotalSales desc 
limit 3;
