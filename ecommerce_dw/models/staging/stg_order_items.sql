WITH source AS (
    SELECT * FROM read_csv_auto('../data/raw/order_items.csv')
)
    SELECT
    order_item_id,
    order_id,
    product_id,
    CAST(quantity AS INTEGER) AS quantity,
    CAST(unit_price AS DOUBLE) AS unit_price,
    ROUND(quantity * unit_price, 2) AS line_total
FROM source