import { useState } from "react";
import { Wallet, X } from "lucide-react";
import api from "../services/api";
import "../styles/PaymentModal.css";

const money = value => Number(value).toLocaleString("vi-VN") + "₫";

// Đặt cọc GIẢ LẬP: không nhập thẻ, không trừ tiền thật.
export default function PaymentModal({ order, onPaid, onLater }) {
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const balance = Number(order.total) - Number(order.deposit);

  const pay = async event => {
    event.preventDefault();
    if (busy) return;
    setBusy(true);
    setError("");
    try {
      await api.post(`/api/orders/${order.id}/pay`, {});
      onPaid();
    } catch (err) {
      setError(typeof err.response?.data?.detail === "string" ? err.response.data.detail : "Không thể đặt cọc. Vui lòng thử lại.");
      setBusy(false);
    }
  };

  return (
    <div className="pay-overlay" role="dialog" aria-modal="true" aria-label="Đặt cọc giả lập">
      <form className="pay-box" onSubmit={pay}>
        <button type="button" className="pay-close" aria-label="Đặt cọc sau" onClick={onLater}><X size={18} /></button>
        <p className="pay-badge">ĐẶT CỌC GIẢ LẬP · không trừ tiền thật</p>
        <h2><Wallet size={22} /> Đơn {order.code}</h2>
        <small>Tổng giá trị đơn hàng: {money(order.total)}</small>
        <strong className="pay-amount">Cọc trước 30%: {money(order.deposit)}</strong>
        <small>Phần còn lại {money(balance)} thanh toán khi nhận hàng. Cửa hàng sẽ duyệt đơn, liên hệ và bàn giao sau khi bạn đặt cọc.</small>
        {error && <p role="alert" className="pay-error">{error}</p>}
        <button className="pay-submit" type="submit" disabled={busy}>{busy ? "Đang xử lý..." : "Xác nhận đặt cọc"}</button>
        <button type="button" className="pay-later" onClick={onLater} disabled={busy}>Đặt cọc sau (đơn được giữ hàng 30 phút)</button>
      </form>
    </div>
  );
}
