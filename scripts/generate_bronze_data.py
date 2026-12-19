from pathlib import Path
import numpy as np
import pandas as pd

RAW_DIR = Path("data/raw")
RAW_DIR.mkdir(parents=True, exist_ok=True)


def generate_ecommerce_data(seed: int = 42) -> None:
    rng = np.random.default_rng(seed)

    # 1. Customers (10.000)
    n_customers = 10_000
    cities = ["Madrid", "Barcelona", "Valencia", "Sevilla", "Bilbao", "Valladolid", "  madrid ", "barcelona"]
    customers = pd.DataFrame({
        "customer_id": [f"CUST_{i:05d}" for i in range(1, n_customers + 1)],
        "city": rng.choice(cities, size=n_customers, p=[0.25, 0.22, 0.14, 0.12, 0.10, 0.09, 0.04, 0.04]),
        "signup_date": pd.to_datetime("2024-01-01") + pd.to_timedelta(rng.integers(0, 730, size=n_customers), unit="D"),
    })

    # 2. Products (300)
    n_products = 300
    categories = ["Electronics", "Home", "Fashion", "Sports", "Books", "Beauty"]
    products = pd.DataFrame({
        "product_id": [f"PROD_{i:04d}" for i in range(1, n_products + 1)],
        "category": rng.choice(categories, size=n_products),
        "unit_price": np.round(rng.uniform(8.0, 450.0, size=n_products), 2),
    })

    # 3. orders (50.000)
    n_orders = 50_000
    statuses = ["delivered", "shipped", "cancelled", "returned"]
    order_dates = pd.to_datetime("2025-01-01") + pd.to_timedelta(rng.integers(0, 700, size=n_orders), unit="D")
    delivery_days = rng.integers(1, 12, size=n_orders)

    orders = pd.DataFrame({
        "order_id": [f"ORD_{i:06d}" for i in range(1, n_orders + 1)],
        "customer_id": rng.choice(customers["customer_id"], size=n_orders),
        "order_status": rng.choice(statuses, size=n_orders, p=[0.82, 0.06, 0.07, 0.05]),
        "order_date": order_dates,
        "delivered_date": order_dates + pd.to_timedelta(delivery_days, unit="D"),
    })
    # If the order was canceled, there is no delivery date.
    orders.loc[orders["order_status"] == "cancelled", "delivered_date"] = pd.NaT

    #  We intentionally add 50 duplicate rows so we can clean them up in Silver
    orders = pd.concat([orders, orders.sample(50, random_state=seed)], ignore_index=True)

    # 4. Order Lines (~85.000)
    n_items = 85_000
    sampled_products = products.sample(n_items, replace=True, random_state=seed).reset_index(drop=True)
    order_items = pd.DataFrame({
        "order_item_id": [f"ITEM_{i:06d}" for i in range(1, n_items + 1)],
        "order_id": rng.choice(orders["order_id"].unique(), size=n_items),
        "product_id": sampled_products["product_id"],
        "quantity": rng.integers(1, 5, size=n_items),
        "unit_price": sampled_products["unit_price"],
    })

    # Save to data/raw as a CSV file (Bronze cover)
    customers.to_csv(RAW_DIR / "customers.csv", index=False)
    products.to_csv(RAW_DIR / "products.csv", index=False)
    orders.to_csv(RAW_DIR / "orders.csv", index=False)
    order_items.to_csv(RAW_DIR / "order_items.csv", index=False)

    print(f"Bronze layer generada en {RAW_DIR.resolve()}:")
    print(f" - customers.csv:   {len(customers):,} filas")
    print(f" - products.csv:    {len(products):,} filas")
    print(f" - orders.csv:      {len(orders):,} filas")
    print(f" - order_items.csv: {len(order_items):,} filas")


if __name__ == "__main__":
    generate_ecommerce_data()