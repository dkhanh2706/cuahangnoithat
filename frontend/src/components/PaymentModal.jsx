import { useState } from "react";
import { CreditCard, QrCode, X } from "lucide-react";
import api from "../services/api";
import "../styles/PaymentModal.css";

const money = value => Number(value).toLocaleString("vi-VN") + "₫";

// Cổng thanh toán GIẢ LẬP. Hạn/CVC chỉ để giống thật, không gửi lên server.
export default function PaymentModal({ order, onPaid, onLater }) {
  const [card, setCard] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const isCard = order.payment_method === "CARD";

  const pay = async event => {
    event.preventDefault();
    if (busy) return;
    setBusy(true);
    setError("");
    try {
      await api.post(`/api/orders/${order.id}/pay`, isCard ? { card_number: card } : {});
      onPaid();
    } catch (err) {
      setError(typeof err.response?.data?.detail === "string" ? err.response.data.detail : "Không thể thanh toán. Vui lòng thử lại.");
      setBusy(false);
    }
  };

  return (
    <div className="pay-overlay" role="dialog" aria-modal="true" aria-label="Thanh toán giả lập">
      <form className="pay-box" onSubmit={pay}>
        <button type="button" className="pay-close" aria-label="Thanh toán sau" onClick={onLater}><X size={18} /></button>
        <p className="pay-badge">THANH TOÁN GIẢ LẬP · không trừ tiền thật</p>
        <h2>{isCard ? <CreditCard size={22} /> : <QrCode size={22} />} Đơn {order.code}</h2>
        <strong className="pay-amount">{money(order.total)}</strong>
        {isCard ? (
          <>
            <label>Số thẻ thử<input inputMode="numeric" maxLength={23} placeholder="4242 4242 4242 4242" value={card} onChange={e => setCard(e.target.value)} disabled={busy} autoFocus /></label>
            <div className="pay-row">
              <label>Hết hạn<input placeholder="12/34" maxLength={5} disabled={busy} /></label>
              <label>CVC<input placeholder="123" maxLength={4} disabled={busy} /></label>
            </div>
            <small>Thẻ thành công: 4242 4242 4242 4242 · Thẻ bị từ chối: 4000 0000 0000 0002. Không nhập thẻ thật.</small>
          </>
        ) : (
          <>
            <div className="pay-qr" aria-label="Mã QR giả lập"><QrCode size={120} strokeWidth={1.2} /></div>
            <small>Quét mã bằng ứng dụng ngân hàng (giả lập), sau đó bấm nút bên dưới để xác nhận đã chuyển khoản.</small>
          </>
        )}
        {error && <p role="alert" className="pay-error">{error}</p>}
        <button className="pay-submit" type="submit" disabled={busy || (isCard && !card.trim())}>{busy ? "Đang xử lý..." : isCard ? "Thanh toán" : "Tôi đã chuyển khoản"}</button>
        <button type="button" className="pay-later" onClick={onLater} disabled={busy}>Thanh toán sau (đơn được giữ hàng)</button>
      </form>
    </div>
  );
}
