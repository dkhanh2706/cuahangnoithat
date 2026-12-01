"""Catalog upgrade on an isolated SQLite database."""
import os
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
os.environ["DATABASE_URL"] = "sqlite://"

from sqlalchemy import create_engine
from sqlalchemy.orm import Session
from database.database import Base
import models  # noqa: F401
from database.seed_catalog import CATEGORY_NAMES
from database.update_catalog import RENAMED, RETIRED, update_catalog
from models.category import Category
from models.product import Product
from models.product_image import ProductImage
from models.store_features import CollectionProduct


class UpdateCatalogTests(unittest.TestCase):
    def test_renames_hides_adds_and_is_repeatable(self):
        engine = create_engine("sqlite://")
        Base.metadata.create_all(engine)
        with Session(engine) as db:
            db.add_all([Category(name=name, status=True) for name in CATEGORY_NAMES.values()])
            old_name, new_name = next(iter(RENAMED.items()))
            renamed = Product(name=old_name, price=123, stock_quantity=2, status=True,
                              images=[ProductImage(image_url="https://images.unsplash.com/old", is_primary=True)])
            uploaded = Product(name="Sofa Góc L-Shape Scandinavia Nord", price=1, stock_quantity=1, status=True,
                               images=[ProductImage(image_url="/uploads/mine.jpg", is_primary=True)])
            retired = Product(name=RETIRED[0], price=1, stock_quantity=1, status=True)
            db.add_all([renamed, uploaded, retired])
            db.commit()
            renamed_id = renamed.id

            preview = update_catalog(db, dry_run=True)
            self.assertIn(new_name, preview["updated"])
            self.assertEqual(db.query(Product).count(), 3)
            self.assertEqual(db.get(Product, renamed_id).name, old_name)

            update_catalog(db)
            product = db.get(Product, renamed_id)
            self.assertEqual((product.name, product.price, product.stock_quantity), (new_name, 123, 2))
            self.assertNotIn("old", product.images[0].image_url)
            self.assertEqual(uploaded.images[0].image_url, "/uploads/mine.jpg")
            self.assertFalse(retired.status)
            counts = (db.query(Product).count(), db.query(CollectionProduct).count())
            self.assertEqual(counts[0], 32)  # 31 current + 1 hidden

            again = update_catalog(db)
            self.assertEqual((again["updated"], again["hidden"], again["added"]), ([], [], []))
            self.assertEqual((db.query(Product).count(), db.query(CollectionProduct).count()), counts)
        engine.dispose()


if __name__ == "__main__":
    unittest.main()
