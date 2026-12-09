import { useEffect, useRef, useState } from "react";
import { Link, useLocation } from "react-router-dom";
import { MessageSquare, Package, Star, Trash2 } from "lucide-react";
import api from "../services/api";
import { productImageUrl } from "../services/media";
import ReviewCard from "../components/ReviewCard";
import PaymentModal from "../components/PaymentModal";
import ConfirmModal from "../components/ConfirmModal";
import "../styles/Reviews.css";

const money = value => Number(value).toLocaleString("vi-VN") + "₫";
const message = err => typeof err.response?.data?.detail === "string" ? err.response.data.detail : "Không thể kết nối. Vui lòng thử lại.";
const statusLabels = { PENDING: "Chờ xác nhận", CONFIRMED: "Đã xác nhận", SHIPPING: "Đang giao hàng", COMPLETED: "Đã giao hàng", CANCELLED: "Đã hủy" };

export default function OrderHistory() {
  const location = useLocation();
  const [orders, setOrders] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [hasMore, setHasMore] = useState(false);
  const [selected, setSelected] = useState(null);
  const [rating, setRating] = useState(5);
  const [content, setContent] = useState("");
  const [sending, setSending] = useState(false);
  const [payOrder, setPayOrder] = useState(null);
  const [returnOrder, setReturnOrder] = useState(null);
  const [returnNote, setReturnNote] = useState("");
  const [returnFiles, setReturnFiles] = useState([]);
  const [returning, setReturning] = useState(false);
  const [cancelTarget, setCancelTarget] = useState(null);
  const [cancelling, setCancelling] = useState(false);
  const [reviewTarget, setReviewTarget] = useState(null);
  const successNotice = { paid: "Thanh toán thành công! Đơn đang chờ xác nhận.", unpaid: "Đã tạo đơn. Bạn có thể bấm \"Thanh toán\" bên dưới để hoàn tất." };
  const [notice, setNotice] = useState(location.state?.checkoutSuccess ? successNotice[location.state.checkoutSuccess] || "Đặt hàng thành công! Đơn đang chờ xác nhận. Bạn thanh toán khi nhận hàng." : "");
  const [revision, setRevision] = useState(0);
  const submitLock = useRef(false);
  const deleteLock = useRef(false);
  const [deletingId, setDeletingId] = useState(null);

  useEffect(() => {
    let active = true;
    api.get("/api/orders").then(({ data }) => {
      if (active) { setOrders(data); setHasMore(data.length === 20); }
    }).catch(err => { if (active) setError(message(err)); }).finally(() => { if (active) setLoading(false); });
    return () => { active = false; };
  }, [revision]);

  async function loadMore() {
    setLoading(true);
    setError("");
    try {
      const { data } = await api.get("/api/orders", { params: { offset: orders.length } });
      setOrders(previous => [...previous, ...data]); setHasMore(data.length === 20);
    } catch (err) { setError(message(err)); }
    finally { setLoading(false); }
  }

  async function submit(event) {
    event.preventDefault();
    if (submitLock.current || !content.trim()) return;
    submitLock.current = true; setSending(true); setNotice("");
    try {
      const { data } = await api.post("/api/product-reviews", { order_item_id: selected.id, rating, content: content.trim() });
      setOrders(previous => previous.map(order => ({ ...order, items: order.items.map(item => item.id === selected.id ? { ...item, review: data } : item) })));
      setSelected(null); setContent(""); setRating(5);
      setNotice("Cảm ơn bạn! Đánh giá đã hiển thị trên trang chủ.");
      window.dispatchEvent(new Event("reviews-updated"));
    } catch (err) { setNotice(message(err)); }
    finally { submitLock.current = false; setSending(false); }
  }

  const cancelPolicy = order => order.payment_status !== "SUCCESS" ? "" : order.status === "PENDING" ? `Bạn sẽ được hoàn 100% tiền cọc (${money(order.deposit)}).` : `Đơn đã được xác nhận nên chỉ hoàn 15% giá trị đơn (${money(Number(order.deposit) / 2)}).`;

  async function cancelOrder() {
    if (cancelling) return;
    setCancelling(true); setNotice("");
    try {
      const { data } = await api.post(`/api/orders/${cancelTarget.id}/cancel`);
      setNotice(Number(data.refund_amount) > 0 ? `Đã hủy đơn hàng. Hoàn lại tiền cọc ${money(data.refund_amount)}.` : "Đã hủy đơn hàng.");
      setRevision(value => value + 1);
    } catch (err) { setNotice(message(err)); }
    finally { setCancelling(false); setCancelTarget(null); }
  }

  async function sendReturn(event) {
    event.preventDefault();
    if (returning) return;
    setReturning(true); setNotice("");
    const data = new FormData();
    data.append("note", returnNote.trim());
    returnFiles.forEach(file => data.append("files", file));
    try {
      await api.post(`/api/orders/${returnOrder.id}/return-request`, data, { headers: { "Content-Type": "multipart/form-data" } });
      setNotice("Đã gửi yêu cầu. Cửa hàng sẽ xem ảnh khui hàng và phản hồi bạn sớm.");
      setReturnOrder(null); setReturnNote(""); setReturnFiles([]);
      setRevision(value => value + 1);
    } catch (err) { setNotice(message(err)); }
    finally { setReturning(false); }
  }

  async function deleteReview() {
    const item = reviewTarget;
    if (deleteLock.current || sending) return;
    deleteLock.current = true;
    setDeletingId(item.review.id);
    setNotice("");
    try {
      await api.delete(`/api/product-reviews/${item.review.id}`);
      setOrders(previous => previous.map(order => ({ ...order, items: order.items.map(product => product.id === item.id ? { ...product, review: null } : product) })));
      setNotice("Đã xóa đánh giá. Bạn có thể đánh giá lại sản phẩm này.");
      window.dispatchEvent(new Event("reviews-updated"));
    } catch (err) { setNotice(message(err)); }
    finally { deleteLock.current = false; setDeletingId(null); setReviewTarget(null); }
  }

  return (
    <main className="reviews-page order-history">
      <Link to="/">Trang chủ</Link>
      <h1>Lịch sử đơn hàng</h1>
      <p>Theo dõi tiến độ giao hàng và thanh toán khi nhận hàng. Bạn có thể đánh giá sau khi đơn hoàn tất.</p>
      <button disabled={loading} onClick={() => { setLoading(true); setError(""); setRevision(value => value + 1); }}>Cập nhật trạng thái</button>
      {notice && <p role="status" className="order-notice">{notice}</p>}
      {error && <p role="alert">{error} <button onClick={() => window.location.reload()}>Thử lại</button></p>}
      {!loading && !error && orders.length === 0 && <section className="review-panel order-empty"><Package size={40} /><h2>Bạn chưa có đơn hàng</h2><Link to="/products">Khám phá nội thất</Link></section>}
      {orders.map(order => <article className="review-panel order-card" key={order.id}>
        <header className="order-card-heading"><div><strong>{order.code}</strong><p>{new Date(order.created_at).toLocaleString("vi-VN")}</p>{order.code.startsWith("DEMO-") && <small>Đơn demo cũ · Không thu tiền thật</small>}<p>{order.receiver_name} · {order.receiver_phone}</p><p>{order.shipping_address}</p></div><span className="order-payment">{statusLabels[order.status]}<br /><small>{order.payment_status === "SUCCESS" ? (order.payment_method === "COD" ? "Đã thanh toán" : "Đã đặt cọc 30%") : order.status === "CANCELLED" ? (Number(order.refund_amount) > 0 ? `Đã hoàn cọc ${money(order.refund_amount)}` : order.payment_status === "SUCCESS" ? "Không hoàn cọc" : "Đã hủy thanh toán") : (order.payment_method === "COD" ? "COD · Chưa thu tiền" : "Chưa đặt cọc")}</small>{order.payment_method !== "COD" && order.payment_status === "PENDING" && order.status === "PENDING" && <><br /><button type="button" onClick={() => setPayOrder(order)}>Đặt cọc</button></>}{["PENDING", "CONFIRMED"].includes(order.status) && <><br /><button type="button" onClick={() => setCancelTarget(order)}>Hủy đơn</button></>}{order.status === "SHIPPING" && order.return_status !== "REQUESTED" && <><br /><button type="button" onClick={() => { setReturnOrder(returnOrder?.id === order.id ? null : order); setReturnNote(""); setReturnFiles([]); }}>Báo giao sai hàng</button></>}</span></header>
        {order.status === "SHIPPING" && order.return_status === "REQUESTED" && <p className="order-notice">Yêu cầu giao sai hàng của bạn đang chờ cửa hàng xem xét.</p>}
        {order.status === "SHIPPING" && order.return_status === "REJECTED" && <p className="order-notice">Cửa hàng đã từ chối yêu cầu: {order.return_response}. Bạn có thể gửi lại kèm ảnh rõ hơn.</p>}
        {order.status === "CANCELLED" && order.return_status === "APPROVED" && <p className="order-notice">Yêu cầu giao sai hàng đã được duyệt. Đơn được hủy và hoàn 100% tiền cọc.</p>}
        {returnOrder?.id === order.id && <form className="order-review-form" onSubmit={sendReturn}>
          <p>Hãy khui hàng và chụp rõ sản phẩm nhận được (tối đa 5 ảnh) <strong>trước khi thanh toán phần còn lại</strong>. Nếu cửa hàng xác nhận giao sai, bạn được hoàn 100% tiền cọc.</p>
          <label htmlFor={`return-note-${order.id}`}>Mô tả vấn đề</label>
          <textarea id={`return-note-${order.id}`} required maxLength={500} rows={3} value={returnNote} onChange={event => setReturnNote(event.target.value)} disabled={returning} placeholder="Ví dụ: đặt bàn màu nâu nhưng nhận màu trắng" />
          <input type="file" accept="image/jpeg,image/png,image/webp" multiple required disabled={returning} onChange={event => setReturnFiles([...event.target.files].slice(0, 5))} />
          <small>{returnFiles.length}/5 ảnh · JPG, PNG hoặc WebP, mỗi ảnh tối đa 10 MB</small>
          <div><button disabled={returning || !returnNote.trim() || !returnFiles.length}>{returning ? "Đang gửi..." : "Gửi yêu cầu"}</button> <button type="button" disabled={returning} onClick={() => setReturnOrder(null)}>Đóng</button></div>
        </form>}
        {order.items.map(item => <div className="order-product-block" key={item.id}>
          <div className="order-product-row">
            {item.image_url ? <img src={productImageUrl(item.image_url)} alt={item.product_name} /> : <div className="order-image-placeholder"><Package /></div>}
            <div className="order-product-info"><h2>{item.product_name}</h2><p>{money(item.unit_price)} × {item.quantity}</p><strong>{money(item.subtotal)}</strong></div>
            {!item.review && order.payment_status === "SUCCESS" && order.status !== "CANCELLED" && <button className="order-comment" aria-expanded={selected?.id === item.id} aria-controls={`review-form-${item.id}`} onClick={() => { setSelected(selected?.id === item.id ? null : item); setContent(""); setRating(5); setNotice(""); }} disabled={sending}><MessageSquare size={18} /> Đánh giá</button>}
          </div>
          {item.review && <div className="order-existing-review"><ReviewCard review={item.review} /><button type="button" className="delete-review-btn" onClick={() => setReviewTarget(item)} disabled={deletingId !== null || sending}><Trash2 size={16} />{deletingId === item.review.id ? "Đang xóa..." : "Xóa đánh giá"}</button></div>}
          {selected?.id === item.id && <form id={`review-form-${item.id}`} className="order-review-form" onSubmit={submit}>
            <fieldset disabled={sending}><legend>Chọn số sao</legend><div className="rating-buttons">{[1, 2, 3, 4, 5].map(value => <button type="button" key={value} aria-label={`${value} sao`} aria-pressed={rating === value} onClick={() => setRating(value)}><Star fill={value <= rating ? "currentColor" : "none"} /></button>)}</div></fieldset>
            <label htmlFor={`content-${item.id}`}>Cảm nhận về {item.product_name}</label>
            <textarea id={`content-${item.id}`} required maxLength={2000} rows={4} value={content} onChange={event => setContent(event.target.value)} disabled={sending} placeholder="Chất liệu, màu sắc, độ thoải mái, cách bài trí..." />
            <small>{content.length}/2000 ký tự · Ảnh sản phẩm được đính kèm tự động</small>
            <div><button disabled={sending || !content.trim()}>{sending ? "Đang gửi..." : "Gửi đánh giá"}</button> <button type="button" disabled={sending} onClick={() => setSelected(null)}>Đóng</button></div>
          </form>}
        </div>)}
        <footer className="order-total">Tổng đơn hàng <strong>{money(order.total)}</strong>{order.payment_method !== "COD" && order.status !== "CANCELLED" && <small> · {order.payment_status === "SUCCESS" ? `Đã cọc ${money(order.deposit)} · Còn thu khi nhận hàng ${money(Number(order.total) - Number(order.deposit))}` : `Cần cọc ${money(order.deposit)}`}</small>}</footer>
      </article>)}
      {payOrder && <PaymentModal order={payOrder} onLater={() => setPayOrder(null)} onPaid={() => { setPayOrder(null); setNotice("Đặt cọc thành công! Cửa hàng sẽ duyệt đơn và liên hệ bàn giao."); setRevision(v => v + 1); }} />}
      {cancelTarget && <ConfirmModal title={`Hủy đơn ${cancelTarget.code}?`} confirmLabel="Xác nhận hủy đơn" cancelLabel="Giữ lại đơn" busy={cancelling} onConfirm={cancelOrder} onClose={() => setCancelTarget(null)}>
        <p>Bạn có chắc muốn hủy đơn hàng này không? Thao tác không thể hoàn tác.</p>
        {cancelPolicy(cancelTarget) && <p className="pay-badge">{cancelPolicy(cancelTarget)}</p>}
      </ConfirmModal>}
      {reviewTarget && <ConfirmModal title="Xóa đánh giá này?" confirmLabel="Xóa đánh giá" busy={deletingId !== null} onConfirm={deleteReview} onClose={() => setReviewTarget(null)}>
        <p>Bạn có thể viết lại đánh giá sau khi xóa.</p>
      </ConfirmModal>}
      {loading && <p role="status">Đang tải đơn hàng...</p>}
      {hasMore && <button disabled={loading} onClick={loadMore}>Xem thêm đơn hàng</button>}
    </main>
  );
}
