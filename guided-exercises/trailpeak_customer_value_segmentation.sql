-- Guided Exercise: TrailPeak Mini Exercise - Customer VALUE
-- Database: PostgreSQL
-- Objective: Provide a dataset that combines purchasing
-- activity and customer support engagement for TrailPeak
-- customers and segment customers by their value.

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
    customers.customer_name,
    COALESCE(orders_summarized.total_orders, 0) AS total_orders,
    COALESCE(orders_summarized.total_spend, 0) AS total_spend,
    COALESCE(support_tickets_summarized.total_tickets, 0) AS total_tickets,
    CASE
        WHEN orders_summarized.total_spend >= 300 THEN 'High Value'
        WHEN orders_summarized.total_spend >= 100 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM customers
LEFT JOIN orders_summarized
    ON customers.customer_id = orders_summarized.customer_id
LEFT JOIN support_tickets_summarized
    ON customers.customer_id = support_tickets_summarized.customer_id;