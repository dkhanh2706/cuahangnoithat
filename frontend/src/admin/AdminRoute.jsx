import { Navigate, useLocation, Link } from "react-router-dom";
import { ShieldAlert, ArrowLeft, LogIn } from "lucide-react";

function AdminRoute({ children }) {
  const location = useLocation();
  const token = localStorage.getItem("access_token");
  const user = JSON.parse(localStorage.getItem("user") || "null");

  // Chưa đăng nhập -> Chuyển về trang đăng nhập
  if (!token) {
    return (
      <Navigate
        to="/login"
        state={{ from: location.pathname + location.search }}
        replace
      />
    );
  }

  // Hệ thống chỉ có đúng một ADMIN; backend vẫn kiểm tra lại mọi yêu cầu.
  const isSuperAdmin = user?.role === "ADMIN";

  if (!isSuperAdmin) {
    return (
      <div style={{
        minHeight: "100vh",
        display: "flex",
        alignItems: "center",
        justifyContent: "center",
        background: "#f3f1ec",
        color: "#111815",
        padding: "24px"
      }}>
        <div style={{
          maxWidth: "480px",
          width: "100%",
          background: "#ffffff",
          border: "1px solid rgba(190, 18, 60, 0.35)",
          borderRadius: "16px",
          padding: "36px 28px",
          textAlign: "center",
          boxShadow: "0 20px 40px rgba(0,0,0,0.4)",
          backdropFilter: "blur(12px)"
        }}>
          <div style={{
            width: "68px",
            height: "68px",
            borderRadius: "50%",
            background: "rgba(220, 38, 38, 0.15)",
            color: "#be123c",
            display: "flex",
            alignItems: "center",
            justifyContent: "center",
            margin: "0 auto 20px"
          }}>
            <ShieldAlert size={36} />
          </div>

          <h2 style={{ fontSize: "22px", fontWeight: "700", marginBottom: "12px", color: "#be123c" }}>
            Truy Cập Bị Từ Chối (403)
          </h2>

          <p style={{ fontSize: "14px", color: "#55605a", lineHeight: "1.6", marginBottom: "20px" }}>
            Trang quản trị chỉ dành riêng cho tài khoản quản trị viên duy nhất của hệ thống.
            <br />
            Tài khoản hiện tại của bạn không có thẩm quyền truy cập.
          </p>

          <div style={{ display: "flex", flexDirection: "column", gap: "10px" }}>
            <Link
              to="/"
              style={{
                display: "inline-flex",
                alignItems: "center",
                justifyContent: "center",
                gap: "8px",
                padding: "12px 20px",
                borderRadius: "8px",
                background: "#946a37",
                color: "#ffffff",
                fontWeight: "600",
                fontSize: "14px",
                textDecoration: "none",
                transition: "all 0.2s ease"
              }}
            >
              <ArrowLeft size={16} /> Quay về Trang chủ Cửa hàng
            </Link>

            <Link
              to="/login"
              style={{
                display: "inline-flex",
                alignItems: "center",
                justifyContent: "center",
                gap: "8px",
                padding: "12px 20px",
                borderRadius: "8px",
                background: "rgba(25, 30, 27, 0.07)",
                color: "#111815",
                fontWeight: "500",
                fontSize: "14px",
                textDecoration: "none",
                border: "1px solid rgba(255, 255, 255, 0.12)"
              }}
            >
              <LogIn size={16} /> Đăng nhập tài khoản khác
            </Link>
          </div>
        </div>
      </div>
    );
  }

  return children;
}

export default AdminRoute;
