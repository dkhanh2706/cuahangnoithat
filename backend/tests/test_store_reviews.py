"""Isolated API tests: no connection to the configured application database."""
import os
import sys
import unittest
import asyncio
from datetime import datetime, timedelta
from decimal import Decimal
import json
from urllib.parse import urlsplit
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
os.environ["DATABASE_URL"] = "sqlite://"

from fastapi import FastAPI
from sqlalchemy import create_engine, event
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool
from sqlalchemy.dialects.postgresql.psycopg import dialect as psycopg_dialect
from database.database import Base, get_db
import models
from models.order_review import Order, OrderItem, StoreReview, OrderItemReview
from models.product_image import ProductImage
from models.product import Product
from models.user import User
from routers.store_reviews import router
from utils.dependencies import require_customer


class ASGIClient:
    """Exercise real HTTP routing and validation using only the standard library."""
    def __init__(self, app):
        self.app = app

    def request(self, method, path, payload=None, body=None, headers=None):
        parsed = urlsplit(path)
        request_body = body if body is not None else json.dumps(payload).encode() if payload is not None else b""
        request_headers = headers if headers is not None else [(b"content-type", b"application/json")]
        async def run():
            messages = []
            async def receive():
                return {"type": "http.request", "body": request_body, "more_body": False}
            async def send(message):
                messages.append(message)
            await self.app({"type": "http", "asgi": {"version": "3.0"}, "http_version": "1.1", "method": method,
                            "scheme": "http", "path": parsed.path, "raw_path": parsed.path.encode(), "query_string": parsed.query.encode(),
                            "root_path": "", "headers": request_headers,
                            "client": ("test", 1), "server": ("test", 80)}, receive, send)
            status = next(message["status"] for message in messages if message["type"] == "http.response.start")
            body = b"".join(message.get("body", b"") for message in messages if message["type"] == "http.response.body")
            class Response:
                status_code = status
                text = body.decode()
                def json(self):
                    return json.loads(self.text)
            return Response()
        return asyncio.run(run())

    def get(self, path):
        return self.request("GET", path)

    def post(self, path, json):
        return self.request("POST", path, json)


@event.listens_for(Order, "before_insert")
def local_created_at(_mapper, _connection, order):
    order.created_at = order.created_at or datetime.now()  # sqlite ghi giờ UTC, sẽ bị coi là quá hạn thanh toán


class StoreReviewTests(unittest.TestCase):
    def test_order_status_bindings_use_existing_postgresql_enums(self):
        statement = Order.__table__.insert().values(payment_status="SUCCESS", status="PENDING")
        compiled = statement.compile(dialect=psycopg_dialect())
        sql = str(compiled)
        self.assertNotIn("%(payment_status)s::VARCHAR", sql)
        self.assertNotIn("%(status)s::VARCHAR", sql)
        self.assertEqual(compiled.binds["payment_status"].type.name, "payment_status")
        self.assertEqual(compiled.binds["status"].type.name, "order_status")
        self.assertFalse(Order.__table__.c.payment_status.type.create_type)
        self.assertFalse(Order.__table__.c.status.type.create_type)

    def setUp(self):
        self.engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
        @event.listens_for(self.engine, "connect")
        def foreign_keys(connection, _):
            connection.execute("PRAGMA foreign_keys=ON")
        Base.metadata.create_all(self.engine)
        self.db = sessionmaker(bind=self.engine)()
        self.user = User(full_name="Khách thử", email="test@example.com", password_hash="unused", role="CUSTOMER")
        self.other = User(full_name="Khách khác", email="other@example.com", password_hash="unused", role="CUSTOMER")
        self.product = Product(name="Bàn", price=1000000, stock_quantity=5, status=True)
        self.db.add_all([self.user, self.other, self.product])
        self.db.commit()
        app = FastAPI()
        app.include_router(router)
        app.dependency_overrides[get_db] = lambda: self.db
        app.dependency_overrides[require_customer] = lambda: self.user
        self.app = app
        self.client = ASGIClient(app)

    def tearDown(self):
        self.db.close()
        self.engine.dispose()

    def checkout(self, quantity=1, pay=True):
        response = self.client.post("/api/orders", json={
            "items": [{"product_id": self.product.id, "quantity": quantity}],
            "promo_code": "FURNI10", "receiver_name": "Khách thử",
            "receiver_phone": "0901234567", "shipping_address": "Hà Nội",
        })
        if pay and response.status_code == 201:  # thanh toán thẻ giả lập luôn thành công
            self.client.post(f"/api/orders/{response.json()['id']}/pay", json={"card_number": "1"})
        return response

    def test_checkout_review_and_public_visibility(self):
        self.assertEqual(self.client.get("/api/reviews/eligible-orders").json(), [])
        response = self.checkout(pay=False)
        self.assertEqual(response.status_code, 201, response.text)
        order = response.json()
        self.assertEqual(self.client.get("/api/reviews/eligible-orders").json(), [])
        self.assertEqual(self.client.post("/api/reviews", json={"order_id": order["id"], "rating": 4, "content": "Sớm"}).status_code, 403)
        self.db.get(Order, order["id"]).payment_status = "SUCCESS"
        self.db.commit()
        self.assertEqual(float(order["total"]), 1050000)
        self.assertEqual(self.db.get(Product, self.product.id).stock_quantity, 4)
        self.assertEqual(self.db.query(OrderItem).one().product_name, "Bàn")
        self.assertEqual(len(self.client.get("/api/reviews/eligible-orders").json()), 1)
        payload = {"order_id": order["id"], "rating": 4, "content": "  Rất hài lòng  "}
        response = self.client.post("/api/reviews", json=payload)
        self.assertEqual(response.status_code, 201, response.text)
        self.assertEqual(response.json()["content"], "Rất hài lòng")
        self.assertEqual(self.client.get("/api/reviews").json()[0]["full_name"], "Khách thử")
        self.assertEqual(self.client.post("/api/reviews", json=payload).status_code, 409)
        self.assertEqual(self.client.get("/api/reviews/eligible-orders").json(), [])

    def test_cannot_review_other_users_order_or_cancelled_order(self):
        order_id = self.checkout().json()["id"]
        self.db.get(Order, order_id).payment_status = "SUCCESS"
        self.db.commit()
        self.app.dependency_overrides[require_customer] = lambda: self.other
        payload = {"order_id": order_id, "rating": 5, "content": "Tốt"}
        self.assertEqual(self.client.post("/api/reviews", json=payload).status_code, 403)
        self.app.dependency_overrides[require_customer] = lambda: self.user
        self.db.get(Order, order_id).status = "CANCELLED"
        self.db.commit()
        self.assertEqual(self.client.post("/api/reviews", json=payload).status_code, 403)
        self.assertEqual(self.client.get("/api/reviews/eligible-orders").json(), [])

    def test_customer_cancel_restores_stock_and_blocks_confirmed(self):
        order_id = self.checkout().json()["id"]
        self.assertEqual(self.db.get(Product, self.product.id).stock_quantity, 4)
        self.app.dependency_overrides[require_customer] = lambda: self.other
        self.assertEqual(self.client.post(f"/api/orders/{order_id}/cancel", json={}).status_code, 404)
        self.app.dependency_overrides[require_customer] = lambda: self.user
        for _ in range(2):
            self.assertEqual(self.client.post(f"/api/orders/{order_id}/cancel", json={}).status_code, 200)
            self.assertEqual(self.db.get(Product, self.product.id).stock_quantity, 5)
        order = self.db.get(Order, order_id)
        self.db.refresh(order)
        self.assertEqual(order.refund_amount, order.total * Decimal("0.3"))  # hủy khi chưa xác nhận: hoàn 100% cọc
        confirmed = self.checkout().json()["id"]
        self.db.get(Order, confirmed).status = "CONFIRMED"
        self.db.commit()
        done = self.client.post(f"/api/orders/{confirmed}/cancel", json={})
        self.assertEqual(done.status_code, 200)
        self.assertEqual(Decimal(str(done.json()["refund_amount"])), self.db.get(Order, confirmed).total * Decimal("0.15"))
        shipping = self.checkout().json()["id"]
        self.db.get(Order, shipping).status = "SHIPPING"
        self.db.commit()
        self.assertEqual(self.client.post(f"/api/orders/{shipping}/cancel", json={}).status_code, 409)

    def test_refund_policy_by_cancel_kind(self):
        from routers.order_management import refund_for
        order = Order(total=Decimal("1000000"), status="SHIPPING", payment_status="SUCCESS")
        self.assertEqual(refund_for(order, "SHOP"), Decimal("300000"))     # giao sai: hoàn 100% cọc
        self.assertEqual(refund_for(order, "RETURN"), Decimal("0"))        # hàng đúng, khách trả: mất cọc
        self.assertEqual(refund_for(order, "CUSTOMER"), Decimal("150000"))  # hủy sau khi xác nhận: 15%
        order.status = "PENDING"
        self.assertEqual(refund_for(order, "CUSTOMER"), Decimal("300000"))
        order.payment_status = "PENDING"
        self.assertEqual(refund_for(order, "SHOP"), Decimal("0"))          # chưa cọc thì không có gì để hoàn

    def test_unpaid_online_order_expires_and_returns_stock(self):
        order_id = self.client.post("/api/orders", json={
            "items": [{"product_id": self.product.id, "quantity": 2}],             "receiver_name": "A", "receiver_phone": "0901234567", "shipping_address": "HN"}).json()["id"]
        self.assertEqual(self.db.get(Product, self.product.id).stock_quantity, 3)
        self.db.get(Order, order_id).created_at = datetime.now() - timedelta(minutes=31)
        self.db.commit()
        self.client.get("/api/orders")
        self.assertEqual(self.db.get(Order, order_id).status, "CANCELLED")
        self.assertEqual(self.db.get(Product, self.product.id).stock_quantity, 5)

    def test_product_reviews_can_be_filtered_by_product(self):
        other = Product(name="Ghế", price=500000, stock_quantity=5, status=True)
        self.db.add(other)
        self.db.commit()
        for product, text in ((self.product, "Bàn tốt"), (other, "Ghế tốt")):
            order = self.client.post("/api/orders/demo", json={"items": [{"product_id": product.id, "quantity": 1}],
                "receiver_name": "A", "receiver_phone": "0901234567", "shipping_address": "HN"}).json()
            item = self.db.query(OrderItem).filter_by(order_id=order["id"]).one()
            self.client.post("/api/product-reviews", json={"order_item_id": item.id, "rating": 5, "content": text})
        self.assertEqual(len(self.client.get("/api/product-reviews").json()), 2)
        filtered = self.client.get(f"/api/product-reviews?product_id={self.product.id}").json()
        self.assertEqual([r["content"] for r in filtered], ["Bàn tốt"])

    def test_promo_code_is_single_use_per_account(self):
        self.assertEqual(self.client.get("/api/promos/FURNI10").json(), {"code": "FURNI10", "percent": 0.1})
        self.assertEqual(self.client.get("/api/promos/NOPE").status_code, 400)
        first = self.checkout()
        self.assertEqual(first.status_code, 201, first.text)
        self.assertEqual(self.client.get("/api/promos/furni10").status_code, 409)
        self.assertEqual(self.checkout().status_code, 409)
        self.assertEqual(self.db.get(Product, self.product.id).stock_quantity, 4)
        other_code = {"items": [{"product_id": self.product.id, "quantity": 1}], "promo_code": "CHNT10",
                      "receiver_name": "A", "receiver_phone": "0901234567", "shipping_address": "HN"}
        self.assertEqual(self.client.post("/api/orders", json=other_code).status_code, 201)
        self.client.post(f"/api/orders/{first.json()['id']}/cancel", json={})
        self.assertEqual(self.client.get("/api/promos/FURNI10").status_code, 200)
        self.app.dependency_overrides[require_customer] = lambda: self.other
        self.assertEqual(self.checkout().status_code, 201)

    def test_invalid_checkout_does_not_create_order(self):
        self.assertEqual(self.checkout(quantity=6).status_code, 400)
        self.assertEqual(self.checkout(quantity=0).status_code, 422)
        self.assertEqual(self.db.query(Order).count(), 0)
        self.assertEqual(self.db.get(Product, self.product.id).stock_quantity, 5)

    def test_invalid_reviews_and_authentication(self):
        order_id = self.checkout().json()["id"]
        for rating, content in [(0, "Tốt"), (6, "Tốt"), (5, "   "), (5, "x" * 2001)]:
            self.assertEqual(self.client.post("/api/reviews", json={"order_id": order_id, "rating": rating, "content": content}).status_code, 422)
        self.assertEqual(self.db.query(StoreReview).count(), 0)
        del self.app.dependency_overrides[require_customer]
        self.assertIn(self.client.get("/api/reviews/eligible-orders").status_code, [401, 403])
        self.assertIn(self.checkout().status_code, [401, 403])
        self.assertEqual(self.client.get("/api/reviews").status_code, 200)

    def test_demo_checkout_history_product_review_and_image_snapshot(self):
        self.db.add(ProductImage(product_id=self.product.id, image_url="https://example.com/table.jpg", is_primary=True))
        self.db.commit()
        payload = {"items": [{"product_id": self.product.id, "quantity": 2}],
                   "receiver_name": "Khách thử", "receiver_phone": "0901234567", "shipping_address": "Hà Nội"}
        response = self.client.post("/api/orders/demo", json=payload)
        self.assertEqual(response.status_code, 201, response.text)
        self.assertTrue(response.json()["code"].startswith("DEMO-"))
        self.assertEqual(response.json()["payment_status"], "SUCCESS")
        self.assertEqual(self.db.get(Product, self.product.id).stock_quantity, 5)
        history = self.client.get("/api/orders").json()
        self.assertEqual(len(history), 1)
        item = history[0]["items"][0]
        self.assertEqual(item["quantity"], 2)
        self.assertEqual(item["image_url"], "https://example.com/table.jpg")
        self.assertIsNone(item["review"])
        review = {"order_item_id": item["id"], "rating": 4, "content": "  Đẹp và chắc chắn  "}
        response = self.client.post("/api/product-reviews", json=review)
        self.assertEqual(response.status_code, 201, response.text)
        self.assertEqual(response.json()["content"], "Đẹp và chắc chắn")
        self.assertEqual(response.json()["image_url"], item["image_url"])
        self.assertEqual(self.client.post("/api/product-reviews", json=review).status_code, 409)
        self.assertEqual(self.client.get("/api/orders").json()[0]["items"][0]["review"]["rating"], 4)
        self.db.query(ProductImage).one().image_url = "https://example.com/new.jpg"
        self.db.commit()
        public = self.client.get("/api/product-reviews").json()[0]
        self.assertEqual(public["full_name"], self.user.full_name)
        self.assertEqual(public["product_name"], "Bàn")
        self.assertEqual(public["image_url"], "https://example.com/table.jpg")
        self.assertNotIn("shipping_address", public)
        self.assertNotIn("receiver_phone", public)

    def test_history_is_private_and_unpaid_cancelled_reviews_are_blocked(self):
        order_id = self.checkout(pay=False).json()["id"]
        item = self.db.query(OrderItem).one()
        payload = {"order_item_id": item.id, "rating": 5, "content": "Tốt"}
        self.assertEqual(self.client.post("/api/product-reviews", json=payload).status_code, 403)
        order = self.db.get(Order, order_id)
        order.payment_status = "SUCCESS"
        self.db.commit()
        self.app.dependency_overrides[require_customer] = lambda: self.other
        self.assertEqual(self.client.get("/api/orders").json(), [])
        self.assertEqual(self.client.post("/api/product-reviews", json=payload).status_code, 403)
        self.app.dependency_overrides[require_customer] = lambda: self.user
        order.status = "CANCELLED"
        self.db.commit()
        self.assertEqual(self.client.post("/api/product-reviews", json=payload).status_code, 403)
        del self.app.dependency_overrides[require_customer]
        self.assertIn(self.client.get("/api/orders").status_code, [401, 403])
        self.assertIn(self.client.post("/api/orders/demo", json={"items": [{"product_id": self.product.id, "quantity": 1}], "receiver_name": "A", "receiver_phone": "1", "shipping_address": "B"}).status_code, [401, 403])
        self.assertEqual(self.client.get("/api/product-reviews").status_code, 200)

    def test_delete_review_removes_public_and_history_entry_and_allows_rewrite(self):
        self.checkout()
        order = self.db.query(Order).one()
        order.payment_status = "SUCCESS"
        self.db.commit()
        item = self.db.query(OrderItem).one()
        payload = {"order_item_id": item.id, "rating": 5, "content": "Đẹp"}
        review = self.client.post("/api/product-reviews", json=payload).json()
        response = self.client.request("DELETE", f"/api/product-reviews/{review['id']}")
        self.assertEqual(response.status_code, 204, response.text)
        self.assertEqual(response.text, "")
        self.assertEqual(self.client.get("/api/product-reviews").json(), [])
        self.assertIsNone(self.client.get("/api/orders").json()[0]["items"][0]["review"])
        self.assertEqual(self.db.query(Order).count(), 1)
        self.assertEqual(self.db.query(OrderItem).count(), 1)
        self.assertEqual(self.db.get(Product, self.product.id).stock_quantity, 4)
        self.assertEqual(self.client.request("DELETE", f"/api/product-reviews/{review['id']}").status_code, 404)
        self.assertEqual(self.client.post("/api/product-reviews", json=payload).status_code, 201)

    def test_delete_review_rejects_other_users_and_unauthenticated_requests(self):
        self.checkout()
        order = self.db.query(Order).one()
        order.payment_status = "SUCCESS"
        self.db.commit()
        item = self.db.query(OrderItem).one()
        review = self.client.post("/api/product-reviews", json={"order_item_id": item.id, "rating": 5, "content": "Đẹp"}).json()
        path = f"/api/product-reviews/{review['id']}"
        self.app.dependency_overrides[require_customer] = lambda: self.other
        self.assertEqual(self.client.request("DELETE", path).status_code, 404)
        self.assertEqual(self.db.query(OrderItemReview).count(), 1)
        del self.app.dependency_overrides[require_customer]
        self.assertIn(self.client.request("DELETE", path).status_code, [401, 403])
        self.assertEqual(len(self.client.get("/api/product-reviews").json()), 1)

    def test_each_purchased_item_can_be_reviewed_once_with_valid_stars(self):
        second = Product(name="Ghế", price=200000, stock_quantity=5, status=True)
        self.db.add(second)
        self.db.commit()
        response = self.client.post("/api/orders/demo", json={"items": [
            {"product_id": self.product.id, "quantity": 1}, {"product_id": second.id, "quantity": 1}],
            "receiver_name": "A", "receiver_phone": "1", "shipping_address": "B"})
        self.assertEqual(response.status_code, 201)
        items = self.client.get("/api/orders").json()[0]["items"]
        for rating, content in [(0, "Tốt"), (6, "Tốt"), (True, "Tốt"), (5, "  "), (5, "x" * 2001)]:
            result = self.client.post("/api/product-reviews", json={"order_item_id": items[0]["id"], "rating": rating, "content": content})
            self.assertEqual(result.status_code, 422)
        for item in items:
            result = self.client.post("/api/product-reviews", json={"order_item_id": item["id"], "rating": 5, "content": "Tốt"})
            self.assertEqual(result.status_code, 201, result.text)
        self.assertEqual(self.db.query(OrderItemReview).count(), 2)
        self.assertEqual(self.client.get("/api/product-reviews").json()[0]["order_item_id"], items[-1]["id"])

    def online_order(self, method="CARD"):
        response = self.client.post("/api/orders", json={
            "items": [{"product_id": self.product.id, "quantity": 1}], "payment_method": method,
            "receiver_name": "Khách thử", "receiver_phone": "0901234567", "shipping_address": "Hà Nội"})
        self.assertEqual(response.status_code, 201, response.text)
        return response.json()["id"]

    def test_simulated_card_payment(self):
        order_id = self.online_order()
        self.assertEqual(self.db.get(Order, order_id).payment_status, "PENDING")
        pay = lambda card: self.client.post(f"/api/orders/{order_id}/pay", json={"card_number": card})
        self.assertEqual(pay("4000 0000 0000 0002").json()["payment_status"], "SUCCESS")  # số thẻ nào cũng được
        self.assertEqual(pay("").json()["payment_status"], "SUCCESS")  # idempotent

    def test_payment_access_rules(self):
        order_id = self.online_order()
        self.assertEqual(float(self.client.get("/api/orders").json()[0]["deposit"]), 345000)  # cọc 30% của 1.150.000 (đã gồm phí ship)
        self.app.dependency_overrides[require_customer] = lambda: self.other
        self.assertEqual(self.client.post(f"/api/orders/{order_id}/pay", json={}).status_code, 404)
        self.app.dependency_overrides[require_customer] = lambda: self.user
        self.assertEqual(self.client.post(f"/api/orders/{order_id}/pay", json={}).status_code, 200)
        self.assertEqual(self.client.post(f"/api/orders/{order_id}/pay", json={}).json()["payment_status"], "SUCCESS")

    def test_admin_cannot_confirm_unpaid_online_order(self):
        from routers.order_management import router as admin_router
        from utils.dependencies import require_admin
        self.app.include_router(admin_router)
        self.app.dependency_overrides[require_admin] = lambda: self.user
        order_id = self.online_order()
        url = f"/api/admin/orders/{order_id}/status"
        self.assertEqual(self.client.request("PATCH", url, {"status": "CONFIRMED"}).status_code, 409)
        self.client.post(f"/api/orders/{order_id}/pay", json={"card_number": "4242424242424242"})
        self.assertEqual(self.client.request("PATCH", url, {"status": "CONFIRMED"}).status_code, 200)


if __name__ == "__main__":
    unittest.main()
