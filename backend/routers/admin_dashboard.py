"""Số liệu tổng quan cho trang quản trị."""
import csv
import io
from datetime import date, datetime, timedelta

from fastapi import APIRouter, Depends, Query, Response
from sqlalchemy import func
from sqlalchemy.orm import Session

from database.database import get_db
from models.order_review import Order, OrderItem
from models.category import Category
from models.product import Product
from models.user import User
from utils.dependencies import require_admin

router = APIRouter(prefix="/api/admin/dashboard", tags=["Admin dashboard"])

ORDER_STATUSES = ["PENDING", "CONFIRMED", "SHIPPING", "COMPLETED", "CANCELLED"]
LOW_STOCK_LIMIT = 5


def _real_orders(query):
    """Bỏ đơn DEMO cũ vì không thu tiền thật."""
    return query.filter(~Order.code.startswith("DEMO-"))


def _day_key(value) -> str:
    if isinstance(value, (datetime, date)):
        return value.strftime("%Y-%m-%d")
    return str(value)[:10]


@router.get("")
def dashboard(
    days: int = Query(30, ge=7, le=365),
    db: Session = Depends(get_db),
    admin=Depends(require_admin),
):
    since = datetime.combine(date.today() - timedelta(days=days - 1), datetime.min.time())

    # Đơn hàng theo trạng thái (tất cả thời gian)
    status_rows = _real_orders(db.query(Order.status, func.count(Order.id))).group_by(Order.status).all()
    by_status = {status: 0 for status in ORDER_STATUSES}
    for status, count in status_rows:
        by_status[str(status)] = count

    # Doanh thu: chỉ tính đơn đã hoàn tất (đã thu tiền)
    completed = _real_orders(db.query(Order)).filter(Order.status == "COMPLETED")
    revenue_total = completed.with_entities(func.coalesce(func.sum(Order.total), 0)).scalar()
    revenue_period = (
        completed.filter(Order.created_at >= since)
        .with_entities(func.coalesce(func.sum(Order.total), 0))
        .scalar()
    )
    revenue_previous = (
        completed.filter(Order.created_at >= since - timedelta(days=days), Order.created_at < since)
        .with_entities(func.coalesce(func.sum(Order.total), 0))
        .scalar()
    )
    orders_period = _real_orders(db.query(func.count(Order.id))).filter(Order.created_at >= since).scalar()

    # Doanh thu và số đơn theo từng ngày (điền đủ các ngày, kể cả ngày không có đơn)
    daily_revenue = {}
    for day, total in (
        completed.filter(Order.created_at >= since)
        .with_entities(func.date(Order.created_at), func.sum(Order.total))
        .group_by(func.date(Order.created_at))
        .all()
    ):
        daily_revenue[_day_key(day)] = float(total or 0)
    daily_orders = {}
    for day, count in (
        _real_orders(db.query(func.date(Order.created_at), func.count(Order.id)))
        .filter(Order.created_at >= since)
        .group_by(func.date(Order.created_at))
        .all()
    ):
        daily_orders[_day_key(day)] = count
    series = []
    for offset in range(days):
        key = (since + timedelta(days=offset)).strftime("%Y-%m-%d")
        series.append({"date": key, "revenue": daily_revenue.get(key, 0.0), "orders": daily_orders.get(key, 0)})

    # Doanh thu theo danh mục (đơn hoàn tất trong kỳ; sản phẩm đã xóa hoặc chưa phân loại gộp vào "Khác")
    category_name = func.coalesce(Category.name, "Khác")
    by_category = [
        {"name": name, "quantity": int(quantity or 0), "revenue": float(revenue or 0)}
        for name, quantity, revenue in (
            db.query(category_name, func.sum(OrderItem.quantity), func.sum(OrderItem.subtotal))
            .select_from(OrderItem)
            .join(Order, Order.id == OrderItem.order_id)
            .outerjoin(Product, Product.id == OrderItem.product_id)
            .outerjoin(Category, Category.id == Product.category_id)
            .filter(Order.status == "COMPLETED", ~Order.code.startswith("DEMO-"), Order.created_at >= since)
            .group_by(category_name)
            .order_by(func.sum(OrderItem.subtotal).desc())
            .all()
        )
    ]

    # Sản phẩm bán chạy (đơn đã hoàn tất trong kỳ)
    top_rows = (
        db.query(
            OrderItem.product_name,
            func.sum(OrderItem.quantity).label("quantity"),
            func.sum(OrderItem.subtotal).label("revenue"),
        )
        .join(Order, Order.id == OrderItem.order_id)
        .filter(Order.status == "COMPLETED", ~Order.code.startswith("DEMO-"), Order.created_at >= since)
        .group_by(OrderItem.product_name)
        .order_by(func.sum(OrderItem.quantity).desc(), func.sum(OrderItem.subtotal).desc())
        .limit(5)
        .all()
    )
    top_products = [
        {"name": name, "quantity": int(quantity or 0), "revenue": float(revenue or 0)}
        for name, quantity, revenue in top_rows
    ]

    # Sản phẩm sắp hết hàng
    low_stock = [
        {"id": p.id, "name": p.name, "stock_quantity": p.stock_quantity}
        for p in db.query(Product)
        .filter(Product.status.is_(True), Product.stock_quantity <= LOW_STOCK_LIMIT)
        .order_by(Product.stock_quantity, Product.id)
        .limit(8)
        .all()
    ]

    customers_total = db.query(func.count(User.id)).filter(User.role == "CUSTOMER").scalar()
    new_customers = (
        db.query(func.count(User.id)).filter(User.role == "CUSTOMER", User.created_at >= since).scalar()
    )

    return {
        "days": days,
        "totals": {
            "revenue": float(revenue_total or 0),
            "revenue_period": float(revenue_period or 0),
            "revenue_previous": float(revenue_previous or 0),
            "orders_period": orders_period or 0,
            "pending_orders": by_status["PENDING"],
            "customers": customers_total or 0,
            "new_customers": new_customers or 0,
            "products_active": db.query(func.count(Product.id)).filter(Product.status.is_(True)).scalar() or 0,
        },
        "orders_by_status": by_status,
        "daily": series,
        "top_products": top_products,
        "by_category": by_category,
        "low_stock": low_stock,
        "low_stock_limit": LOW_STOCK_LIMIT,
    }


def _safe(text):
    """Chặn CSV injection: ô văn bản bắt đầu bằng = + - @ sẽ bị Excel hiểu là công thức."""
    return "'" + text if text[:1] in "=+-@" else text


@router.get("/export")
def export_csv(
    days: int = Query(30, ge=7, le=365),
    db: Session = Depends(get_db),
    admin=Depends(require_admin),
):
    data = dashboard(days=days, db=db, admin=admin)
    out = io.StringIO()
    w = csv.writer(out)
    totals = data["totals"]
    w.writerow(["BÁO CÁO DOANH THU", f"{days} ngày gần nhất", "Chỉ tính đơn hoàn tất, không tính đơn DEMO"])
    w.writerow(["Doanh thu kỳ này", totals["revenue_period"]])
    w.writerow(["Doanh thu kỳ trước", totals["revenue_previous"]])
    w.writerow(["Số đơn trong kỳ", totals["orders_period"]])
    w.writerow([])
    w.writerow(["Ngày", "Doanh thu", "Số đơn"])
    w.writerows([d["date"], d["revenue"], d["orders"]] for d in data["daily"])
    w.writerow([])
    w.writerow(["Danh mục", "Số lượng bán", "Doanh thu"])
    w.writerows([_safe(c["name"]), c["quantity"], c["revenue"]] for c in data["by_category"])
    w.writerow([])
    w.writerow(["Sản phẩm bán chạy", "Số lượng", "Doanh thu"])
    w.writerows([_safe(p["name"]), p["quantity"], p["revenue"]] for p in data["top_products"])
    # BOM để Excel đọc đúng tiếng Việt; tên có ký tự đầu nguy hiểm đã qua _safe.
    body = "﻿" + out.getvalue()
    return Response(
        body.encode("utf-8"),
        media_type="text/csv; charset=utf-8",
        headers={"Content-Disposition": f'attachment; filename="bao-cao-doanh-thu-{days}-ngay.csv"'},
    )
