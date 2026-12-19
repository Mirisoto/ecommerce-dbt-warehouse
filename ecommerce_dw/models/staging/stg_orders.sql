WITH source AS (
    SELECT * FROM read_csv_auto('../data/raw/orders.csv')
),

deduplicated AS (
    SELECT
        order_id,
        customer_id,
        LOWER(TRIM(order_status)) AS order_status,
        CAST(order_date AS DATE) AS order_date,
        CAST(delivered_date AS DATE) AS delivered_date,
        ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_date) AS rn
    FROM source
)

SELECT
    order_id,
    customer_id,
    order_status,
    order_date,
    delivered_date
FROM deduplicated
WHERE rn = 1