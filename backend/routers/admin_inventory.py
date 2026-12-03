"""Thống kê tồn kho cho trang quản trị."""
import csv
import io
from datetime import date, datetime, timedelta
from typing import Literal

from fastapi import APIRouter, Depends, Query, Response
from sqlalchemy import func
from sqlalchemy.orm import Session

from database.database import get_db
from models.category import Category
from models.order_review import Order, OrderItem
from models.product import Product
from routers.admin_dashboard import LOW_STOCK_LIMIT, _safe
from utils.dependencies import require_admin

router = APIRouter(prefix="/api/admin/inventory", tags=["Admin inventory"])


def _build(db, days, category_id, state, q):
    since = datetime.combine(date.today() - timedelta(days=days - 1), datetime.min.time())
    # "Đã bán" = hàng đã rời kho: đơn chưa hủy, không tính đơn DEMO (đơn demo không trừ kho).
    sold = dict(
        db.query(OrderItem.product_id, func.sum(OrderItem.quantity))
        .join(Order, Order.id == OrderItem.order_id)
        .filter(Order.status != "CANCELLED", ~Order.code.startswith("DEMO-"), Order.created_at >= since,
                OrderItem.product_id.isnot(None))
        .group_by(OrderItem.product_id)
        .all()
    )
    rows = db.query(Product, Category.name).outerjoin(Category, Category.id == Product.category_id).order_by(Product.id).all()
    items = []
    for product, category in rows:
        qty = product.stock_quantity
        items.append({
            "id": product.id, "name": product.name, "category_id": product.category_id,
            "category": category or "Chưa phân loại", "status": bool(product.status),
            "price": float(product.price), "stock_quantity": qty,
            "stock_value": float(product.price) * qty, "sold": int(sold.get(product.id, 0)),
            "state": "out" if qty == 0 else "low" if qty <= LOW_STOCK_LIMIT else "slow" if sold.get(product.id, 0) == 0 else "ok",
        })

    by_category = {}
    for it in items:
        c = by_category.setdefault(it["category"], {"name": it["category"], "products": 0, "units": 0, "value": 0.0})
        c["products"] += 1
        c["units"] += it["stock_quantity"]
        c["value"] += it["stock_value"]
    summary = {
        "products": len(items), "units": sum(i["stock_quantity"] for i in items),
        "value": sum(i["stock_value"] for i in items),
        **{k: sum(i["state"] == k for i in items) for k in ("out", "low", "slow")},  # các nhóm loại trừ nhau
    }
    needle = q.strip().lower()
    shown = [i for i in items
             if (category_id is None or i["category_id"] == category_id)
             and state in ("all", i["state"])
             and (not needle or needle in i["name"].lower())]
    shown.sort(key=lambda i: (i["stock_quantity"], i["id"]))
    return {"days": days, "low_stock_limit": LOW_STOCK_LIMIT, "summary": summary,
            "by_category": sorted(by_category.values(), key=lambda c: -c["value"]), "items": shown}




@router.get("")
def inventory(
    days: int = Query(30, ge=7, le=365),
    category_id: int | None = Query(None, ge=1),
    state: Literal["all", "out", "low", "slow"] = "all",
    q: str = Query("", max_length=100),
    db: Session = Depends(get_db),
    admin=Depends(require_admin),
):
    return _build(db, days, category_id, state, q)


@router.get("/export")
def export_csv(
    days: int = Query(30, ge=7, le=365),
    category_id: int | None = Query(None, ge=1),
    state: Literal["all", "out", "low", "slow"] = "all",
    q: str = Query("", max_length=100),
    db: Session = Depends(get_db),
    admin=Depends(require_admin),
):
    data = _build(db, days, category_id, state, q)
    out = io.StringIO()
    w = csv.writer(out)
    w.writerow(["Mã", "Sản phẩm", "Danh mục", "Giá bán", "Tồn kho", "Giá trị tồn", f"Đã bán {days} ngày", "Tình trạng", "Hiển thị"])
    labels = {"out": "Hết hàng", "low": "Sắp hết", "slow": "Bán chậm", "ok": "Bình thường"}
    w.writerows([i["id"], _safe(i["name"]), _safe(i["category"]), i["price"], i["stock_quantity"], i["stock_value"],
                 i["sold"], labels[i["state"]], "Có" if i["status"] else "Khóa"] for i in data["items"])
    return Response(
        ("﻿" + out.getvalue()).encode("utf-8"), media_type="text/csv; charset=utf-8",
        headers={"Content-Disposition": 'attachment; filename="thong-ke-ton-kho.csv"'},
    )
