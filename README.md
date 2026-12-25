# CT LMS - Hệ thống quản lý học trực tuyến phân tán (.NET 8)

## Kiến trúc hệ thống
- **Platform:** .NET 8 (C#), ASP.NET Core Web API.
- **API Gateway:** Ocelot Gateway (Port `5200`) — Reverse Proxy, routing tập trung, rate limiting, response compression.
- **Microservices:**
  - `API_Login` (Port `5201`): Đăng nhập, đăng ký công khai (`Học viên` / yêu cầu `Giảng viên`), JWT & Refresh Token Rotation, khôi phục dữ liệu mẫu (`DB/03_SeedMau.sql`), Background Worker Queue (`Channel<T>`).
  - `API_Admin` (Port `5202`): Quản lý người dùng & xác minh giảng viên (`PUT /api/NguoiDung/XacMinhGiangVien/{id}`), danh mục khóa học, phê duyệt khóa học, báo cáo thống kê và Audit Logs.
  - `API_GiangVien` (Port `5203`): Quản lý khóa học, bài giảng, upload file an toàn, ngân hàng câu hỏi kiểm tra, xuất bảng điểm Excel.
  - `API_SinhVien` (Port `5204`): Ghi danh, học tuần tự (Drip Content), thi trắc nghiệm có đếm giờ và phát hiện chuyển tab, cấp và xác thực chứng chỉ PDF có mã QR.
- **Database & Cache:**
  - SQL Server 2022 (`QuanLyHocTrucTuyen`): 17 bảng quan hệ chuẩn 3NF, Trigger kiểm toán & kiểm tra quyền, Stored Procedures, hỗ trợ soft-delete (`DaXoa`).
  - Redis 7: Hybrid Distributed Cache (Cache-Aside) và tự động xóa cache (Cache Invalidation) khi dữ liệu thay đổi.

---

## Hướng dẫn khởi chạy

### Cách 1: Docker Compose (Khuyên dùng)
```bash
# Khởi động toàn bộ services (SQL Server, db-init, Redis, 5 APIs)
docker-compose up -d --build

# Xem log của Gateway
docker-compose logs -f api-gateway
```
- **API Gateway Swagger:** `http://localhost:5200/swagger`
- **Giao diện Web:** Mở trực tiếp `BTL_QuanLyHocTrucTuyen/frontend/trang/dang-nhap.html` hoặc phục vụ qua Live Server / `http://localhost:5200/index.html`.

### Cách 2: Chạy cục bộ (.NET SDK & SQL Server)
1. **Khởi tạo CSDL:** Chạy lần lượt các script trong thư mục `DB/` bằng SSMS hoặc `sqlcmd`:
   - `01_Schema.sql`
   - `02_Triggers.sql`
   - `03_SeedMau.sql`
   - `04_Kiemtra.sql`
   - `05_StoredProcedures.sql`
2. **Biên dịch và chạy:**
   ```powershell
   dotnet build BTL_QuanLyHocTrucTuyen/BTL_QuanLyHocTrucTuyen.sln
   ```
   Chạy đồng thời 5 service:
   - `dotnet run --project BTL_QuanLyHocTrucTuyen/API_Login` (Port `5201`)
   - `dotnet run --project BTL_QuanLyHocTrucTuyen/API_Admin` (Port `5202`)
   - `dotnet run --project BTL_QuanLyHocTrucTuyen/API_GiangVien` (Port `5203`)
   - `dotnet run --project BTL_QuanLyHocTrucTuyen/API_SinhVien` (Port `5204`)
   - `dotnet run --project BTL_QuanLyHocTrucTuyen/API_GateWay` (Port `5200`)

---

## Tài khoản mẫu & Quy tắc mật khẩu
- **Admin:** `admin` / `ad@123`
- **Giảng viên:** `giangvien01` / `gv01@123` (`giangvien02` / `gv02@123`, `giangvien03` / `gv03@123`)
- **Học viên:** `hocvien001` / `hv001@123` (`hocvien002` / `hv002@123` … `hocvien005` / `hv005@123`)
- **Ràng buộc:** Không để trống, không bắt đầu bằng số hoặc ký tự đặc biệt; mật khẩu phải có cả chữ, số và ký tự đặc biệt.
- **Đăng ký tài khoản mới:**
  - Chọn vai trò **Học viên**: Tài khoản được kích hoạt ngay với quyền Học viên.
  - Chọn vai trò **Giảng viên**: Tài khoản tạm thời mang quyền Học viên cho đến khi Admin bấm **Xác minh GV** tại trang Quản lý tài khoản.
- **Gợi ý đăng nhập:** Ô tên đăng nhập lưu lịch sử trong `localStorage` kèm nút `×` để xóa từng dòng gợi ý; không tự điền mật khẩu.

---

## Kiểm thử tự động
```powershell
dotnet test BTL_QuanLyHocTrucTuyen/Tests/BTL_QuanLyHocTrucTuyen.Tests.csproj
```

---

## Tài liệu liên quan
- **Postman Collection:** `postman/CT_LMS.postman_collection.json`
- **Postman Environment:** `postman/CT_LMS.postman_environment.json`