-- Fails if any order has a negative total amount or negative delivery duration
SELECT
    order_id,
    order_total,
    delivery_days
FROM {{ ref('fct_orders') }}
WHERE order_total < 0
   OR delivery_days < 0