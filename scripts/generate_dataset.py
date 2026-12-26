
import pandas as pd
import numpy as np
from pathlib import Path

# 1. Project configuration
rng = np.random.default_rng(42)

TOTAL_RECORDS = 100000
UNIQUE_RECORDS = 99500
TOTAL_CUSTOMERS = 5000
TOTAL_PRODUCTS = 200

BASE_DIR = Path(__file__).resolve().parent.parent
OUTPUT_PATH = BASE_DIR / "data" / "raw" / "retail_sales_raw.csv"

OUTPUT_PATH.parent.mkdir(parents=True, exist_ok=True)

# 2. Define product categories and price ranges
catalog = {
    "Electronics": {
        "Mobile Accessories": (200, 5000),
        "Laptops": (25000, 90000),
        "Headphones": (500, 8000),
        "Smartphones": (8000, 60000)
    },
    "Clothing": {
        "Shirts": (400, 2500),
        "Jeans": (700, 3500),
        "Footwear": (500, 5000),
        "Jackets": (1000, 6000)
    },
    "Home & Kitchen": {
        "Cookware": (300, 5000),
        "Furniture": (2000, 30000),
        "Home Decor": (200, 4000),
        "Appliances": (1500, 25000)
    },
    "Grocery": {
        "Snacks": (20, 300),
        "Beverages": (30, 500),
        "Staples": (50, 1000),
        "Personal Care": (50, 1500)
    },
    "Sports": {
        "Fitness Equipment": (500, 15000),
        "Cricket": (300, 8000),
        "Football": (300, 4000),
        "Sportswear": (400, 3500)
    }
}

# 3. Create a product master
products = []

for category, subcategories in catalog.items():
    for subcategory, price_range in subcategories.items():
        for variant in range(1, 11):
            price = round(
                rng.uniform(*price_range), 2
            )

            cost = round(
                price * rng.uniform(0.55, 0.85), 2
            )

            products.append({
                "product_id": f"P{len(products) + 1:04d}",
                "product_name": f"{subcategory} Model {variant}",
                "category": category,
                "sub_category": subcategory,
                "unit_price": price,
                "cost_price": cost
            })

products_df = pd.DataFrame(products)

# 4. Define geographical locations
locations = [
    ("West", "Maharashtra", "Pune"),
    ("West", "Maharashtra", "Mumbai"),
    ("West", "Gujarat", "Ahmedabad"),
    ("South", "Karnataka", "Bengaluru"),
    ("South", "Telangana", "Hyderabad"),
    ("South", "Tamil Nadu", "Chennai"),
    ("South", "Kerala", "Kochi"),
    ("North", "Delhi", "New Delhi"),
    ("North", "Punjab", "Ludhiana"),
    ("North", "Rajasthan", "Jaipur"),
    ("East", "West Bengal", "Kolkata"),
    ("East", "Odisha", "Bhubaneswar"),
    ("East", "Bihar", "Patna"),
    ("Central", "Madhya Pradesh", "Indore"),
    ("Central", "Chhattisgarh", "Raipur")
]

# 5. Create a customer master
customers = []

for i in range(1, TOTAL_CUSTOMERS + 1):

    region, state, city = locations[
        rng.integers(0, len(locations))
    ]

    customers.append({
        "customer_id": f"C{i:05d}",
        "customer_name": f"Customer {i:05d}",
        "segment": rng.choice(
            ["Consumer", "Corporate", "Small Business"],
            p=[0.65, 0.20, 0.15]
        ),
        "region": region,
        "state": state,
        "city": city
    })

customers_df = pd.DataFrame(customers)

# 6. Generate transaction dates
dates = pd.date_range(
    start="2023-01-01",
    end="2025-12-31",
    freq="D"
)

# Higher demand during festive months
date_weights = np.where(
    dates.month.isin([10, 11, 12]), 1.6, 1.0
)

# Simulate year-on-year business growth
date_weights = date_weights * (
    1 + (dates.year.to_numpy() - 2023) * 0.12
)

date_weights = date_weights / np.sum(date_weights)

order_dates = rng.choice(
    dates.to_numpy(),
    size=UNIQUE_RECORDS,
    p=date_weights
)

# 7. Generate sales transactions
sales = pd.DataFrame({
    "order_id": [
        f"ORD{i:07d}"
        for i in range(1, UNIQUE_RECORDS + 1)
    ],

    "order_date": pd.to_datetime(order_dates),

    "customer_id": rng.choice(
        customers_df["customer_id"],
        size=UNIQUE_RECORDS
    ),

    "product_id": rng.choice(
        products_df["product_id"],
        size=UNIQUE_RECORDS
    ),

    "quantity": rng.choice(
        [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
        size=UNIQUE_RECORDS,
        p=[0.40, 0.25, 0.15, 0.08, 0.05,
           0.03, 0.015, 0.01, 0.01, 0.005]
    ),

    "discount": rng.choice(
        [0, 0.05, 0.10, 0.15, 0.20, 0.25, 0.30],
        size=UNIQUE_RECORDS,
        p=[0.25, 0.15, 0.25, 0.15, 0.10, 0.07, 0.03]
    ),

    "payment_method": rng.choice(
        ["UPI", "Credit Card", "Debit Card",
         "Cash", "Net Banking"],
        size=UNIQUE_RECORDS,
        p=[0.40, 0.20, 0.15, 0.20, 0.05]
    ),

    "sales_channel": rng.choice(
        ["Online", "Retail Store"],
        size=UNIQUE_RECORDS,
        p=[0.55, 0.45]
    )
})

# 8. Combine sales, customer and product data
sales = sales.merge(
    customers_df,
    on="customer_id",
    how="left"
)

sales = sales.merge(
    products_df,
    on="product_id",
    how="left"
)

# Prevent cash payments for online transactions
mask = (
    (sales["sales_channel"] == "Online") &
    (sales["payment_method"] == "Cash")
)

sales.loc[mask, "payment_method"] = "UPI"

# 9. Introduce realistic data quality issues

# Missing customer names
sales.loc[
    rng.choice(sales.index, 800, replace=False),
    "customer_name"
] = np.nan

# Missing payment methods
sales.loc[
    rng.choice(sales.index, 600, replace=False),
    "payment_method"
] = np.nan

# Missing discounts
sales.loc[
    rng.choice(sales.index, 400, replace=False),
    "discount"
] = np.nan

# Invalid negative quantities
sales.loc[
    rng.choice(sales.index, 200, replace=False),
    "quantity"
] = -1

# Invalid zero quantities
sales.loc[
    rng.choice(sales.index, 150, replace=False),
    "quantity"
] = 0

# Inconsistent region capitalization
indices = rng.choice(
    sales.index, 500, replace=False
)

sales.loc[indices, "region"] = (
    sales.loc[indices, "region"].str.lower()
)

# Unnecessary whitespace in category names
indices = rng.choice(
    sales.index, 300, replace=False
)

sales.loc[indices, "category"] = (
    " " + sales.loc[indices, "category"] + " "
)

# 10. Add 500 duplicate transactions
duplicates = sales.sample(
    n=500,
    random_state=42
)

sales = pd.concat(
    [sales, duplicates],
    ignore_index=True
)

# Shuffle all records
sales = sales.sample(
    frac=1,
    random_state=42
).reset_index(drop=True)

# 11. Arrange columns
sales = sales[[
    "order_id",
    "order_date",
    "customer_id",
    "customer_name",
    "segment",
    "region",
    "state",
    "city",
    "product_id",
    "product_name",
    "category",
    "sub_category",
    "quantity",
    "unit_price",
    "discount",
    "cost_price",
    "payment_method",
    "sales_channel"
]]

# 12. Validate and save the dataset
assert len(sales) == TOTAL_RECORDS
assert len(products_df) == TOTAL_PRODUCTS

sales.to_csv(
    OUTPUT_PATH,
    index=False,
    date_format="%Y-%m-%d"
)

# 13. Display dataset summary
print("=" * 60)
print("RETAIL SALES DATASET GENERATED SUCCESSFULLY")
print("=" * 60)

print(f"Total records: {len(sales):,}")
print(f"Total columns: {len(sales.columns)}")
print(f"Unique customers: {sales['customer_id'].nunique():,}")
print(f"Unique products: {sales['product_id'].nunique():,}")
print(f"Duplicate records: {sales.duplicated().sum():,}")
print(f"Missing values: {sales.isna().sum().sum():,}")
print(f"File size: {OUTPUT_PATH.stat().st_size / 1024**2:.2f} MB")
print(f"Saved at: {OUTPUT_PATH}")

print("\nFirst five records:")
print(sales.head())

print("=" * 60)
