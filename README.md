# CHNT — Website bán nội thất

Hướng dẫn cài đặt và chạy toàn bộ dự án (trang khách hàng + trang quản trị + cơ sở dữ liệu) bằng Docker.

## 1. Cài đặt (chỉ làm một lần)

1. Cài **Docker Desktop**: <https://www.docker.com/products/docker-desktop/>
   (Windows cần bật WSL 2, Docker Desktop sẽ tự hướng dẫn khi cài).
2. Mở Docker Desktop và đợi đến khi biểu tượng báo **Engine running**.
3. Cài **Git**: <https://git-scm.com/downloads>

Không cần cài Python, Node.js hay PostgreSQL.

## 2. Chạy dự án

Mở PowerShell (hoặc Terminal) rồi chạy:

```powershell
git clone https://github.com/dkhanh2706/cuahangnoithat.git
cd cuahangnoithat
docker compose up --build -d
```

Lần đầu cần có mạng và chờ vài phút để tải về. Khi các lệnh chạy xong, mở trình duyệt:

| Trang | Địa chỉ |
| --- | --- |
| Khách hàng | <http://localhost:8080> |
| Quản trị | <http://localhost:8080/admin> |

Tài khoản quản trị: `admin@gmail.com` / `1234567890`. Khách hàng có thể tự đăng ký tài khoản trên trang chủ.

## 3. Cơ sở dữ liệu

Dữ liệu (sản phẩm, đơn hàng, người dùng...) nằm trong file SQL [`database/chnt_dump.sql`](database/chnt_dump.sql). Docker **tự nạp file này** vào PostgreSQL ngay lần chạy đầu, không cần thao tác thêm.

Muốn xem dữ liệu bằng pgAdmin 4, kết nối tới server mới với: Host `localhost`, Port `5433`, Database `chnt`, User `postgres`, Password `chnt-local`.

Muốn tự nạp file SQL vào một PostgreSQL khác (không dùng Docker): tạo database rỗng rồi chạy

```powershell
psql -U postgres -d <ten_database> -f database/chnt_dump.sql
```

## 4. Các lệnh thường dùng

| Việc cần làm | Lệnh |
| --- | --- |
| Dừng (giữ dữ liệu) | `docker compose down` |
| Chạy lại | `docker compose up -d` |
| Xem lỗi backend | `docker compose logs backend` |
| Xóa sạch dữ liệu và nạp lại từ file SQL | `docker compose down -v` rồi `docker compose up --build -d` |

## 5. Lỗi thường gặp

- **Cổng 8080 đã bị dùng**: tạo file `.env` cạnh `docker-compose.yml` với nội dung `WEB_PORT=8081`, rồi chạy lại và mở `http://localhost:8081`.
- **`docker: command not found` / không kết nối được Docker**: chưa mở Docker Desktop hoặc Engine chưa chạy xong.
- **Trang không lên ngay**: đợi thêm 10–20 giây rồi tải lại; kiểm tra bằng `docker compose ps` (các dịch vụ phải ở trạng thái `healthy`/`Up`).
