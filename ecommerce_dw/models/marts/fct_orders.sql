WITH orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),

order_items_agg AS (
    SELECT
        order_id,
        COUNT(order_item_id) AS items_count,
        SUM(quantity) AS total_units,
        ROUND(SUM(line_total), 2) AS order_total
    FROM {{ ref('stg_order_items') }}
    GROUP BY order_id
)

SELECT
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_date,
    o.delivered_date,
    DATEDIFF('day', o.order_date, o.delivered_date) AS delivery_days,
    COALESCE(oi.items_count, 0) AS items_count,
    COALESCE(oi.total_units, 0) AS total_units,
    COALESCE(oi.order_total, 0.0) AS order_total
FROM orders o
LEFT JOIN order_items_agg oi
    ON o.order_id = oi.order_id