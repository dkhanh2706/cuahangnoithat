"""One-command setup, safe to rerun. Called by setup.ps1."""
import getpass
import re
import secrets
from pathlib import Path
from urllib.parse import quote

ENV = Path(__file__).with_name(".env")


def prepare_env():
    if ENV.exists():
        text = ENV.read_text(encoding="utf-8-sig")
        # Older copies of .env.example pinned the previous admin account.
        if "ADMIN_EMAIL=adminhdk@gmail.com" in text:
            text = text.replace("ADMIN_EMAIL=adminhdk@gmail.com", "ADMIN_EMAIL=admin@gmail.com")
            text = text.replace("ADMIN_PASSWORD=change-this-admin-password", "ADMIN_PASSWORD=1234567890")
            ENV.write_text(text, encoding="utf-8")
            print("Da doi tai khoan admin trong backend/.env thanh admin@gmail.com")
        return
    password = getpass.getpass("Mat khau PostgreSQL cua user 'postgres' (go se khong hien): ")
    url = f"postgresql+psycopg://postgres:{quote(password, safe='')}@localhost:5432/chnt"
    text = ENV.with_name(".env.example").read_text(encoding="utf-8")
    for key, value in (("DATABASE_URL", url), ("SECRET_KEY", secrets.token_hex(32))):
        text = re.sub(rf"(?m)^{key}=.*$", lambda _: f"{key}={value}", text)
    ENV.write_text(text, encoding="utf-8")
    print("Da tao backend/.env")


def create_database():
    from sqlalchemy import create_engine, text
    from sqlalchemy.engine import make_url
    from database.database import DATABASE_URL

    url = make_url(DATABASE_URL)
    server = create_engine(url.set(database="postgres"), isolation_level="AUTOCOMMIT")
    try:
        with server.connect() as connection:
            if not connection.scalar(text("SELECT 1 FROM pg_database WHERE datname = :name"), {"name": url.database}):
                quoted = server.dialect.identifier_preparer.quote(url.database)
                connection.execute(text(f"CREATE DATABASE {quoted}"))
                print("Da tao database", url.database)
    finally:
        server.dispose()


def prepare_data():
    from sqlalchemy import inspect, text
    from database import init_database
    from database.database import SessionLocal, engine
    from database.update_catalog import RENAMED, RETIRED, update_catalog
    from models.product import Product

    if not inspect(engine).has_table("products"):
        init_database.main()
        return
    # Existing database: add what is missing; upgrade the catalog only if it is still the old one.
    with engine.begin() as connection:
        init_database.Base.metadata.create_all(connection)
        connection.execute(text("ALTER TABLE users ADD COLUMN IF NOT EXISTS avatar_url TEXT"))
        connection.execute(text("ALTER TABLE orders ADD COLUMN IF NOT EXISTS promo_code VARCHAR(30)"))
        connection.execute(text("ALTER TABLE orders ADD COLUMN IF NOT EXISTS cancel_reason VARCHAR(300)"))
        connection.execute(text("ALTER TABLE orders ADD COLUMN IF NOT EXISTS refund_amount NUMERIC(15,2)"))
        for column in ("return_status VARCHAR(10)", "return_note VARCHAR(500)", "return_evidence TEXT", "return_response VARCHAR(300)"):
            connection.execute(text(f"ALTER TABLE orders ADD COLUMN IF NOT EXISTS {column}"))
        connection.execute(text("CREATE UNIQUE INDEX IF NOT EXISTS uq_orders_user_promo ON orders (user_id, promo_code) "
                                "WHERE promo_code IS NOT NULL AND status <> 'CANCELLED'"))
    with SessionLocal() as db:
        outdated = db.query(Product.id).filter(
            Product.name.in_(list(RENAMED)) | (Product.name.in_(RETIRED) & Product.status.is_(True))).first()
        if outdated:
            update_catalog(db)
            print("Da cap nhat danh muc san pham.")
        else:
            print("Giu nguyen danh muc san pham hien co.")


if __name__ == "__main__":
    prepare_env()
    create_database()
    prepare_data()
    print("Xong. Chay start.ps1 de mo du an.")
