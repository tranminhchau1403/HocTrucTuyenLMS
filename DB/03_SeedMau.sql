USE QuanLyHocTrucTuyen;
GO

SET QUOTED_IDENTIFIER ON;
GO

-- =====================================================================
-- DỮ LIỆU MẪU CHUẨN CT LMS (8 khóa học thực tế, 100% có Video & Ngân hàng câu hỏi riêng)
-- Mật khẩu mẫu (BCrypt cost 11): admin=ad@123 | giangvien01..03=gv01@123..gv03@123 | hocvien001..005=hv001@123..hv005@123
-- =====================================================================

-- 1. NGƯỜI DÙNG (1 Admin | 3 Giảng viên | 5 Học viên)
INSERT INTO NguoiDung (TenDangNhap, MatKhau, HoTen, Email, SoDienThoai, QuyenHan, TrangThai)
VALUES
('admin',       '$2a$11$oCinn1h55y7Jz1kvE9KPvu3JP1VJEmrvQxHVOzMQvQIV3IxbYaL.O', N'Nguyễn Văn An',  'admin@ctlms.edu.vn', '0901000001', N'Admin',      1),
('giangvien01', '$2a$11$Je1aHtSkXlwDawlRB1oCTeJoRrvBeMeFO/8YB5wJZ4eTVwF03CkD6', N'Trần Văn Bình',  'gv01@ctlms.edu.vn',  '0901000002', N'Giảng viên', 1),
('giangvien02', '$2a$11$vQqa9bQcakNKw5hCIzR4dOTuvY.uZcLBSGgzOfjHnYbdyxwuMg4VO', N'Lê Thị Hoa',     'gv02@ctlms.edu.vn',  '0901000003', N'Giảng viên', 1),
('giangvien03', '$2a$11$sm0/ycXfPmdeBBaAS9YGueufECdUJdvc.rBSpVvcejZowiyhecmOC', N'Vũ Đức Thắng',   'gv03@ctlms.edu.vn',  '0901000004', N'Giảng viên', 1),
('hocvien001',  '$2a$11$PrWHl4rk.0t8sB6RqOPzW.2Dw/zxzfeIHOt3/jS5vppt8un5b.4ai', N'Nguyễn Văn Nam', 'nam@ctlms.edu.vn',   '0901000005', N'Học viên',   1),
('hocvien002',  '$2a$11$RrJ8UfzGZrj/Qk9HSK1l8.KKjKlzufSlnnjbgjCiF564VWzmaYKRO', N'Trần Thị Lan',   'lan@ctlms.edu.vn',   '0901000006', N'Học viên',   1),
('hocvien003',  '$2a$11$idnAw/RtOxorpz2i2ndsXOQKbOSnIWLcJVtJFhy1PHmEXqZntIgcu', N'Phạm Văn Minh',  'minh@ctlms.edu.vn',  '0901000007', N'Học viên',   1),
('hocvien004',  '$2a$11$VP1v6ExvazQ2YAkQJkURQu15vqilTdnmrJrtDEmdjcJ8Z4Be2.s9u', N'Hoàng Thị Mai',  'mai@ctlms.edu.vn',   '0901000008', N'Học viên',   1),
('hocvien005',  '$2a$11$WV.3a.l1JyfFknwCr5X0tuIXZsaNotXoHNsvaOFdIiCPtrc19zyMq', N'Đỗ Văn Hùng',    'hung@ctlms.edu.vn',  '0901000009', N'Học viên',   1);

-- 2. SINH VIÊN
INSERT INTO SinhVien (MaNguoiDung, NgaySinh, Lop, NganhHoc, DiaChi)
VALUES
(5, '2004-05-10', N'CNTT01', N'Công nghệ thông tin', N'Hà Nội'),
(6, '2003-08-15', N'CNTT02', N'Công nghệ thông tin', N'Hưng Yên'),
(7, '2005-02-20', N'KT01',   N'Kinh tế',             N'Hải Phòng'),
(8, '2004-11-25', N'KT02',   N'Quản trị kinh doanh', N'Hà Nam'),
(9, '2002-09-12', N'NN01',   N'Ngôn ngữ Anh',        N'Bắc Ninh');

-- 3. GIẢNG VIÊN
INSERT INTO GiangVien (MaNguoiDung, TrinhDo, ChuyenMon, Khoa)
VALUES
(2, N'Thạc sĩ', N'Lập trình .NET & Web API',     N'Công nghệ thông tin'),
(3, N'Tiến sĩ', N'Kinh tế học & Tài chính',      N'Kinh tế'),
(4, N'Thạc sĩ', N'Tiếng Anh CNTT & Kỹ năng mềm', N'Ngoại ngữ');

-- 4. DANH MỤC (5 danh mục)
INSERT INTO DanhMuc (TenDanhMuc, MoTa)
VALUES
(N'Lập trình & Phần mềm', N'Các khóa học lập trình C#, ASP.NET Core và kiến trúc hướng dịch vụ'),
(N'Cơ sở dữ liệu',        N'Thiết kế CSDL quan hệ, T-SQL, Stored Procedures và tối ưu hiệu năng'),
(N'Kinh tế - Tài chính',  N'Nguyên lý kinh tế vi mô và phân tích tài chính doanh nghiệp'),
(N'Ngoại ngữ chuyên ngành', N'Tiếng Anh giao tiếp công sở và đọc hiểu tài liệu CNTT'),
(N'Kỹ năng mềm',          N'Kỹ năng thuyết trình, đàm phán và làm việc nhóm hiệu quả');

-- 5. KHÓA HỌC (8 khóa học thực tế, đã duyệt, yêu cầu học tuần tự)
INSERT INTO KhoaHoc (MaDanhMuc, MaGiangVien, TenKhoaHoc, MoTa, Gia, TrangThai, TrangThaiDuyet, YeuCauHoanThanhBaiGiang)
VALUES
(1, 1, N'Lập trình C# & OOP',                   N'Khóa học nhập môn lập trình C# từ cơ bản đến hướng đối tượng chuyên sâu.',             500000, 1, N'Đã duyệt', 1),
(1, 1, N'ASP.NET Core Web API & Microservices', N'Xây dựng RESTful API chuẩn SOA, Ocelot Gateway, JWT và Dapper trên .NET 8.',            800000, 1, N'Đã duyệt', 1),
(2, 1, N'SQL Server & Tối ưu truy vấn T-SQL',   N'Làm chủ SELECT, JOIN, GROUP BY, Index, Stored Procedure và Transaction.',               600000, 1, N'Đã duyệt', 1),
(2, 1, N'Thiết kế CSDL Quan hệ & Chuẩn hóa',    N'Phân tích ERD, chuẩn hóa 1NF/2NF/3NF và đảm bảo toàn vẹn khóa ngoại.',                450000, 1, N'Đã duyệt', 1),
(3, 2, N'Kinh tế vi mô ứng dụng',               N'Quy luật cung cầu, độ co giãn và cấu trúc thị trường trong thực tiễn.',                 400000, 1, N'Đã duyệt', 1),
(3, 2, N'Phân tích Tài chính doanh nghiệp',     N'Đọc hiểu bảng cân đối kế toán, báo cáo kết quả kinh doanh và dòng tiền.',               650000, 1, N'Đã duyệt', 1),
(4, 3, N'Tiếng Anh giao tiếp công sở & CNTT',   N'Từ vựng, mẫu câu email, họp standup và giao tiếp chuyên nghiệp trong môi trường IT.',  450000, 1, N'Đã duyệt', 1),
(5, 3, N'Kỹ năng thuyết trình & Đàm phán',      N'Cấu trúc bài thuyết trình thuyết phục, ngôn ngữ cơ thể và kỹ thuật đàm phán Win-Win.',  0,      1, N'Đã duyệt', 1);

-- 6. BÀI GIẢNG VIDEO (24 bài giảng, thời lượng 1–3 phút/bài để dễ kiểm thử phát/tạm dừng thực tế)
INSERT INTO BaiGiang (MaKhoaHoc, SoThuTu, TieuDe, LoaiBaiGiang, ThoiLuong, URL, BaiGiangTienQuyetId, TrangThai)
VALUES
-- KH 1: C# & OOP
(1, 1, N'Bài 1: Giới thiệu C# và .NET SDK',           N'Video', 1, 'https://cdn.ctlms.test/kh1/bai1.mp4', NULL, 1),
(1, 2, N'Bài 2: Kiểu dữ liệu, biến và toán tử',       N'Video', 2, 'https://cdn.ctlms.test/kh1/bai2.mp4', 1,    1),
(1, 3, N'Bài 3: 4 tính chất OOP trong C#',            N'Video', 2, 'https://cdn.ctlms.test/kh1/bai3.mp4', 2,    1),
-- KH 2: ASP.NET Core Web API
(2, 1, N'Bài 1: Tổng quan RESTful API và SOA',        N'Video', 1, 'https://cdn.ctlms.test/kh2/bai1.mp4', NULL, 1),
(2, 2, N'Bài 2: Routing, Middleware và DI',           N'Video', 2, 'https://cdn.ctlms.test/kh2/bai2.mp4', 4,    1),
(2, 3, N'Bài 3: Ocelot API Gateway và JWT',           N'Video', 2, 'https://cdn.ctlms.test/kh2/bai3.mp4', 5,    1),
-- KH 3: SQL Server
(3, 1, N'Bài 1: Tổng quan SQL Server và T-SQL',       N'Video', 1, 'https://cdn.ctlms.test/kh3/bai1.mp4', NULL, 1),
(3, 2, N'Bài 2: JOIN, GROUP BY và HAVING',            N'Video', 2, 'https://cdn.ctlms.test/kh3/bai2.mp4', 7,    1),
(3, 3, N'Bài 3: Index và Stored Procedure',           N'Video', 2, 'https://cdn.ctlms.test/kh3/bai3.mp4', 8,    1),
-- KH 4: Thiết kế CSDL
(4, 1, N'Bài 1: Mô hình thực thể liên kết (ERD)',     N'Video', 1, 'https://cdn.ctlms.test/kh4/bai1.mp4', NULL, 1),
(4, 2, N'Bài 2: Chuẩn hóa dữ liệu 1NF, 2NF, 3NF',     N'Video', 2, 'https://cdn.ctlms.test/kh4/bai2.mp4', 10,   1),
(4, 3, N'Bài 3: Khóa chính, khóa ngoại và ràng buộc', N'Video', 2, 'https://cdn.ctlms.test/kh4/bai3.mp4', 11,   1),
-- KH 5: Kinh tế vi mô
(5, 1, N'Bài 1: Quy luật cung và cầu',                N'Video', 1, 'https://cdn.ctlms.test/kh5/bai1.mp4', NULL, 1),
(5, 2, N'Bài 2: Độ co giãn của cầu theo giá',         N'Video', 2, 'https://cdn.ctlms.test/kh5/bai2.mp4', 13,   1),
(5, 3, N'Bài 3: Chi phí biên và tối đa lợi nhuận',    N'Video', 2, 'https://cdn.ctlms.test/kh5/bai3.mp4', 14,   1),
-- KH 6: Tài chính doanh nghiệp
(6, 1, N'Bài 1: Bảng cân đối kế toán',                N'Video', 1, 'https://cdn.ctlms.test/kh6/bai1.mp4', NULL, 1),
(6, 2, N'Bài 2: Báo cáo kết quả kinh doanh',          N'Video', 2, 'https://cdn.ctlms.test/kh6/bai2.mp4', 16,   1),
(6, 3, N'Bài 3: Phân tích chỉ số thanh khoản & ROE',  N'Video', 2, 'https://cdn.ctlms.test/kh6/bai3.mp4', 17,   1),
-- KH 7: Tiếng Anh CNTT
(7, 1, N'Bài 1: Giới thiệu bản thân & Daily Standup', N'Video', 1, 'https://cdn.ctlms.test/kh7/bai1.mp4', NULL, 1),
(7, 2, N'Bài 2: Viết email kỹ thuật chuyên nghiệp',   N'Video', 2, 'https://cdn.ctlms.test/kh7/bai2.mp4', 19,   1),
(7, 3, N'Bài 3: Thuật ngữ Agile và báo cáo tiến độ',  N'Video', 2, 'https://cdn.ctlms.test/kh7/bai3.mp4', 20,   1),
-- KH 8: Kỹ năng thuyết trình
(8, 1, N'Bài 1: Cấu trúc mở bài - thân - kết ấn tượng', N'Video', 1, 'https://cdn.ctlms.test/kh8/bai1.mp4', NULL, 1),
(8, 2, N'Bài 2: Thiết kế slide trực quan, súc tích',    N'Video', 2, 'https://cdn.ctlms.test/kh8/bai2.mp4', 22,   1),
(8, 3, N'Bài 3: Kỹ thuật đàm phán Win-Win',             N'Video', 2, 'https://cdn.ctlms.test/kh8/bai3.mp4', 23,   1);

-- 7. BÀI KIỂM TRA CUỐI KHÓA (1 bài/khóa cho cả 8 khóa, yêu cầu 100% tiến độ bài học)
INSERT INTO BaiKiemTra (MaKhoaHoc, TieuDe, ThoiGianLamBai, DiemToiDa, SoLanLamToiDa, TronCauHoi, GioiHanChuyenTab, YeuCauTienDoToiThieu, TrangThai)
VALUES
(1, N'Kiểm tra cuối khóa: Lập trình C# & OOP',                   15, 10, 5, 1, 3, 100, 1),
(2, N'Kiểm tra cuối khóa: ASP.NET Core Web API & Microservices', 15, 10, 5, 1, 3, 100, 1),
(3, N'Kiểm tra cuối khóa: SQL Server & Tối ưu truy vấn T-SQL',   15, 10, 5, 1, 3, 100, 1),
(4, N'Kiểm tra cuối khóa: Thiết kế CSDL Quan hệ & Chuẩn hóa',    15, 10, 5, 1, 3, 100, 1),
(5, N'Kiểm tra cuối khóa: Kinh tế vi mô ứng dụng',               15, 10, 5, 1, 3, 100, 1),
(6, N'Kiểm tra cuối khóa: Phân tích Tài chính doanh nghiệp',     15, 10, 5, 1, 3, 100, 1),
(7, N'Kiểm tra cuối khóa: Tiếng Anh giao tiếp công sở & CNTT',   15, 10, 5, 1, 3, 100, 1),
(8, N'Kiểm tra cuối khóa: Kỹ năng thuyết trình & Đàm phán',      15, 10, 5, 1, 3, 100, 1);

-- 8. NGÂN HÀNG CÂU HỎI ĐÚNG CHUYÊN MÔN (5 câu/môn = 40 câu, mỗi câu 4 lựa chọn = 160 lựa chọn)
INSERT INTO CauHoi (MaBaiKiemTra, NoiDung, Diem, GiaiThich, SoThuTu) VALUES
-- Môn 1: C# & OOP (MaCauHoi 1..5)
(1, N'Trong C#, từ khóa nào dùng để kế thừa một lớp từ lớp cha?', 2, N'Dấu hai chấm (:) thể hiện quan hệ kế thừa.', 1),
(1, N'Kiểu dữ liệu nào sau đây trong C# là kiểu giá trị (Value Type)?', 2, N'int, struct, enum là Value Type.', 2),
(1, N'Từ khóa nào bắt buộc lớp con phải ghi đè (override) phương thức trừu tượng?', 2, N'abstract bắt buộc lớp con override.', 3),
(1, N'Khối nào luôn được thực thi trong cấu trúc try-catch-finally?', 2, N'finally luôn chạy dù có ngoại lệ hay không.', 4),
(1, N'Interface trong C# được khai báo bằng từ khóa nào?', 2, N'Từ khóa interface dùng để định nghĩa giao diện.', 5),
-- Môn 2: ASP.NET Core Web API (MaCauHoi 6..10)
(2, N'HTTP status code nào biểu thị tài nguyên mới đã được tạo thành công?', 2, N'201 Created.', 1),
(2, N'Trong kiến trúc Microservices, Ocelot API Gateway đóng vai trò gì?', 2, N'Cổng vào duy nhất định tuyến request tới các service.', 2),
(2, N'Header HTTP chuẩn nào dùng để gửi JWT Bearer Token?', 2, N'Authorization: Bearer <token>.', 3),
(2, N'Vòng đời DI nào tạo một instance mới cho mỗi HTTP request?', 2, N'AddScoped tạo một instance cho mỗi request.', 4),
(2, N'Attribute nào dùng để giới hạn quyền truy cập theo vai trò?', 2, N'[Authorize(Roles = ...)].', 5),
-- Môn 3: SQL Server & T-SQL (MaCauHoi 11..15)
(3, N'Từ khóa nào trong SQL dùng để loại bỏ các dòng trùng lặp?', 2, N'DISTINCT loại bỏ kết quả trùng lặp.', 1),
(3, N'Mệnh đề nào dùng để lọc kết quả sau khi GROUP BY?', 2, N'HAVING lọc trên các nhóm tổng hợp.', 2),
(3, N'Loại JOIN nào trả về tất cả bản ghi bảng trái kể cả không khớp bảng phải?', 2, N'LEFT JOIN.', 3),
(3, N'Cấu trúc nào giúp đảm bảo các thao tác ghi dữ liệu tuân thủ tính nguyên tử (ACID)?', 2, N'TRANSACTION.', 4),
(3, N'Lệnh nào trong T-SQL dùng để tạo chỉ mục tăng tốc truy vấn?', 2, N'CREATE INDEX.', 5),
-- Môn 4: Thiết kế CSDL Quan hệ (MaCauHoi 16..20)
(4, N'Dạng chuẩn 1NF yêu cầu điều gì đối với mỗi thuộc tính?', 2, N'Mỗi ô chỉ chứa một giá trị nguyên tử (atomic).', 1),
(4, N'Dạng chuẩn 2NF loại bỏ loại phụ thuộc hàm nào?', 2, N'Phụ thuộc bộ phận vào một phần khóa chính.', 2),
(4, N'Dạng chuẩn 3NF loại bỏ loại phụ thuộc hàm nào?', 2, N'Phụ thuộc bắc cầu giữa các thuộc tính không khóa.', 3),
(4, N'Khóa nào đảm bảo tính duy nhất và không nhận giá trị NULL trong bảng?', 2, N'PRIMARY KEY.', 4),
(4, N'Mối quan hệ Nhiều - Nhiều (N-N) được hiện thực hóa như thế nào?', 2, N'Tạo một bảng trung gian chứa 2 khóa ngoại.', 5),
-- Môn 5: Kinh tế vi mô (MaCauHoi 21..25)
(5, N'Theo quy luật cầu, khi giá hàng hóa tăng (các yếu tố khác không đổi) thì lượng cầu sẽ?', 2, N'Giá và lượng cầu tỷ lệ nghịch.', 1),
(5, N'Điểm cân bằng thị trường xảy ra khi nào?', 2, N'Khi lượng cung bằng lượng cầu (Qs = Qd).', 2),
(5, N'Doanh nghiệp tối đa hóa lợi nhuận khi sản xuất ở mức sản lượng nào?', 2, N'Khi doanh thu biên bằng chi phí biên (MR = MC).', 3),
(5, N'Hàng hóa có độ co giãn của cầu theo giá |Ed| > 1 được gọi là?', 2, N'Cầu co giãn nhiều.', 4),
(5, N'Trong thị trường cạnh tranh hoàn hảo, doanh nghiệp là người?', 2, N'Chấp nhận giá (Price Taker).', 5),
-- Môn 6: Phân tích Tài chính doanh nghiệp (MaCauHoi 26..30)
(6, N'Phương trình kế toán cơ bản trên Bảng cân đối kế toán là gì?', 2, N'Tài sản = Nợ phải trả + Vốn chủ sở hữu.', 1),
(6, N'Chỉ số ROE đo lường điều gì?', 2, N'Tỷ suất sinh lời trên vốn chủ sở hữu.', 2),
(6, N'Hệ số thanh toán hiện hành (Current Ratio) được tính bằng?', 2, N'Tài sản ngắn hạn / Nợ ngắn hạn.', 3),
(6, N'Báo cáo nào phản ánh doanh thu và chi phí trong một kỳ kế toán?', 2, N'Báo cáo kết quả hoạt động kinh doanh.', 4),
(6, N'Chỉ số NPV > 0 khi thẩm định dự án đầu tư cho thấy điều gì?', 2, N'Dự án tạo ra giá trị gia tăng và nên chấp nhận.', 5),
-- Môn 7: Tiếng Anh CNTT (MaCauHoi 31..35)
(7, N'Trong Agile/Scrum, câu hỏi nào KHÔNG thuộc cuộc họp Daily Standup?', 2, N'Daily Standup không đánh giá KPI cá nhân.', 1),
(7, N'Cụm từ "on schedule" trong báo cáo dự án có nghĩa là gì?', 2, N'Đúng tiến độ.', 2),
(7, N'Trong email công việc, cách kết thúc nào trang trọng nhất?', 2, N'Best regards, / Sincerely,.', 3),
(7, N'Từ "deadline" mang nghĩa gì trong quản lý dự án phần mềm?', 2, N'Hạn chót hoàn thành công việc.', 4),
(7, N'Thuật ngữ "bug" trong phát triển phần mềm dùng để chỉ điều gì?', 2, N'Lỗi hoặc khiếm khuyết trong chương trình.', 5),
-- Môn 8: Kỹ năng thuyết trình & Đàm phán (MaCauHoi 36..40)
(8, N'Nguyên tắc 10-20-30 trong thuyết trình của Guy Kawasaki khuyên tối đa bao nhiêu slide?', 2, N'Tối đa 10 slide trong 20 phút, cỡ chữ 30pt.', 1),
(8, N'Bước đầu tiên giúp gây ấn tượng khi mở đầu bài thuyết trình là gì?', 2, N'Nêu câu hỏi gợi mở, số liệu hoặc câu chuyện ngắn.', 2),
(8, N'Trong đàm phán, thuật ngữ "Win-Win" có nghĩa là gì?', 2, N'Cả hai bên cùng đạt được lợi ích thỏa đáng.', 3),
(8, N'Kỹ năng lắng nghe chủ động (Active Listening) bao gồm hành động nào?', 2, N'Tập trung, ghi nhận và phản hồi xác nhận ý kiến.', 4),
(8, N'Để slide dễ đọc, nên ưu tiên trình bày nội dung theo cách nào?', 2, N'Từ khóa ngắn gọn, hình ảnh minh họa rõ ràng.', 5);

INSERT INTO LuaChon (MaCauHoi, NoiDung, LaDapAnDung, SoThuTu) VALUES
-- Môn 1
(1, N'extends', 0, 1), (1, N': (dấu hai chấm)', 1, 2), (1, N'implements', 0, 3), (1, N'inherits', 0, 4),
(2, N'string', 0, 1), (2, N'int', 1, 2), (2, N'class', 0, 3), (2, N'object', 0, 4),
(3, N'virtual', 0, 1), (3, N'static', 0, 2), (3, N'abstract', 1, 3), (3, N'sealed', 0, 4),
(4, N'try', 0, 1), (4, N'catch', 0, 2), (4, N'finally', 1, 3), (4, N'throw', 0, 4),
(5, N'interface', 1, 1), (5, N'struct', 0, 2), (5, N'delegate', 0, 3), (5, N'namespace', 0, 4),
-- Môn 2
(6, N'200 OK', 0, 1), (6, N'201 Created', 1, 2), (6, N'204 No Content', 0, 3), (6, N'400 Bad Request', 0, 4),
(7, N'Lưu trữ dữ liệu lâu dài', 0, 1), (7, N'Cổng định tuyến tập trung (Single Entry Point)', 1, 2), (7, N'Biên dịch mã C#', 0, 3), (7, N'Thiết kế giao diện HTML', 0, 4),
(8, N'Authorization: Basic <token>', 0, 1), (8, N'Authorization: Bearer <token>', 1, 2), (8, N'Cookie: jwt=<token>', 0, 3), (8, N'X-Server: <token>', 0, 4),
(9, N'AddSingleton', 0, 1), (9, N'AddScoped', 1, 2), (9, N'AddTransient', 0, 3), (9, N'AddStatic', 0, 4),
(10, N'[AllowAnonymous]', 0, 1), (10, N'[Authorize(Roles = "Admin")]', 1, 2), (10, N'[Route("api/admin")]', 0, 3), (10, N'[HttpGet]', 0, 4),
-- Môn 3
(11, N'UNIQUE', 0, 1), (11, N'DISTINCT', 1, 2), (11, N'FILTER', 0, 3), (11, N'DIFFERENT', 0, 4),
(12, N'WHERE', 0, 1), (12, N'HAVING', 1, 2), (12, N'ORDER BY', 0, 3), (12, N'TOP', 0, 4),
(13, N'INNER JOIN', 0, 1), (13, N'LEFT JOIN', 1, 2), (13, N'CROSS JOIN', 0, 3), (13, N'RIGHT JOIN', 0, 4),
(14, N'VIEW', 0, 1), (14, N'TRANSACTION', 1, 2), (14, N'CURSOR', 0, 3), (14, N'ALIAS', 0, 4),
(15, N'CREATE INDEX', 1, 1), (15, N'DROP TABLE', 0, 2), (15, N'ALTER USER', 0, 3), (15, N'GRANT SELECT', 0, 4),
-- Môn 4
(16, N'Giá trị nguyên tử (không lặp/mảng trong 1 ô)', 1, 1), (16, N'Phải có ít nhất 2 khóa ngoại', 0, 2), (16, N'Không được dùng kiểu VARCHAR', 0, 3), (16, N'Bắt buộc mã hóa MD5', 0, 4),
(17, N'Phụ thuộc bộ phận vào một phần khóa chính', 1, 1), (17, N'Quan hệ 1-1', 0, 2), (17, N'Khóa ngoại NULL', 0, 3), (17, N'Chỉ mục Clustered', 0, 4),
(18, N'Phụ thuộc bắc cầu giữa các thuộc tính không khóa', 1, 1), (18, N'Khóa chính tự tăng', 0, 2), (18, N'Ràng buộc CHECK', 0, 3), (18, N'Định dạng ngày tháng', 0, 4),
(19, N'FOREIGN KEY', 0, 1), (19, N'PRIMARY KEY', 1, 2), (19, N'DEFAULT', 0, 3), (19, N'INDEX', 0, 4),
(20, N'Tạo bảng trung gian chứa hai khóa ngoại', 1, 1), (20, N'Gộp chung thành 1 bảng', 0, 2), (20, N'Xóa một trong hai bảng', 0, 3), (20, N'Lưu chuỗi cách nhau dấu phẩy', 0, 4),
-- Môn 5
(21, N'Giảm xuống', 1, 1), (21, N'Tăng lên', 0, 2), (21, N'Không thay đổi', 0, 3), (21, N'Tăng gấp đôi', 0, 4),
(22, N'Lượng cung bằng lượng cầu (Qs = Qd)', 1, 1), (22, N'Giá bằng 0', 0, 2), (22, N'Lượng cung lớn hơn lượng cầu', 0, 3), (22, N'Chi phí cố định bằng 0', 0, 4),
(23, N'MR = MC', 1, 1), (23, N'TR = 0', 0, 2), (23, N'P = 0', 0, 3), (23, N'TC = AC', 0, 4),
(24, N'Cầu co giãn nhiều', 1, 1), (24, N'Cầu ít co giãn', 0, 2), (24, N'Cầu hoàn toàn không co giãn', 0, 3), (24, N'Cầu co giãn đơn vị', 0, 4),
(25, N'Chấp nhận giá (Price Taker)', 1, 1), (25, N'Quyết định giá độc quyền', 0, 2), (25, N'Kiểm soát toàn bộ nguồn cung', 0, 3), (25, N'Đặt giá tùy ý', 0, 4),
-- Môn 6
(26, N'Tài sản = Nợ phải trả + Vốn chủ sở hữu', 1, 1), (26, N'Doanh thu = Chi phí + Thuế', 0, 2), (26, N'Lợi nhuận = Tiền mặt - Vay', 0, 3), (26, N'Vốn = Tài sản + Nợ', 0, 4),
(27, N'Tỷ suất sinh lời trên vốn chủ sở hữu', 1, 1), (27, N'Tốc độ quay vòng hàng tồn kho', 0, 2), (27, N'Tỷ lệ nợ trên tài sản', 0, 3), (27, N'Thuế suất doanh nghiệp', 0, 4),
(28, N'Tài sản ngắn hạn / Nợ ngắn hạn', 1, 1), (28, N'Lợi nhuận ròng / Doanh thu', 0, 2), (28, N'Nợ dài hạn / Vốn chủ sở hữu', 0, 3), (28, N'Tiền mặt / Tổng tài sản', 0, 4),
(29, N'Báo cáo kết quả hoạt động kinh doanh', 1, 1), (29, N'Bảng cân đối kế toán', 0, 2), (29, N'Thuyết minh tài sản cố định', 0, 3), (29, N'Sổ nhật ký kho', 0, 4),
(30, N'Dự án có hiệu quả tài chính và nên cân nhắc đầu tư', 1, 1), (30, N'Dự án chắc chắn lỗ', 0, 2), (30, N'Doanh nghiệp mất thanh khoản', 0, 3), (30, N'Không tính được chi phí vốn', 0, 4),
-- Môn 7
(31, N'Hôm qua bạn đã làm gì?', 0, 1), (31, N'Hôm nay bạn sẽ làm gì?', 0, 2), (31, N'Có gặp trở ngại nào không?', 0, 3), (31, N'Mức lương thưởng tháng này bao nhiêu?', 1, 4),
(32, N'Đúng tiến độ', 1, 1), (32, N'Bị trễ hạn nghiêm trọng', 0, 2), (32, N'Đã hủy dự án', 0, 3), (32, N'Chưa có kế hoạch', 0, 4),
(33, N'Best regards,', 1, 1), (33, N'Hey bro,', 0, 2), (33, N'Later,', 0, 3), (33, N'Bye bye,', 0, 4),
(34, N'Hạn chót hoàn thành công việc', 1, 1), (34, N'Ngày khai trương công ty', 0, 2), (34, N'Tên miền website', 0, 3), (34, N'Phiên bản phần mềm', 0, 4),
(35, N'Lỗi trong chương trình', 1, 1), (35, N'Tài liệu hướng dẫn', 0, 2), (35, N'Tính năng mới', 0, 3), (35, N'Bản sao lưu dữ liệu', 0, 4),
-- Môn 8
(36, N'10 slide', 1, 1), (36, N'20 slide', 0, 2), (36, N'30 slide', 0, 3), (36, N'50 slide', 0, 4),
(37, N'Mở đầu bằng câu hỏi, số liệu hoặc câu chuyện thu hút', 1, 1), (37, N'Đọc nguyên văn mục lục 5 phút', 0, 2), (37, N'Xin lỗi vì chưa chuẩn bị kỹ', 0, 3), (37, N'Đứng yên quay lưng lại khán giả', 0, 4),
(38, N'Hai bên cùng có lợi và hài lòng', 1, 1), (38, N'Một bên thắng tuyệt đối', 0, 2), (38, N'Cả hai bên đều rút lui', 0, 3), (38, N'Không thương lượng gì cả', 0, 4),
(39, N'Tập trung, ghi nhận và phản hồi xác nhận', 1, 1), (39, N'Ngắt lời liên tục', 0, 2), (39, N'Xem điện thoại khi đối tác nói', 0, 3), (39, N'Phủ nhận mọi quan điểm khác', 0, 4),
(40, N'Từ khóa ngắn gọn, hình ảnh minh họa rõ ràng', 1, 1), (40, N'Chép nguyên đoạn văn dài lên slide', 0, 2), (40, N'Dùng cỡ chữ siêu nhỏ 8pt', 0, 3), (40, N'Trộn lẫn 10 màu nền chói mắt', 0, 4);

-- 9. ĐĂNG KÝ KHÓA HỌC MẪU
-- hocvien01 (MaSinhVien = 1): ĐK 1 (KH 1 C#: ĐÃ HOÀN THÀNH), ĐK 2 (KH 3 SQL: ĐANG HỌC)
INSERT INTO DangKyKhoaHoc (MaSinhVien, MaKhoaHoc, NgayDangKy, TienDoPhanTram, TrangThai)
VALUES
(1, 1, '2026-09-01', 100,   N'Hoàn thành'),
(1, 3, '2026-09-05', 66.67, N'Đang học'),
(2, 1, '2026-09-05', 33.33, N'Đang học'),
(2, 2, '2026-09-10', 0,     N'Đang học'),
(3, 5, '2026-09-12', 100,   N'Hoàn thành'),
(4, 7, '2026-09-15', 66.67, N'Đang học');

-- 10. TIẾN ĐỘ BÀI GIẢNG (ThoiLuongDaXem đơn vị GIÂY)
-- ĐK 1 (KH 1, tổng 300s): xem 270s (90%) -> DiemVideo = 9.0, Thi = 10.0, TB = 9.5 -> ĐÃ HOÀN THÀNH
-- ĐK 2 (KH 3, tổng 300s): xem 150s (50%) -> CHƯA HOÀN THÀNH
-- ĐK 5 (KH 5, tổng 300s): xem 255s (85%) -> DiemVideo = 8.5, Thi = 8.0, TB = 8.25 -> ĐÃ HOÀN THÀNH
INSERT INTO TienDoBaiGiang (MaDangKy, MaBaiGiang, DaHoanThanh, ThoiLuongDaXem, NgayHoanThanh)
VALUES
(1, 1, 1, 60,  '2026-09-02'),
(1, 2, 1, 105, '2026-09-04'),
(1, 3, 1, 105, '2026-09-06'),
(2, 7, 1, 60,  '2026-09-07'),
(2, 8, 1, 90,  '2026-09-09'),
(3, 1, 1, 50,  '2026-09-08'),
(5, 13, 1, 60, '2026-09-14'),
(5, 14, 1, 105,'2026-09-15'),
(5, 15, 1, 90, '2026-09-16'),
(6, 19, 1, 60, '2026-09-17'),
(6, 20, 1, 80, '2026-09-18');

-- 11. KẾT QUẢ KIỂM TRA MẪU
INSERT INTO KetQuaKiemTra (MaDangKy, MaBaiKiemTra, LanThu, NgayNop, DiemSo, SoCauDung, TongSoCau, SoLanChuyenTab, TrangThai)
VALUES
(1, 1, 1, '2026-09-10 09:00:00', 10.0, 5, 5, 0, N'Đã chấm'),
(5, 5, 1, '2026-09-20 10:00:00', 8.0,  4, 5, 0, N'Đã chấm');

-- 12. THÔNG BÁO MẪU
INSERT INTO ThongBao (MaNguoiDung, TieuDe, NoiDung, LoaiThongBao, NgayGui, TrangThai, DaGuiEmail)
VALUES
(5, N'Chào mừng đến với CT LMS', N'Chúc bạn học tập hiệu quả trên hệ thống CT LMS.', N'Hệ thống', '2026-09-01 08:00:00', 1, 1),
(5, N'Hoàn thành khóa Lập trình C# & OOP', N'Bạn đã đạt điểm trung bình 9.5/10 và hoàn thành khóa học.', N'Kết quả học tập', '2026-09-10 09:30:00', 0, 1),
(2, N'Khóa học đã được phê duyệt', N'Các khóa học của bạn đã sẵn sàng trên thư viện khóa học.', N'Kiểm duyệt', '2026-08-30 14:00:00', 1, 1),
(1, N'Báo cáo hệ thống', N'Hệ thống CT LMS đang hoạt động ổn định.', N'Hệ thống', '2026-10-01 07:00:00', 1, 0);

-- 13. AUDIT LOGS MẪU
INSERT INTO AuditLogs (MaNguoiDung, TenDangNhap, HanhDong, TenBang, MaBanGhi, DuLieuCu, DuLieuMoi, DiaChiIp, CorrelationId)
VALUES
(1, 'admin', 'SYSTEM_INIT', 'HeThong', '1', NULL, N'Khởi tạo dữ liệu mẫu chuẩn CT LMS', '127.0.0.1', 'init-seed-001');
GO
