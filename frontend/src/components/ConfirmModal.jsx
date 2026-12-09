import "../styles/PaymentModal.css";

// Khung xác nhận thay cho window.confirm.
export default function ConfirmModal({ title, children, confirmLabel = "Xác nhận", cancelLabel = "Giữ lại", busy = false, onConfirm, onClose }) {
  return (
    <div className="pay-overlay" role="presentation" onClick={() => !busy && onClose()}>
      <div className="pay-box" role="dialog" aria-modal="true" aria-labelledby="confirm-title" onClick={event => event.stopPropagation()}>
        <h2 id="confirm-title">{title}</h2>
        {children}
        <button type="button" className="pay-submit" disabled={busy} onClick={onConfirm}>{busy ? "Đang xử lý..." : confirmLabel}</button>
        <button type="button" className="pay-later" disabled={busy} onClick={onClose}>{cancelLabel}</button>
      </div>
    </div>
  );
}
