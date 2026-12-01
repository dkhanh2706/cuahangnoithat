"""Bring an existing database up to the current catalog. Run from backend:

python -B -m database.update_catalog --dry-run

Keeps product IDs, price, stock and status of renamed products; hides retired ones (never deletes).
"""
import argparse
import json
from pathlib import Path

from database.database import SessionLocal
from database.migrate_store_features import seed_collections
from database.seed_catalog import CATALOG_PATH, seed_catalog
from models.product import Product
from models.product_image import ProductImage
from models.store_features import CollectionProduct

RENAMED = {
    "Ghế Thư Giãn Lounge Chair Eames Style": "Ghế Thư Giãn Da Kèm Đôn",
    "Bộ 4 Ghế Ăn Bọc Đệm Elbow Hans Wegner": "Bộ 4 Ghế Ăn Tựa Cong Bọc Đệm",
    "Ghế Làm Việc Công Thái Học Herman Leather Office Chair": "Ghế Công Thái Học Bọc Da",
    "Kệ Sách Cây Khung Thép 5 Tầng Bookshelf Minimal": "Kệ Sách Khung Thép Gỗ Sồi",
    "Đèn Thả Bàn Ăn 3 Bóng Nghệ Thuật Trio Pendant": "Đèn Thả Bàn Ăn Chao Kim Loại",
    "Bàn Trang Điểm Gỗ Sồi Gương LED Vanity Table": "Bàn Trang Điểm Gỗ Kèm Gương",
    "Tủ Giày Cửa Gỗ Kết Hợp Gương Full-Length Shoe Cabinet": "Tủ Giày Cánh Kín Lối Vào",
}
RETIRED = (
    "Tủ Bếp Trên Dưới Hiện Đại Kitchen Cabinet Set",
    "Ghế Xích Đu Trong Nhà Rattan Swing Chair Boho",
    "Sofa Đơn Accent Chair Bọc Nhung Blush Pink",
    "Bàn Cà Phê Gỗ Tái Chế Reclaimed Wood Coffee Table",
)
FIELDS = ("name", "description", "material", "color", "dimensions")


def update_catalog(db, dry_run=False):
    catalog = {p["name"]: p for p in json.loads(CATALOG_PATH.read_text(encoding="utf-8"))}
    updated, hidden = [], []
    for product in db.query(Product).all():
        if product.name in RETIRED:
            if product.status:
                product.status = False
                hidden.append(product.name)
            continue
        data = catalog.get(RENAMED.get(product.name, product.name))
        if data is None:
            continue
        changed = any(getattr(product, field) != data[field] for field in FIELDS)
        for field in FIELDS:
            setattr(product, field, data[field])
        current = [i.image_url for i in sorted(product.images, key=lambda i: i.sort_order)]
        # Only swap stock photos; admin uploads are left alone.
        if current != data["images"] and all(url.startswith("https://images.unsplash.com/") for url in current):
            product.images = [ProductImage(image_url=url, is_primary=index == 0, sort_order=index)
                              for index, url in enumerate(data["images"])]
            changed = True
        if changed:
            updated.append(product.name)
    db.flush()
    if dry_run:
        added = [name for name in catalog if not db.query(Product.id).filter(Product.name == name).first()]
        db.rollback()
    else:
        # seed_catalog commits, so the edits above and the new products land together.
        added = [p["name"] for p in seed_catalog(db)["products"]]
        sync_collections(db)
    return {"dry_run": dry_run, "updated": updated, "hidden": hidden, "added": added}


def sync_collections(db):
    """Make curated memberships match the manifest (nothing else edits this table)."""
    manifest = json.loads(Path(__file__).with_name("collection_memberships.json").read_text(encoding="utf-8"))
    slugs = [collection["slug"] for collection in manifest]
    db.query(CollectionProduct).filter(CollectionProduct.collection_slug.in_(slugs)).delete()
    db.flush()
    seed_collections(db)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dry-run", action="store_true", help="Show changes, then roll them back.")
    args = parser.parse_args()
    with SessionLocal() as session:
        print(json.dumps(update_catalog(session, dry_run=args.dry_run), ensure_ascii=False, indent=2))
