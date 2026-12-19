WITH source AS (
    SELECT * FROM read_csv_auto('../data/raw/customers.csv')
)

SELECT
    customer_id,
    -- Remove spaces and capitalize the first letter
    UPPER(LEFT(TRIM(city), 1)) || LOWER(SUBSTRING(TRIM(city), 2)) AS city,
    CAST(signup_date AS DATE) AS signup_date
FROM source