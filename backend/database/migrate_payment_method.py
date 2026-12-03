"""Run from backend: python -B -m database.migrate_payment_method."""
from sqlalchemy import text
from database.database import engine


if __name__ == "__main__":
    with engine.begin() as connection:
        connection.execute(text("ALTER TABLE orders ADD COLUMN IF NOT EXISTS payment_method VARCHAR(10) NOT NULL DEFAULT 'COD'"))
    print("Added orders.payment_method if missing")
