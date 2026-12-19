WITH source AS (
   SELECT * FROM read_csv_auto('../data/raw/products.csv')
)
    SELECT 
    product_id,
    TRIM(category) AS category,
    CAST(unit_price AS DOUBLE) AS unit_price
    FROM source

