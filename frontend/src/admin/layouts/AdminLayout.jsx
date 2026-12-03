import { useState } from "react";
import { Link, NavLink, useNavigate, useLocation, Outlet } from "react-router-dom";
import {
  Users,
  Package,
  LogOut,
  Menu,
  X,
  Crown,
  ShieldCheck,
  ChevronRight,
  Sparkles,
  MessageCircle,
  ClipboardList,
  Mail,
  LayoutDashboard,
  Bell,
  Boxes,
} from "lucide-react";
import { endSession } from "../../services/session";
import usePendingOrders from "../hooks/usePendingOrders";
import "../styles/Admin.css";

function AdminLayout({ children }) {
  const navigate = useNavigate();
  const location = useLocation();
  const [sidebarOpen, setSidebarOpen] = useState(false);

  const user = JSON.parse(localStorage.getItem("user") || "null");
  const { pending, newOrder, dismissNewOrder } = usePendingOrders();

  const handleLogout = () => {
    endSession();
    navigate("/login");
    window.location.reload();
  };

  const getPageTitle = () => {
    if (location.pathname.includes("/admin/orders")) return "Quản Lý Đơn Hàng";
    if (location.pathname.includes("/admin/inventory")) return "Thống Kê Tồn Kho";
    if (location.pathname.includes("/admin/subscribers")) return "Đăng Ký Nhận Tin";
    if (location.pathname.includes("/admin/chat")) return "Tư Vấn Khách Hàng";
    if (location.pathname.includes("/admin/products")) return "Quản Lý Sản Phẩm";
    if (location.pathname.includes("/admin/users")) return "Quản Lý Tài Khoản Người Dùng";
    if (location.pathname === "/admin") return "Tổng Quan";
    return "Bảng Quản Trị Hệ Thống";
  };

  return (
    <div className={`admin-root${location.pathname.startsWith("/admin/chat") ? " admin-chat-root" : ""}`}>
      {/* Mobile Backdrop */}
      {sidebarOpen && (
        <div
          className="admin-sidebar-backdrop"
          onClick={() => setSidebarOpen(false)}
        />
      )}

      {/* Admin Sidebar */}
      <aside className={`admin-sidebar ${sidebarOpen ? "open" : ""}`}>
        <div className="admin-sidebar-header">
          <Link to="/admin" className="admin-brand">
            <div className="admin-brand-icon">
              <span>C</span>
              <Crown size={14} className="brand-crown" />
            </div>
            <div className="admin-brand-text">
              <h2>CHNT</h2>
              <span className="brand-badge">ADMIN PORTAL</span>
            </div>
          </Link>
          <button
            className="admin-sidebar-close"
            onClick={() => setSidebarOpen(false)}
            aria-label="Close Sidebar"
          >
            <X size={20} />
          </button>
        </div>

        <div className="admin-sidebar-nav">
          <div className="nav-group-title">QUẢN TRỊ HỆ THỐNG</div>

          <NavLink to="/admin" end className={({ isActive }) => `admin-nav-item${isActive ? " active" : ""}`} onClick={() => setSidebarOpen(false)}>
            <LayoutDashboard size={18} /><span>Tổng quan</span>
          </NavLink>

          <NavLink to="/admin/users" className={({ isActive }) => `admin-nav-item${isActive ? " active" : ""}`} onClick={() => setSidebarOpen(false)}>
            <Users size={18} /><span>Quản lý Người dùng</span>
          </NavLink>

          <NavLink to="/admin/products" className={({ isActive }) => `admin-nav-item${isActive ? " active" : ""}`} onClick={() => setSidebarOpen(false)}>
            <Package size={18} /><span>Quản lý Sản phẩm</span>
          </NavLink>

          <NavLink to="/admin/chat" className={({ isActive }) => `admin-nav-item${isActive ? " active" : ""}`} onClick={() => setSidebarOpen(false)}>
            <MessageCircle size={18} /><span>Tư vấn khách hàng</span>
          </NavLink>
          <NavLink to="/admin/orders" className={({ isActive }) => `admin-nav-item${isActive ? " active" : ""}`} onClick={() => setSidebarOpen(false)}>
            <ClipboardList size={18} /><span>Quản lý Đơn hàng</span>
            {pending > 0 && <span className="admin-nav-badge" aria-label={`${pending} đơn chờ xác nhận`}>{pending}</span>}
          </NavLink>
          <NavLink to="/admin/inventory" className={({ isActive }) => `admin-nav-item${isActive ? " active" : ""}`} onClick={() => setSidebarOpen(false)}>
            <Boxes size={18} /><span>Thống kê Tồn kho</span>
          </NavLink>
          <NavLink to="/admin/subscribers" className={({ isActive }) => `admin-nav-item${isActive ? " active" : ""}`} onClick={() => setSidebarOpen(false)}>
            <Mail size={18} /><span>Đăng ký nhận tin</span>
          </NavLink>

        </div>

        {/* Sidebar Footer with Admin Profile */}
        <div className="admin-sidebar-footer">
          <div className="admin-user-pill">
            <div className="admin-avatar-small">
              {user?.full_name?.charAt(0)?.toUpperCase() || "A"}
              <ShieldCheck size={12} className="avatar-shield" />
            </div>
            <div className="admin-user-info">
              <span className="admin-user-name">
                {user?.full_name || "Admin HDK"}
              </span>
              <span className="admin-user-email">
                {user?.email}
              </span>
            </div>
          </div>

          <button
            className="admin-logout-btn"
            onClick={handleLogout}
            title="Đăng xuất khỏi trang quản trị"
          >
            <LogOut size={16} />
            <span>Đăng xuất</span>
          </button>
        </div>
      </aside>

      {/* Main Admin Area */}
      <div className="admin-main-wrapper">
        {/* Top Navbar */}
        <header className="admin-topbar">
          <div className="admin-topbar-left">
            <button
              className="admin-mobile-menu-btn"
              onClick={() => setSidebarOpen(true)}
              aria-label="Toggle menu"
            >
              <Menu size={22} />
            </button>

            <div className="admin-breadcrumb">
              <span className="bc-root">Admin</span>
              <ChevronRight size={14} className="bc-sep" />
              <span className="bc-current">{getPageTitle()}</span>
            </div>
          </div>

          <div className="admin-topbar-right">
            <div className="admin-system-status">
              <span className="status-indicator-dot" />
              <span>Hệ thống trực tuyến</span>
            </div>

            <div className="admin-header-profile">
              <div className="profile-badge">
                <Sparkles size={13} />
                <span>Super Admin</span>
              </div>
            </div>
          </div>
        </header>

        {newOrder && (
          <div className="admin-new-order-toast" role="status">
            <Bell size={16} />
            <span>Có đơn hàng mới đang chờ xác nhận.</span>
            <Link to="/admin/orders" onClick={dismissNewOrder}>Xem đơn</Link>
            <button type="button" onClick={dismissNewOrder} aria-label="Đóng thông báo"><X size={14} /></button>
          </div>
        )}

        {/* Content Body */}
        <main className="admin-content-area">
          {children || <Outlet />}
        </main>
      </div>
    </div>
  );
}

export default AdminLayout;
