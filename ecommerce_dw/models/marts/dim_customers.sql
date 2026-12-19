WITH customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),

customer_orders AS (
    SELECT
        customer_id,
        COUNT(order_id) AS total_orders,
        MIN(order_date) AS first_order_date,
        MAX(order_date) AS last_order_date,
        ROUND(SUM(CASE WHEN order_status = 'delivered' THEN order_total ELSE 0 END), 2) AS lifetime_value
    FROM {{ ref('fct_orders') }}
    GROUP BY customer_id
)

SELECT
    c.customer_id,
    c.city,
    c.signup_date,
    COALESCE(co.total_orders, 0) AS total_orders,
    co.first_order_date,
    co.last_order_date,
    COALESCE(co.lifetime_value, 0.0) AS lifetime_value
FROM customers c
LEFT JOIN customer_orders co
    ON c.customer_id = co.customer_id