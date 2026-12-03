import { useEffect, useMemo, useState } from "react";
import { Link } from "react-router-dom";
import { Download, Search, X, ArrowUp, ArrowDown, ChevronsUpDown } from "lucide-react";
import api from "../../services/api";
import "../styles/Dashboard.css";
import "../styles/InventoryStats.css";

const money = (value) => `${Math.round(value || 0).toLocaleString("vi-VN")}₫`;
// Số lớn gọn cho thẻ và biểu đồ; bảng vẫn hiện đầy đủ.
const compact = (value) => {
  const v = Math.round(value || 0);
  const f = (n) => n.toLocaleString("vi-VN", { maximumFractionDigits: 2 });
  return v >= 1e9 ? `${f(v / 1e9)} tỷ₫` : v >= 1e6 ? `${f(v / 1e6)} triệu₫` : money(v);
};
const number = (value) => Number(value || 0).toLocaleString("vi-VN");
const RANGES = [30, 90, 365];
const PAGE = 30;
const BADGE = { out: "Hết hàng", low: "Sắp hết", slow: "Bán chậm", ok: "Bình thường" };
const COLUMNS = [["name", "Sản phẩm"], ["stock_quantity", "Tồn kho", true], ["stock_value", "Giá trị tồn", true], ["sold", "Đã bán", true]];

export default function InventoryStats() {
  const [days, setDays] = useState(30);
  const [state, setState] = useState("all");
  const [categoryId, setCategoryId] = useState("");
  const [q, setQ] = useState("");
  const [query, setQuery] = useState("");
  const [result, setResult] = useState(null); // { key, data }
  const [categories, setCategories] = useState([]);
  const [error, setError] = useState("");
  const [sort, setSort] = useState({ key: "stock_quantity", dir: 1 });
  const [visible, setVisible] = useState(PAGE);

  const params = { days, state, q: query, ...(categoryId ? { category_id: categoryId } : {}) };
  const key = JSON.stringify(params);
  const data = result?.data;
  const updating = result?.key !== key && !error;

  useEffect(() => {
    api.get("/api/categories").then((r) => setCategories(r.data)).catch(() => {});
  }, []);

  useEffect(() => {
    let active = true;
    api.get("/api/admin/inventory", { params: JSON.parse(key) })
      .then((r) => { if (active) { setResult({ key, data: r.data }); setError(""); } })
      .catch((err) => { if (active) setError(err.response?.data?.detail || "Không thể tải thống kê tồn kho."); });
    return () => { active = false; };
  }, [key]);

  // Đợi người dùng ngừng gõ rồi mới gọi API
  useEffect(() => {
    const timer = setTimeout(() => setQuery(q), 300);
    return () => clearTimeout(timer);
  }, [q]);

  const items = useMemo(() => {
    if (!data) return [];
    const { key: k, dir } = sort;
    return [...data.items].sort((a, b) => {
      const x = a[k], y = b[k];
      return (typeof x === "string" ? x.localeCompare(y, "vi") : x - y) * dir || a.id - b.id;
    });
  }, [data, sort]);

  const pick = (setter) => (value) => { setter(value); setVisible(PAGE); };
  const sortBy = (k) => setSort((s) => (s.key === k ? { key: k, dir: -s.dir } : { key: k, dir: k === "name" ? 1 : -1 }));

  const exportCsv = async () => {
    try {
      const response = await api.get("/api/admin/inventory/export", { params, responseType: "blob" });
      const url = URL.createObjectURL(response.data);
      const link = document.createElement("a");
      link.href = url;
      link.download = "thong-ke-ton-kho.csv";
      link.click();
      URL.revokeObjectURL(url);
    } catch {
      setError("Không thể xuất báo cáo. Vui lòng thử lại.");
    }
  };

  const s = data?.summary;
  const filtered = categoryId || query;
  const tabs = s && [["all", "Tất cả", s.products], ["out", "Hết hàng", s.out], ["low", "Sắp hết", s.low], ["slow", "Bán chậm", s.slow]];

  return (
    <div className="admin-page-container dash-page inv-page">
      <div className="admin-page-header">
        <div className="header-text">
          <span className="header-eyebrow">KHO HÀNG</span>
          <h1>Thống kê tồn kho</h1>
          <p>Giá trị tồn tính theo giá bán. "Đã bán" là đơn chưa hủy trong kỳ, không tính đơn demo.</p>
        </div>
        <div className="dash-toolbar">
          <div className="dash-range" role="group" aria-label="Kỳ tính số đã bán">
            {RANGES.map((value) => (
              <button key={value} type="button" aria-pressed={value === days} className={value === days ? "active" : ""} onClick={() => setDays(value)}>{value} ngày</button>
            ))}
          </div>
          <button type="button" className="dash-refresh" onClick={exportCsv} disabled={!data}><Download size={15} /> Xuất CSV</button>
        </div>
      </div>

      {error && <div className="dash-error" role="alert">{error}</div>}
      {!data && !error && <p className="dash-loading" role="status">Đang tải số liệu...</p>}

      {data && (
        <>
          <section className="inv-summary" aria-label="Tổng quan kho">
            <div><span>Tổng tồn kho</span><strong>{number(s.units)} <small>cái</small></strong></div>
            <div><span>Giá trị tồn</span><strong title={money(s.value)}>{compact(s.value)}</strong></div>
            <div className={s.out + s.low ? "warn" : ""}>
              <span>Cần nhập thêm</span>
              <strong>{s.out + s.low} <small>sản phẩm</small></strong>
            </div>
          </section>

          <section className="dash-card inv-main" aria-busy={updating}>
            <div className="inv-tabs" role="group" aria-label="Lọc theo tình trạng">
              {tabs.map(([id, label, count]) => (
                <button key={id} type="button" className={`${id}${state === id ? " active" : ""}`} aria-pressed={state === id} onClick={() => pick(setState)(id)}>
                  {label} <b>{count}</b>
                </button>
              ))}
            </div>

            <div className="inv-filters">
              <label className="inv-search">
                <Search size={16} aria-hidden="true" />
                <input type="search" aria-label="Tìm sản phẩm" placeholder="Tìm tên sản phẩm..." value={q} onChange={(e) => pick(setQ)(e.target.value)} maxLength={100} />
              </label>
              <select value={categoryId} onChange={(e) => pick(setCategoryId)(e.target.value)} aria-label="Lọc theo danh mục">
                <option value="">Mọi danh mục</option>
                {categories.map((c) => <option key={c.id} value={c.id}>{c.name}</option>)}
              </select>
              {filtered && <button type="button" className="inv-clear" onClick={() => { setCategoryId(""); setQ(""); setQuery(""); }}><X size={14} /> Bỏ lọc</button>}
            </div>

            {items.length === 0 ? (
              <p className="dash-empty">Không có sản phẩm phù hợp.</p>
            ) : (
              <div className={`inv-table-wrap${updating ? " updating" : ""}`}>
                <table className="inv-table">
                  <caption className="sr-only">Tồn kho theo sản phẩm</caption>
                  <thead>
                    <tr>
                      {COLUMNS.map(([k, label, numeric]) => (
                        <th key={k} scope="col" className={numeric ? "num" : ""}
                          aria-sort={sort.key === k ? (sort.dir === 1 ? "ascending" : "descending") : "none"}>
                          <button type="button" onClick={() => sortBy(k)}>
                            {k === "sold" ? `${label} ${days} ngày` : label}
                            {sort.key === k ? (sort.dir === 1 ? <ArrowUp size={14} /> : <ArrowDown size={14} />) : <ChevronsUpDown size={14} className="idle" />}
                          </button>
                        </th>
                      ))}
                    </tr>
                  </thead>
                  <tbody>
                    {items.slice(0, visible).map((i) => (
                      <tr key={i.id} className={i.status ? "" : "locked"}>
                        <td className="inv-name">
                          <strong>{i.name}</strong>
                          <small>{i.category}{!i.status && " · Đã khóa"}</small>
                        </td>
                        <td data-label="Tồn kho" className="num">
                          <span className="inv-qty">{number(i.stock_quantity)}</span>
                          {i.state !== "ok" && <span className={`inv-badge ${i.state}`}>{BADGE[i.state]}</span>}
                        </td>
                        <td data-label="Giá trị tồn" className="num">{money(i.stock_value)}</td>
                        <td data-label="Đã bán" className="num">{number(i.sold)}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
            {items.length > visible && (
              <button type="button" className="inv-more" onClick={() => setVisible((v) => v + PAGE)}>
                Hiển thị thêm ({items.length - visible} sản phẩm còn lại)
              </button>
            )}
            <Link to="/admin/products" className="dash-link">Điều chỉnh tồn kho trong Quản lý sản phẩm →</Link>
          </section>

          <details className="dash-card inv-cats-box">
            <summary>Xem tồn kho theo danh mục</summary>
            <table className="inv-table inv-cats-table">
              <thead><tr><th scope="col">Danh mục</th><th scope="col" className="num">Sản phẩm</th><th scope="col" className="num">Số lượng</th><th scope="col" className="num">Giá trị</th></tr></thead>
              <tbody>
                {data.by_category.map((c) => (
                  <tr key={c.name}><td>{c.name}</td><td className="num">{c.products}</td><td className="num">{number(c.units)}</td><td className="num">{money(c.value)}</td></tr>
                ))}
              </tbody>
            </table>
          </details>
        </>
      )}
    </div>
  );
}
