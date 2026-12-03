from datetime import datetime, timedelta
from decimal import Decimal
from typing import Literal
from uuid import UUID, uuid4, uuid5, NAMESPACE_URL
from fastapi import APIRouter, BackgroundTasks, Depends, HTTPException, Query, Response
from pydantic import BaseModel, Field, field_validator
from sqlalchemy.orm import Session
from sqlalchemy.exc import IntegrityError
from database.database import get_db
from models.user import User
from models.product import Product
from models.order_review import Order, OrderItem, StoreReview, OrderItemReview
from models.product_image import ProductImage
import config
from services.email_service import send_new_order_email
from routers.order_management import apply_cancel
from utils.dependencies import require_customer

router = APIRouter(prefix="/api", tags=["Orders and store reviews"])


class ItemInput(BaseModel):
    product_id: int = Field(gt=0)
    quantity: int = Field(gt=0, le=999, strict=True)


class CheckoutInput(BaseModel):
    request_id: UUID | None = None
    expected_total: Decimal | None = Field(default=None, ge=0)
    items: list[ItemInput] = Field(min_length=1, max_length=100)
    promo_code: str = Field(default="", max_length=30)
    payment_method: Literal["COD", "CARD", "QR"] = "COD"
    receiver_name: str = Field(min_length=1, max_length=100)
    receiver_phone: str = Field(min_length=1, max_length=20)
    shipping_address: str = Field(min_length=1, max_length=2000)

    @field_validator("receiver_name", "receiver_phone", "shipping_address")
    @classmethod
    def clean_shipping(cls, value):
        if not value.strip():
            raise ValueError("Vui lòng nhập đầy đủ thông tin nhận hàng")
        return value.strip()


class ReviewContent(BaseModel):
    rating: int = Field(ge=1, le=5, strict=True)
    content: str = Field(min_length=1, max_length=2000)

    @field_validator("content")
    @classmethod
    def clean_content(cls, value):
        if not value.strip():
            raise ValueError("Nội dung đánh giá không được để trống")
        return value.strip()


class ReviewInput(ReviewContent):
    order_id: int = Field(gt=0)


UNPAID_ONLINE_MINUTES = 30


def expire_unpaid_orders(db):
    """Đơn CARD/QR quá hạn mà chưa thanh toán bị hủy để trả hàng về kho."""
    cutoff = datetime.now() - timedelta(minutes=UNPAID_ONLINE_MINUTES)
    stale = db.query(Order).filter(
        Order.payment_method != "COD", Order.status == "PENDING", Order.payment_status == "PENDING",
        ~Order.code.startswith("DEMO-"), Order.created_at < cutoff).with_for_update().all()
    try:
        for order in stale:
            apply_cancel(db, order)
        db.commit()
    except Exception:
        db.rollback()
        raise


@router.post("/orders/quote")
def quote_order(data: CheckoutInput, db: Session = Depends(get_db), user: User = Depends(require_customer)):
    from services.furniture_advisor import serialize_product
    quantities = {}
    for item in data.items:
        quantities[item.product_id] = quantities.get(item.product_id, 0) + item.quantity
    products = db.query(Product).filter(Product.id.in_(quantities)).all()
    if len(products) != len(quantities):
        raise HTTPException(409, "Có sản phẩm đã bị xóa. Vui lòng kiểm tra lại giỏ hàng.")
    if any(not p.status or p.stock_quantity < quantities[p.id] for p in products):
        raise HTTPException(409, "Có sản phẩm hết hàng, bị ẩn hoặc số lượng vượt tồn kho. Vui lòng điều chỉnh giỏ hàng.")
    subtotal = sum((p.price * quantities[p.id] for p in products), Decimal("0"))
    discount = promo_discount(data.promo_code)
    ensure_promo_unused(db, user, data.promo_code)
    total = subtotal * (1 - discount) + (150000 if subtotal < 2000000 else 0)
    return {"total": total, "items": [{"product": serialize_product(p), "quantity": quantities[p.id]} for p in products]}


def ensure_promo_unused(db, user, code):
    promo = code.strip().upper()
    if promo and db.query(Order.id).filter(Order.user_id == user.id, Order.promo_code == promo,
                                           Order.status != "CANCELLED").first():
        raise HTTPException(409, f"Bạn đã dùng mã {promo} rồi. Mỗi mã chỉ dùng được một lần cho mỗi tài khoản.")


@router.get("/promos/{code}")
def check_promo(code: str, db: Session = Depends(get_db), user: User = Depends(require_customer)):
    discount = promo_discount(code)
    if not discount:
        raise HTTPException(400, "Mã giảm giá không hợp lệ.")
    ensure_promo_unused(db, user, code)
    return {"code": code.strip().upper(), "percent": discount}


def promo_discount(code):
    discounts = {"FURNI10": Decimal("0.1"), "FURNI20": Decimal("0.2"), "CHNT10": Decimal("0.1"), "CHNT20": Decimal("0.2")}
    promo = code.strip().upper()
    if promo and promo not in discounts:
        raise HTTPException(400, "Mã giảm giá không hợp lệ.")
    return discounts.get(promo, Decimal("0"))


@router.post("/orders", status_code=201)
def checkout(data: CheckoutInput, background_tasks: BackgroundTasks, db: Session = Depends(get_db), user: User = Depends(require_customer)):
    def notify_admin(order):
        background_tasks.add_task(
            send_new_order_email, config.ADMIN_NOTIFY_EMAIL, order.code, order.receiver_name,
            order.total, f"{config.FRONTEND_URL}/admin/orders")
    return save_order(data, db, user, on_created=notify_admin)


@router.post("/orders/demo", status_code=201)
def demo_checkout(data: CheckoutInput, db: Session = Depends(get_db), user: User = Depends(require_customer)):
    return save_order(data, db, user, demo=True)


def save_order(data, db, user, demo=False, on_created=None):
    expire_unpaid_orders(db)
    quantities = {}
    for item in data.items:
        quantities[item.product_id] = quantities.get(item.product_id, 0) + item.quantity
    code = ("DEMO-" if demo else "CHNT-") + (uuid5(NAMESPACE_URL, f"{user.id}:{data.request_id}").hex.upper() if data.request_id else uuid4().hex.upper())

    def existing_response(order):
        items = db.query(OrderItem).filter_by(order_id=order.id).all()
        if ({i.product_id: i.quantity for i in items} != quantities or
                order.receiver_name != data.receiver_name or order.receiver_phone != data.receiver_phone or
                order.shipping_address != data.shipping_address):
            raise HTTPException(409, "Mã yêu cầu đã được dùng cho đơn khác. Vui lòng tải lại giỏ hàng.")
        return {"id": order.id, "code": order.code, "total": order.total, "payment_status": order.payment_status}

    if data.request_id:
        existing = db.query(Order).filter_by(code=code).first()
        if existing:
            return existing_response(existing)
    products = db.query(Product).filter(Product.id.in_(quantities)).order_by(Product.id).with_for_update().all()
    if data.request_id:
        existing = db.query(Order).filter_by(code=code).first()
        if existing:
            return existing_response(existing)
    if len(products) != len(quantities):
        raise HTTPException(400, "Có sản phẩm không còn tồn tại. Vui lòng kiểm tra giỏ hàng.")
    for product in products:
        if not product.status or product.stock_quantity < quantities[product.id]:
            raise HTTPException(400, f"{product.name}: không đủ hàng để đặt mua.")
    subtotal = sum((p.price * quantities[p.id] for p in products), Decimal("0"))
    discount = promo_discount(data.promo_code)
    promo = data.promo_code.strip().upper() or None
    if not demo:
        ensure_promo_unused(db, user, data.promo_code)
    total = subtotal * (1 - discount) + (150000 if subtotal < 2000000 else 0)
    if data.expected_total is not None and total != data.expected_total:
        raise HTTPException(409, "Giá đã thay đổi. Vui lòng kiểm tra lại tổng tiền và xác nhận đặt hàng lần nữa.")
    order = Order(code=code, user_id=user.id, total=total,
                  receiver_name=data.receiver_name, receiver_phone=data.receiver_phone,
                  shipping_address=data.shipping_address, payment_method=data.payment_method,
                  promo_code=None if demo else promo)
    if demo:
        order.payment_status = "SUCCESS"
    try:
        db.add(order)
        db.flush()
        for product in products:
            db.add(OrderItem(order_id=order.id, product_id=product.id, product_name=product.name,
                             quantity=quantities[product.id], unit_price=product.price,
                             subtotal=product.price * quantities[product.id]))
            if not demo:
                product.stock_quantity -= quantities[product.id]
        db.commit()
        db.refresh(order)
        if on_created:
            on_created(order)
    except IntegrityError:
        db.rollback()
        existing = db.query(Order).filter_by(code=code).first() if data.request_id else None
        if existing:
            return existing_response(existing)
        if promo and not demo:
            raise HTTPException(409, f"Bạn đã dùng mã {promo} rồi. Mỗi mã chỉ dùng được một lần cho mỗi tài khoản.")
        raise
    except Exception:
        db.rollback()
        raise
    return {"id": order.id, "code": order.code, "total": order.total, "payment_status": order.payment_status}


class PayInput(BaseModel):
    card_number: str = Field(default="", max_length=30)


# Cổng thanh toán GIẢ LẬP: chỉ nhận thẻ thử, không bao giờ xử lý số thẻ thật.
TEST_CARD_OK = "4242424242424242"
TEST_CARD_DECLINED = "4000000000000002"


@router.post("/orders/{order_id}/pay")
def pay_order(order_id: int, data: PayInput, db: Session = Depends(get_db), user: User = Depends(require_customer)):
    order = db.query(Order).filter_by(id=order_id).with_for_update().first()
    if not order or order.user_id != user.id:
        raise HTTPException(404, "Không tìm thấy đơn hàng.")
    if order.payment_method == "COD" or order.status != "PENDING":
        raise HTTPException(409, "Đơn hàng này không cần hoặc không thể thanh toán online.")
    if order.payment_status == "SUCCESS":
        return {"id": order.id, "code": order.code, "payment_status": "SUCCESS"}
    if order.payment_method == "CARD":
        digits = "".join(ch for ch in data.card_number if ch.isdigit())
        if digits == TEST_CARD_DECLINED:
            raise HTTPException(402, "Thẻ bị từ chối. Đơn vẫn được giữ, bạn có thể thử lại.")
        if digits != TEST_CARD_OK:
            raise HTTPException(400, "Đây là thanh toán giả lập, vui lòng dùng thẻ thử 4242 4242 4242 4242. Không nhập số thẻ thật.")
    order.payment_status = "SUCCESS"
    db.commit()
    return {"id": order.id, "code": order.code, "payment_status": "SUCCESS"}


@router.post("/orders/{order_id}/cancel")
def cancel_own_order(order_id: int, db: Session = Depends(get_db), user: User = Depends(require_customer)):
    """Khách tự hủy đơn khi shop chưa xác nhận."""
    try:
        order = db.query(Order).filter_by(id=order_id).with_for_update().first()
        if not order or order.user_id != user.id:
            raise HTTPException(404, "Không tìm thấy đơn hàng.")
        if order.status == "CANCELLED":
            return {"id": order.id, "code": order.code, "status": order.status}
        if order.status != "PENDING":
            raise HTTPException(409, "Đơn đã được xác nhận nên không thể tự hủy. Vui lòng liên hệ cửa hàng.")
        apply_cancel(db, order)
        db.commit()
    except Exception:
        db.rollback()
        raise
    return {"id": order.id, "code": order.code, "status": order.status}


def review_response(review, name):
    return {"id": review.id, "full_name": name, "rating": review.rating, "content": review.content, "created_at": review.created_at}


@router.get("/reviews")
def list_reviews(offset: int = Query(0, ge=0), limit: int = Query(20, ge=1, le=100), db: Session = Depends(get_db)):
    rows = db.query(StoreReview, User.full_name).join(User, User.id == StoreReview.user_id).order_by(StoreReview.created_at.desc(), StoreReview.id.desc()).offset(offset).limit(limit).all()
    return [review_response(review, name) for review, name in rows]


@router.get("/reviews/eligible-orders")
def eligible_orders(db: Session = Depends(get_db), user: User = Depends(require_customer)):
    orders = db.query(Order).filter(Order.user_id == user.id, Order.status != "CANCELLED", Order.payment_status == "SUCCESS", ~Order.id.in_(db.query(StoreReview.order_id))).order_by(Order.id.desc()).all()
    return [{"id": order.id, "code": order.code, "created_at": order.created_at} for order in orders]


@router.post("/reviews", status_code=201)
def create_review(data: ReviewInput, db: Session = Depends(get_db), user: User = Depends(require_customer)):
    order = db.query(Order).filter(Order.id == data.order_id, Order.user_id == user.id, Order.status != "CANCELLED",
        Order.payment_status == "SUCCESS").first()
    if not order:
        raise HTTPException(403, "Bạn chỉ được đánh giá đơn hàng đã thanh toán của mình.")
    if db.query(StoreReview).filter(StoreReview.order_id == order.id).first():
        raise HTTPException(409, "Đơn hàng này đã được đánh giá.")
    review = StoreReview(user_id=user.id, order_id=order.id, rating=data.rating, content=data.content)
    db.add(review)
    try:
        db.commit()
        db.refresh(review)
    except IntegrityError:
        db.rollback()
        raise HTTPException(409, "Đơn hàng này đã được đánh giá.")
    return review_response(review, user.full_name)


class ItemReviewInput(ReviewContent):
    order_item_id: int = Field(gt=0)


def product_image(db, product_id):
    image = db.query(ProductImage).filter(ProductImage.product_id == product_id).order_by(
        ProductImage.is_primary.desc(), ProductImage.sort_order, ProductImage.id).first()
    return image.image_url if image else None


def item_review_response(review, name, item):
    return {**review_response(review, name), "order_item_id": item.id,
            "product_id": item.product_id, "product_name": item.product_name,
            "image_url": review.image_url}


@router.get("/orders")
def order_history(offset: int = Query(0, ge=0), limit: int = Query(20, ge=1, le=100),
                  db: Session = Depends(get_db), user: User = Depends(require_customer)):
    expire_unpaid_orders(db)
    orders = db.query(Order).filter(Order.user_id == user.id).order_by(Order.id.desc()).offset(offset).limit(limit).all()
    items = db.query(OrderItem).filter(OrderItem.order_id.in_([o.id for o in orders])).order_by(OrderItem.id).all()
    reviews = {r.order_item_id: r for r in db.query(OrderItemReview).filter(
        OrderItemReview.order_item_id.in_([i.id for i in items])).all()}
    return [{"id": o.id, "code": o.code, "total": o.total, "status": o.status,
             "receiver_name": o.receiver_name, "receiver_phone": o.receiver_phone, "shipping_address": o.shipping_address,
             "payment_status": o.payment_status, "payment_method": o.payment_method, "created_at": o.created_at,
             "items": [{"id": i.id, "product_id": i.product_id, "product_name": i.product_name,
                        "quantity": i.quantity, "unit_price": i.unit_price, "subtotal": i.subtotal,
                        "image_url": product_image(db, i.product_id),
                        "review": item_review_response(reviews[i.id], user.full_name, i) if i.id in reviews else None}
                       for i in items if i.order_id == o.id]} for o in orders]


@router.get("/product-reviews")
def product_reviews(product_id: int | None = Query(None, gt=0), offset: int = Query(0, ge=0),
                    limit: int = Query(20, ge=1, le=100), db: Session = Depends(get_db)):
    query = db.query(OrderItemReview, User.full_name, OrderItem).join(
        User, User.id == OrderItemReview.user_id).join(
        OrderItem, OrderItem.id == OrderItemReview.order_item_id)
    if product_id is not None:
        query = query.filter(OrderItem.product_id == product_id)
    rows = query.order_by(OrderItemReview.created_at.desc(), OrderItemReview.id.desc()).offset(offset).limit(limit).all()
    return [item_review_response(review, name, item) for review, name, item in rows]


@router.post("/product-reviews", status_code=201)
def create_item_review(data: ItemReviewInput, db: Session = Depends(get_db), user: User = Depends(require_customer)):
    item = db.query(OrderItem).join(Order, Order.id == OrderItem.order_id).filter(
        OrderItem.id == data.order_item_id, Order.user_id == user.id,
        Order.payment_status == "SUCCESS", Order.status != "CANCELLED").first()
    if not item:
        raise HTTPException(403, "Chỉ được đánh giá sản phẩm trong đơn đã thanh toán của bạn.")
    review = OrderItemReview(user_id=user.id, order_item_id=item.id, rating=data.rating,
                             content=data.content, image_url=product_image(db, item.product_id))
    db.add(review)
    try:
        db.commit()
        db.refresh(review)
    except IntegrityError:
        db.rollback()
        raise HTTPException(409, "Sản phẩm trong đơn này đã được đánh giá.")
    return item_review_response(review, user.full_name, item)


@router.delete("/product-reviews/{review_id}", status_code=204)
def delete_item_review(review_id: int, db: Session = Depends(get_db), user: User = Depends(require_customer)):
    try:
        deleted = db.query(OrderItemReview).filter(
            OrderItemReview.id == review_id, OrderItemReview.user_id == user.id
        ).delete(synchronize_session=False)
        if not deleted:
            raise HTTPException(404, "Không tìm thấy đánh giá của bạn hoặc đánh giá đã được xóa.")
        db.commit()
    except Exception:
        db.rollback()
        raise
    return Response(status_code=204)
