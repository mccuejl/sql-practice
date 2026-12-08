-- Guided Exercise: TrailPeak Mini Exercises
-- Topic: JOIN and row multiplication exercises
-- Database: PostgreSQL

-- Objective: Query to determine total number of customers

SELECT 
    COUNT(*) AS total_customers
FROM customers;

-- Objective: Query to determine total number of orders

SELECT
    COUNT(*) AS total_orders
FROM orders;

-- Objective: Query to determine total number of support_tickets

SELECT
    COUNT(*) AS total_support_tickets
FROM support_tickets;

-- Objective: Query for each customer's total order
-- count and total spending, including customers
-- without orders

SELECT
    customers.customer_id,
    COUNT(orders.order_id) AS total_orders,
    COALESCE(SUM(orders.order_amount), 0)) AS total_spend
FROM customers
LEFT JOIN orders
    ON customers.customer_id = orders.customer_id
GROUP BY customers.customer_id;

-- Objective: Use LEFT JOIN to join customers, order,
-- and support_tickets. Investigate and address any
-- row multiplicaton. (The intent of this exercise
-- is to create intentional fanout to help reinforce
-- the concept.)

SELECT
    customers.customer_id,
    customers.customer_name,
    orders.order_id,
    orders.order_amount,
    support_tickets.ticket_id
FROM customers
LEFT JOIN orders 
    ON customers.customer_id = orders.customer_id
LEFT JOIN support_tickets
    ON customers.customer_id = support_tickets.customer_id;

-- Objective: Three table join to calculate order and
-- ticket count and total order amount grouped by customer.

  WITH orders_aggregated AS (
        SELECT 
            customer_id,
            COUNT(order_id) AS total_orders,
            SUM(order_amount) AS total_orders_revenue
        FROM orders
        GROUP BY customer_id
  ), 
  support_tickets_aggregated AS (
    SELECT
        customer_id,
        COUNT(ticket_id) AS total_support_tickets
    FROM support_tickets
    GROUP BY customer_id
  )
SELECT
    customers.customer_id,
    customers.customer_name,
    COALESCE(orders_aggregated.total_orders_revenue, 0) AS total_orders_revenue,
    COALESCE(orders_aggregated.total_orders, 0) AS total_orders,
    COALESCE(support_tickets_aggregated.total_support_tickets, 0) AS total_support_tickets
FROM customers
LEFT JOIN orders_aggregated
    ON customers.customer_id = orders_aggregated.customer_id
LEFT JOIN support_tickets_aggregated
    ON customers.customer_id = support_tickets_aggregated.customer_id;


-- Objective: Modify an earlier query to use COUNT(DISTINCT...)
-- for orders and support tickets to investigate how these
-- changes impact the query.

SELECT
    customers.customer_id,
    customers.customer_name,
    COUNT(DISTINCT orders.order_id),
    SUM(orders.order_amount),
    COUNT(DISTINCT support_tickets.ticket_id)
FROM customers
LEFT JOIN orders 
    ON customers.customer_id = orders.customer_id
LEFT JOIN support_tickets
    ON customers.customer_id = support_tickets.customer_id
GROUP BY customers.customer_id;

-- Objective: Write a query that summarizes the orders 
-- table by customer.

SELECT
    customer_id,
    COUNT(order_id) AS total_orders,
    SUM(order_amount) AS total_spend
FROM orders
GROUP BY customer_id;

-- Objective: Write a query that summarizes the support_tickets
-- table by customer, returning customer_id and total_tickets.

SELECT
    customer_id,
    COUNT(ticket_id) AS total_tickets
FROM support_tickets
GROUP BY customer_id;

-- Objective: Combine the above two queries, summarize
-- orders and support_tickets, using CTEs.

WITH orders_summarized AS (
    SELECT 
        customer_id,
        COUNT(order_id) AS total_orders,
        SUM(order_amount) AS total_spend
    FROM orders
    GROUP BY customer_id
),
support_tickets_summarized AS (
    SELECT
        customer_id,
        COUNT(ticket_id) AS total_tickets
    FROM support_tickets
    GROUP BY customer_id
)
SELECT
    customers.customer_id,
    COALESCE(orders_summarized.total_orders, 0) AS total_orders,
    COALESCE(orders_summarized.total_spend, 0) AS total_spend,
    COALESCE(support_tickets_summarized.total_tickets, 0) AS total_tickets
FROM customers
LEFT JOIN orders_summarized
    ON customers.customer_id = orders_summarized.customer_id
LEFT JOIN support_tickets_summarized
    ON customers.customer_id = support_tickets_summarized.customer_id;
