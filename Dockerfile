FROM python:3.11-slim

WORKDIR /app

# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy project files
COPY scripts/ ./scripts/
COPY ecommerce_dw/ ./ecommerce_dw/

# Run full pipeline: Bronze generation -> dbt run -> dbt test
CMD ["sh", "-c", "python scripts/generate_bronze_data.py && cd ecommerce_dw && dbt run --profiles-dir . && dbt test --profiles-dir ."]