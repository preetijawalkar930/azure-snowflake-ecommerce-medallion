import json
import os
import random
from datetime import datetime, timedelta
from faker import Faker

fake = Faker()
Faker.seed(42)
random.seed(42)

# Configuration
OUTPUT_DIR = os.path.join(os.path.dirname(__file__), "output")
os.makedirs(OUTPUT_DIR, exist_ok=True)

STATUSES = ["PLACED", "PROCESSING", "SHIPPED", "DELIVERED", "CANCELLED"]
PRODUCT_CATALOG = [
    {"sku": f"SKU-{1000 + i}", "base_price": round(random.uniform(9.99, 299.99), 2)}
    for i in range(1, 51)
]
CUSTOMER_IDS = [f"CUST-{10000 + i}" for i in range(1, 501)]


def generate_order(order_id: str, start_time: datetime, end_time: datetime) -> dict:
    """Generate a single nested e-commerce order record."""
    order_ts = fake.date_time_between(start_date=start_time, end_date=end_time)
    num_items = random.randint(1, 5)
    selected_products = random.sample(PRODUCT_CATALOG, k=num_items)

    items = [
        {
            "sku": prod["sku"],
            "qty": random.randint(1, 4),
            "price": prod["base_price"],
        }
        for prod in selected_products
    ]

    return {
        "order_id": order_id,
        "customer_id": random.choice(CUSTOMER_IDS),
        "order_ts": order_ts.isoformat() + "Z",
        "status": random.choices(STATUSES, weights=[10, 15, 25, 45, 5])[0],
        "items": items,
    }


def generate_customer_update(customer_id: str) -> dict:
    """Generate a synthetic customer profile update record."""
    return {
        "customer_id": customer_id,
        "full_name": fake.name(),
        "email": fake.email(),
        "city": fake.city(),
        "country": fake.country_code(),
        "loyalty_tier": random.choice(["BRONZE", "SILVER", "GOLD", "PLATINUM"]),
        "updated_at": datetime.utcnow().isoformat() + "Z",
    }


def save_json(data: list, filename: str) -> None:
    path = os.path.join(OUTPUT_DIR, filename)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2)
    print(f"Saved {len(data):,} records -> {path}")


def main():
    day1_start = datetime(2026, 12, 20, 0, 0, 0)
    day1_end = datetime(2026, 12, 20, 23, 59, 59)
    day2_start = datetime(2026, 12, 21, 0, 0, 0)
    day2_end = datetime(2026, 12, 21, 23, 59, 59)

    # Batch 1: 5,000 orders for Day 1
    orders_day1 = [
        generate_order(f"ORD-{100000 + i}", day1_start, day1_end)
        for i in range(1, 5001)
    ]
    save_json(orders_day1, "orders_day1.json")

    # Batch 2: 2,000 new orders + 200 duplicate order_ids from Day 1
    new_orders_day2 = [
        generate_order(f"ORD-{105000 + i}", day2_start, day2_end)
        for i in range(1, 2001)
    ]
    duplicate_orders = random.sample(orders_day1, k=200)
    # Simulate status updates on duplicates to test MERGE upsert logic
    for dup in duplicate_orders:
        dup_copy = dict(dup)
        dup_copy["status"] = "DELIVERED"
        dup_copy["order_ts"] = fake.date_time_between(
            start_date=day2_start, end_date=day2_end
        ).isoformat() + "Z"
        new_orders_day2.append(dup_copy)

    random.shuffle(new_orders_day2)
    save_json(new_orders_day2, "orders_day2.json")

    # Batch 3: Customer updates
    customers_update = [
        generate_customer_update(cid) for cid in random.sample(CUSTOMER_IDS, k=150)
    ]
    save_json(customers_update, "customers_update.json")


if __name__ == "__main__":
    main()
