WITH products AS (
    SELECT * FROM {{ ref('stg_products') }}
),

product_orders AS(
    SELECT
    product_id,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(line_total), 2) AS total_revenue
    FROM {{ ref('stg_order_items') }}
    GROUP BY product_id
)
SELECT
p.product_id,
p.category,
p.unit_price,
COALESCE(po.total_units_sold, 0) AS total_units_sold,
COALESCE(po.total_revenue, 0.0) AS total_revenue
FROM products p
LEFT JOIN stg_products co 
ON p.product_id = co.product_id
LEFT JOIN product_orders po
ON p.product_id = po.product_id

