from decimal import Decimal
from typing import Literal
from fastapi import APIRouter, Depends, HTTPException, Query
from pydantic import BaseModel, Field
from sqlalchemy import or_
from sqlalchemy.orm import Session
from database.database import get_db
from models.order_review import Order, OrderItem
from models.product import Product
from utils.dependencies import require_admin

router = APIRouter(prefix="/api/admin/orders", tags=["Order management"])
DEPOSIT_RATE = Decimal("0.3")  # đặt cọc 30%, phần còn lại thu khi giao hàng


def deposit_of(total):
    return (Decimal(total) * DEPOSIT_RATE).quantize(Decimal("1"))
TRANSITIONS = {"PENDING": {"CONFIRMED", "CANCELLED"}, "CONFIRMED": {"SHIPPING", "CANCELLED"},
               "SHIPPING": {"COMPLETED", "CANCELLED"}, "COMPLETED": set(), "CANCELLED": set()}


def return_info(order):
    return {"return_status": order.return_status, "return_note": order.return_note,
            "return_response": order.return_response,
            "return_evidence": order.return_evidence.splitlines() if order.return_evidence else []}


def serialize(order, items=None):
    result = {"id": order.id, "code": order.code, "status": order.status,
        "payment_status": order.payment_status, "payment_method": order.payment_method, "total": order.total, "deposit": deposit_of(order.total), "created_at": order.created_at,
        "receiver_name": order.receiver_name, "receiver_phone": order.receiver_phone,
        "shipping_address": order.shipping_address, "user_id": order.user_id,
        "is_demo": order.code.startswith("DEMO-"), "cancel_reason": order.cancel_reason,
        "refund_amount": order.refund_amount, **return_info(order)}
    if items is not None:
        result["items"] = [{"id": i.id, "product_id": i.product_id, "product_name": i.product_name,
            "quantity": i.quantity, "unit_price": i.unit_price, "subtotal": i.subtotal} for i in items]
    return result


def refund_for(order, kind):
    """Tiền cọc hoàn lại. SHOP (lỗi shop/giao sai): 100%; RETURN (hàng đúng, khách trả): mất cọc;
    CUSTOMER (khách hủy): chưa xác nhận hoàn 100%, từ khi đã xác nhận chỉ hoàn 15% giá trị đơn."""
    if order.payment_status != "SUCCESS" or kind == "RETURN":
        return Decimal("0")
    deposit = deposit_of(order.total)
    return deposit if kind == "SHOP" or order.status == "PENDING" else (deposit / 2).quantize(Decimal("1"))


def apply_cancel(db, order, reason, kind="CUSTOMER"):
    """Hủy đơn: hoàn kho (trừ đơn demo), tính tiền hoàn cọc. Caller commit."""
    if not order.code.startswith("DEMO-"):
        quantities = {}
        for item in db.query(OrderItem).filter_by(order_id=order.id).all():
            if item.product_id is not None:
                quantities[item.product_id] = quantities.get(item.product_id, 0) + item.quantity
        for product in db.query(Product).filter(Product.id.in_(quantities)).order_by(Product.id).with_for_update().all():
            product.stock_quantity += quantities[product.id]
    refund = refund_for(order, kind)
    order.refund_amount = refund
    order.status = "CANCELLED"
    order.cancel_reason = reason
    if order.payment_status != "SUCCESS":
        order.payment_status = "FAILED"
    elif refund > 0:
        order.payment_status = "REFUNDED"  # mất cọc (refund = 0) thì giữ SUCCESS


@router.get("")
def orders(q: str = Query("", max_length=150), status: Literal["PENDING", "CONFIRMED", "SHIPPING", "COMPLETED", "CANCELLED"] | None = None,
           offset: int = Query(0, ge=0), limit: int = Query(20, ge=1, le=100),
           db: Session = Depends(get_db), admin=Depends(require_admin)):
    query = db.query(Order)
    if q.strip():
        term = q.strip().replace("\\", "\\\\").replace("%", "\%").replace("_", "\_")
        pattern = f"%{term}%"
        query = query.filter(or_(*(column.ilike(pattern, escape="\\") for column in (Order.code, Order.receiver_name, Order.receiver_phone))))
    if status:
        query = query.filter(Order.status == status)
    return {"total": query.count(), "items": [serialize(o) for o in query.order_by(Order.id.desc()).offset(offset).limit(limit).all()]}


@router.get("/summary")
def orders_summary(db: Session = Depends(get_db), admin=Depends(require_admin)):
    """Số đơn chờ xác nhận và số yêu cầu trả hàng chờ duyệt, dùng cho huy hiệu thông báo trên menu admin."""
    pending = db.query(Order).filter(Order.status == "PENDING", ~Order.code.startswith("DEMO-")).count()
    returns = db.query(Order).filter(Order.status == "SHIPPING", Order.return_status == "REQUESTED").count()
    latest = db.query(Order.id).filter(~Order.code.startswith("DEMO-")).order_by(Order.id.desc()).first()
    return {"pending": pending, "returns": returns, "latest_order_id": latest[0] if latest else 0}


@router.get("/{order_id}")
def order_detail(order_id: int, db: Session = Depends(get_db), admin=Depends(require_admin)):
    order = db.get(Order, order_id)
    if not order:
        raise HTTPException(404, "Không tìm thấy đơn hàng.")
    return serialize(order, db.query(OrderItem).filter_by(order_id=order.id).order_by(OrderItem.id).all())


class StatusInput(BaseModel):
    status: Literal["CONFIRMED", "SHIPPING", "COMPLETED", "CANCELLED"]
    reason: str = Field(default="", max_length=300)
    # CUSTOMER: khách hủy theo giai đoạn · SHOP: giao sai/lỗi shop, hoàn 100% cọc · RETURN: hàng đúng, khách trả, mất cọc
    cancel_kind: Literal["CUSTOMER", "SHOP", "RETURN"] = "CUSTOMER"


@router.patch("/{order_id}/status")
def update_status(order_id: int, data: StatusInput, db: Session = Depends(get_db), admin=Depends(require_admin)):
    try:
        order = db.query(Order).filter_by(id=order_id).with_for_update().first()
        if not order:
            raise HTTPException(404, "Không tìm thấy đơn hàng.")
        if order.status == data.status:
            return serialize(order)
        if data.status not in TRANSITIONS.get(order.status, set()):
            raise HTTPException(409, "Trạng thái đơn đã thay đổi hoặc bước xử lý không hợp lệ. Vui lòng tải lại.")
        if data.status == "CONFIRMED" and order.payment_method != "COD" and order.payment_status != "SUCCESS":
            raise HTTPException(409, "Khách chưa thanh toán online cho đơn này.")
        if data.status == "CANCELLED":
            reason = data.reason.strip()
            if not reason:
                raise HTTPException(422, "Vui lòng nhập lý do hủy đơn.")
            if data.cancel_kind == "RETURN" and order.status != "SHIPPING":
                raise HTTPException(409, "Chỉ đơn đang giao mới có thể ghi nhận khách trả hàng.")
            apply_cancel(db, order, reason, data.cancel_kind)
            db.commit()
            db.refresh(order)
            return serialize(order)
        order.status = data.status
        if data.status == "COMPLETED":
            order.payment_status = "SUCCESS"
        db.commit()
        db.refresh(order)
        return serialize(order)
    except Exception:
        db.rollback()
        raise
