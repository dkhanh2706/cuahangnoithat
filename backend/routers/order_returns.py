"""Khách báo giao sai hàng kèm ảnh khui hàng; admin duyệt (hoàn 100% cọc) hoặc từ chối."""
from uuid import uuid4
from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session
import config
from database.database import get_db
from models.order_review import Order
from models.user import User
from routers.order_management import apply_cancel, serialize
from services.image_processing import ImageRejected, MAX_UPLOAD_BYTES, process_image
from utils.dependencies import require_admin, require_customer

router = APIRouter(prefix="/api", tags=["Order returns"])
RETURN_DIR = config.UPLOADS_DIR / "returns"
MAX_PHOTOS = 5


@router.post("/orders/{order_id}/return-request")
async def request_return(order_id: int, note: str = Form(..., min_length=1, max_length=500),
                         files: list[UploadFile] = File(...),
                         db: Session = Depends(get_db), user: User = Depends(require_customer)):
    note = note.strip()
    if not note:
        raise HTTPException(422, "Vui lòng mô tả vấn đề của hàng nhận được.")
    if not 1 <= len(files) <= MAX_PHOTOS:
        raise HTTPException(422, f"Vui lòng gửi từ 1 đến {MAX_PHOTOS} ảnh khui hàng.")
    contents = []
    for file in files:
        try:
            contents.append(await file.read(MAX_UPLOAD_BYTES + 1))
        finally:
            await file.close()
    saved = []
    try:
        order = db.query(Order).filter_by(id=order_id).with_for_update().first()
        if not order or order.user_id != user.id:
            raise HTTPException(404, "Không tìm thấy đơn hàng.")
        if order.status != "SHIPPING":
            raise HTTPException(409, "Chỉ gửi được yêu cầu khi đơn đang giao hoặc vừa giao tới.")
        if order.return_status == "REQUESTED":
            raise HTTPException(409, "Yêu cầu của bạn đang chờ cửa hàng xem xét.")
        RETURN_DIR.mkdir(parents=True, exist_ok=True)
        for data in contents:
            try:
                saved.append("/uploads/returns/" + process_image(data, str(RETURN_DIR), uuid4().hex))
            except ImageRejected as error:
                raise HTTPException(400, str(error))
        order.return_status, order.return_note, order.return_response = "REQUESTED", note, None
        order.return_evidence = "\n".join(saved)
        db.commit()
    except Exception:
        db.rollback()
        for url in saved:
            (config.UPLOADS_DIR / url.removeprefix("/uploads/")).unlink(missing_ok=True)
        raise
    return {"id": order.id, "return_status": order.return_status}


class ReviewInput(BaseModel):
    approve: bool
    note: str = Field(default="", max_length=300)


@router.post("/admin/orders/{order_id}/return")
def review_return(order_id: int, data: ReviewInput, db: Session = Depends(get_db), admin=Depends(require_admin)):
    note = data.note.strip()
    if not data.approve and not note:
        raise HTTPException(422, "Vui lòng nhập lý do từ chối.")
    try:
        order = db.query(Order).filter_by(id=order_id).with_for_update().first()
        if not order:
            raise HTTPException(404, "Không tìm thấy đơn hàng.")
        if order.status != "SHIPPING" or order.return_status != "REQUESTED":
            raise HTTPException(409, "Không có yêu cầu trả hàng nào đang chờ duyệt. Vui lòng tải lại.")
        order.return_response = note or None
        if data.approve:
            order.return_status = "APPROVED"
            apply_cancel(db, order, f"Giao sai hàng (đã duyệt): {order.return_note}"[:300], "SHOP")
        else:
            order.return_status = "REJECTED"
        db.commit()
        db.refresh(order)
        return serialize(order)
    except Exception:
        db.rollback()
        raise
