use project_orders;

-- 1. What are the top 10 aisles with the highest number of products?

SELECT
    a.aisle,
    COUNT(p.product_id) AS total_products
FROM aisles a
JOIN products p
    ON a.aisle_id = p.aisle_id
GROUP BY a.aisle_id, a.aisle
ORDER BY total_products DESC
LIMIT 10;

-- 2. How many unique departments are there in the dataset?

SELECT
    COUNT(DISTINCT department_id) AS total_departments
FROM departments;

-- 3. What is the distribution of products across departments?

SELECT
    d.department,
    COUNT(p.product_id) AS total_products,
    ROUND(
        COUNT(p.product_id) * 100.0 /
        (SELECT COUNT(*) FROM products), 2
    ) AS product_percentage
FROM departments d
JOIN products p
    ON d.department_id = p.department_id
GROUP BY d.department_id, d.department
ORDER BY total_products DESC;

show tables;

DESCRIBE order_product_train;


-- 4. What are the top 10 products with the highest reorder rates?

SELECT COUNT(*)
FROM order_products_train;

SELECT
    product_id,
    COUNT(*) AS total_orders,
    SUM(reordered) AS total_reorders
FROM order_products_train
GROUP BY product_id
LIMIT 10;

SELECT
    p.product_id,
    p.product_name,
    t.total_orders,
    t.total_reorders,
    ROUND(
        (t.total_reorders * 100.0) / t.total_orders, 2
    ) AS reorder_rate
FROM (
    SELECT
        product_id,
        COUNT(*) AS total_orders,
        SUM(reordered) AS total_reorders
    FROM order_products_train
    GROUP BY product_id
) AS t
JOIN products p
    ON t.product_id = p.product_id
ORDER BY
    reorder_rate DESC,
    total_reorders DESC
LIMIT 10;

-- 5. How many unique users have placed orders in the dataset?

SELECT
    COUNT(DISTINCT user_id) AS total_unique_users
FROM orders;

-- 6. What is the average number of days between orders for each user?

SELECT
    user_id,
    ROUND(AVG(days_since_prior_order), 2)
        AS average_days_between_orders
FROM orders
WHERE days_since_prior_order IS NOT NULL
GROUP BY user_id
ORDER BY average_days_between_orders;

-- 7. What are the peak hours of order placement during the day?

SELECT
    order_hour_of_day,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY order_hour_of_day
ORDER BY total_orders DESC;

-- 8. How does order volume vary by day of the week?

SELECT
    order_dow AS day_number,
    CASE order_dow
        WHEN 0 THEN 'Sunday'
        WHEN 1 THEN 'Monday'
        WHEN 2 THEN 'Tuesday'
        WHEN 3 THEN 'Wednesday'
        WHEN 4 THEN 'Thursday'
        WHEN 5 THEN 'Friday'
        WHEN 6 THEN 'Saturday'
    END AS day_name,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY order_dow
ORDER BY order_dow;

-- 9. What are the top 10 most ordered products?

SELECT
    t.product_id,
    p.product_name,
    t.total_orders
FROM (
    SELECT
        product_id,
        COUNT(*) AS total_orders
    FROM order_products_train
    GROUP BY product_id
    ORDER BY total_orders DESC
    LIMIT 10
) AS t
JOIN products p
    ON t.product_id = p.product_id
ORDER BY t.total_orders DESC;

-- 10. How many users have placed orders in each department?

SELECT
    d.department,
    COUNT(DISTINCT o.user_id) AS total_users
FROM order_products_train op
STRAIGHT_JOIN orders o
    ON op.order_id = o.order_id
STRAIGHT_JOIN products p
    ON op.product_id = p.product_id
STRAIGHT_JOIN departments d
    ON p.department_id = d.department_id
GROUP BY
    d.department_id,
    d.department
ORDER BY total_users DESC;

-- 11. What is the average number of products per order?

SELECT
    ROUND(AVG(product_count), 2) AS average_products_per_order
FROM (
    SELECT
        order_id,
        COUNT(product_id) AS product_count
    FROM order_products_train
    GROUP BY order_id
) AS order_summary;

-- 12. What are the most reordered products in each department?

SELECT
    d.department,
    p.product_name,
    r.total_reorders
FROM (
    SELECT
        product_id,
        SUM(reordered) AS total_reorders
    FROM order_products_train
    GROUP BY product_id
) r
JOIN products p
    ON r.product_id = p.product_id
JOIN departments d
    ON p.department_id = d.department_id
ORDER BY
    d.department,
    r.total_reorders DESC;
    
-- 13. How many products have been reordered more than once?

SELECT
    COUNT(*) AS products_reordered_more_than_once
FROM (
    SELECT
        product_id
    FROM order_products_train
    GROUP BY product_id
    HAVING SUM(reordered) > 1
) AS reordered_products; 

-- 14. What is the average number of products added to the cart per order?

SELECT
    ROUND(AVG(products_added), 2) AS average_products_added_to_cart
FROM (
    SELECT
        order_id,
        COUNT(product_id) AS products_added
    FROM order_products_train
    GROUP BY order_id
) AS cart_summary; 

-- 15. How does the number of orders vary by hour of the day?

SELECT
    order_hour_of_day,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY order_hour_of_day
ORDER BY order_hour_of_day;  

-- 16. What is the distribution of order sizes (number of products per order)?

SELECT
    product_count AS products_per_order,
    COUNT(*) AS number_of_orders
FROM (
    SELECT
        order_id,
        COUNT(product_id) AS product_count
    FROM order_products_train
    GROUP BY order_id
) AS order_sizes
GROUP BY product_count
ORDER BY product_count;

-- 17. What is the average reorder rate for products in each aisle?

SELECT
    a.aisle,
    ROUND(
        SUM(r.total_reorders) * 100.0 /
        SUM(r.total_orders), 2
    ) AS average_reorder_rate
FROM (
    SELECT
        product_id,
        COUNT(*) AS total_orders,
        SUM(reordered) AS total_reorders
    FROM order_products_train
    GROUP BY product_id
) r
JOIN products p
    ON r.product_id = p.product_id
JOIN aisles a
    ON p.aisle_id = a.aisle_id
GROUP BY a.aisle_id, a.aisle
ORDER BY average_reorder_rate DESC;

-- 18. How does the average order size vary by day of the week?

SELECT
    o.order_dow,
    CASE o.order_dow
        WHEN 0 THEN 'Sunday'
        WHEN 1 THEN 'Monday'
        WHEN 2 THEN 'Tuesday'
        WHEN 3 THEN 'Wednesday'
        WHEN 4 THEN 'Thursday'
        WHEN 5 THEN 'Friday'
        WHEN 6 THEN 'Saturday'
    END AS day_name,
    ROUND(AVG(s.product_count), 2) AS average_order_size
FROM orders o
JOIN (
    SELECT
        order_id,
        COUNT(product_id) AS product_count
    FROM order_products_train
    GROUP BY order_id
) AS s
    ON o.order_id = s.order_id
GROUP BY o.order_dow
ORDER BY o.order_dow;

-- 19. What are the top 10 users with the highest number of orders?

SELECT
    user_id,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY user_id
ORDER BY total_orders DESC
LIMIT 10;

-- 20. How many products belong to each aisle and department?

SELECT
    d.department,
    a.aisle,
    COUNT(p.product_id) AS total_products
FROM products p
JOIN aisles a
    ON p.aisle_id = a.aisle_id
JOIN departments d
    ON p.department_id = d.department_id
GROUP BY
    d.department_id,
    d.department,
    a.aisle_id,
    a.aisle
ORDER BY
    d.department,
    total_products DESC;

-- Customer Purchasing Behavior Analysis
    
SELECT
    user_id,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY user_id
ORDER BY total_orders DESC
LIMIT 10;

-- Analyze average time between customer purchases

SELECT
    ROUND(AVG(days_since_prior_order), 2)
        AS average_days_between_orders
FROM orders
WHERE days_since_prior_order IS NOT NULL;

-- Identify the most popular shopping hours

SELECT
    order_hour_of_day,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY order_hour_of_day
ORDER BY total_orders DESC;

-- Analyze customer purchasing behavior by day of the week

SELECT
    CASE order_dow
        WHEN 0 THEN 'Sunday'
        WHEN 1 THEN 'Monday'
        WHEN 2 THEN 'Tuesday'
        WHEN 3 THEN 'Wednesday'
        WHEN 4 THEN 'Thursday'
        WHEN 5 THEN 'Friday'
        WHEN 6 THEN 'Saturday'
    END AS day_name,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY order_dow
ORDER BY total_orders DESC;

-- Analyze average products purchased by each customer

SELECT
    o.user_id,
    ROUND(AVG(product_count), 2) AS avg_products_per_order
FROM orders o
JOIN (
    SELECT
        order_id,
        COUNT(product_id) AS product_count
    FROM order_products_train
    GROUP BY order_id
) op
    ON o.order_id = op.order_id
GROUP BY o.user_id
ORDER BY avg_products_per_order DESC
LIMIT 10;

-- merging tables

SELECT
    o.order_id,
    o.user_id,
    o.order_number,
    o.order_dow,
    o.order_hour_of_day,
    op.product_id,
    op.add_to_cart_order,
    op.reordered,
    p.product_name,
    a.aisle,
    d.department
FROM orders o
JOIN order_products_train op
    ON o.order_id = op.order_id
JOIN products p
    ON op.product_id = p.product_id
JOIN aisles a
    ON p.aisle_id = a.aisle_id
JOIN departments d
    ON p.department_id = d.department_id;

-- merging all SQL queries

USE project_orders;

SELECT
    o.order_id,
    o.user_id,
    o.order_number,
    o.order_dow,
    o.order_hour_of_day,
    op.product_id,
    op.add_to_cart_order,
    op.reordered,
    p.product_name,
    a.aisle,
    d.department
FROM orders o
JOIN order_products_train op
    ON o.order_id = op.order_id
JOIN products p
    ON op.product_id = p.product_id
JOIN aisles a
    ON p.aisle_id = a.aisle_id
JOIN departments d
    ON p.department_id = d.department_id;