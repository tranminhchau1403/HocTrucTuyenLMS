-- Chạy bằng SSMS hoặc: sqlcmd -I -f 65001 -i 01_Schema.sql  (-I bật QUOTED_IDENTIFIER cho filtered index)
IF DB_ID('QuanLyHocTrucTuyen') IS NULL
BEGIN
    CREATE DATABASE QuanLyHocTrucTuyen;
END
GO

USE QuanLyHocTrucTuyen;
GO

SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo.NguoiDung', 'U') IS NOT NULL
BEGIN
    PRINT N'Cơ sở dữ liệu QuanLyHocTrucTuyen đã được khởi tạo trước đó. Bỏ qua tạo bảng.';
    SET NOEXEC ON;
END
GO

-- =========================================
-- 1. BẢNG NGƯỜI DÙNG
-- =========================================
CREATE TABLE NguoiDung
(
    MaNguoiDung INT IDENTITY(1,1) PRIMARY KEY,
    TenDangNhap VARCHAR(50) NOT NULL,
    MatKhau VARCHAR(255) NOT NULL,          -- Lưu BCrypt Hash chuẩn bảo mật
    HoTen NVARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15) NULL,
    QuyenHan NVARCHAR(30) NOT NULL,
    TrangThai BIT NOT NULL DEFAULT 1,
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    DaXoa BIT NOT NULL DEFAULT 0,
    NguoiTao INT NULL,
    NgayCapNhat DATETIME NULL,
    NguoiCapNhat INT NULL,

    CONSTRAINT CK_NguoiDung_QuyenHan
        CHECK (QuyenHan IN (N'Admin', N'Giảng viên', N'Học viên'))
);
GO

CREATE UNIQUE INDEX UX_NguoiDung_TenDangNhap ON NguoiDung(TenDangNhap) WHERE DaXoa = 0;
CREATE UNIQUE INDEX UX_NguoiDung_Email ON NguoiDung(Email) WHERE DaXoa = 0;
CREATE INDEX IX_NguoiDung_QuyenHan_TrangThai ON NguoiDung(QuyenHan, TrangThai) INCLUDE (TenDangNhap, HoTen, Email) WHERE DaXoa = 0;
GO

-- =========================================
-- 2. BẢNG SINH VIÊN
-- =========================================
CREATE TABLE SinhVien
(
    MaSinhVien INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung INT NOT NULL UNIQUE,
    NgaySinh DATE NULL,
    Lop NVARCHAR(50) NULL,
    NganhHoc NVARCHAR(100) NULL,
    DiaChi NVARCHAR(255) NULL,
    TrangThai BIT NOT NULL DEFAULT 1,
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    DaXoa BIT NOT NULL DEFAULT 0,
    NguoiTao INT NULL,
    NgayCapNhat DATETIME NULL,
    NguoiCapNhat INT NULL,

    CONSTRAINT FK_SinhVien_NguoiDung FOREIGN KEY (MaNguoiDung)
        REFERENCES NguoiDung(MaNguoiDung)
);
GO

-- =========================================
-- 3. BẢNG GIẢNG VIÊN
-- =========================================
CREATE TABLE GiangVien
(
    MaGiangVien INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung INT NOT NULL UNIQUE,
    TrinhDo NVARCHAR(50) NULL,
    ChuyenMon NVARCHAR(100) NULL,
    Khoa NVARCHAR(100) NULL,
    TrangThai BIT NOT NULL DEFAULT 1,
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    DaXoa BIT NOT NULL DEFAULT 0,
    NguoiTao INT NULL,
    NgayCapNhat DATETIME NULL,
    NguoiCapNhat INT NULL,

    CONSTRAINT FK_GiangVien_NguoiDung FOREIGN KEY (MaNguoiDung)
        REFERENCES NguoiDung(MaNguoiDung)
);
GO

-- =========================================
-- 4. BẢNG DANH MỤC
-- =========================================
CREATE TABLE DanhMuc
(
    MaDanhMuc INT IDENTITY(1,1) PRIMARY KEY,
    TenDanhMuc NVARCHAR(100) NOT NULL,
    MoTa NVARCHAR(255) NULL,
    TrangThai BIT NOT NULL DEFAULT 1,
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    DaXoa BIT NOT NULL DEFAULT 0,
    NguoiTao INT NULL,
    NgayCapNhat DATETIME NULL,
    NguoiCapNhat INT NULL
);
GO

CREATE UNIQUE INDEX UX_DanhMuc_TenDanhMuc ON DanhMuc(TenDanhMuc) WHERE DaXoa = 0;
GO

-- =========================================
-- 5. BẢNG KHÓA HỌC (Hỗ trợ quy trình kiểm duyệt Draft -> Pending -> Approved/Rejected)
-- =========================================
CREATE TABLE KhoaHoc
(
    MaKhoaHoc INT IDENTITY(1,1) PRIMARY KEY,
    MaDanhMuc INT NOT NULL,
    MaGiangVien INT NOT NULL,
    TenKhoaHoc NVARCHAR(200) NOT NULL,
    MoTa NVARCHAR(1000) NULL,
    Gia DECIMAL(18,2) NOT NULL CHECK (Gia >= 0),
    TrangThai BIT NOT NULL DEFAULT 1,
    TrangThaiDuyet NVARCHAR(30) NOT NULL DEFAULT N'Đã duyệt',
    LyDoTuChoi NVARCHAR(500) NULL,
    YeuCauHoanThanhBaiGiang BIT NOT NULL DEFAULT 1,
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    DaXoa BIT NOT NULL DEFAULT 0,
    NguoiTao INT NULL,
    NgayCapNhat DATETIME NULL,
    NguoiCapNhat INT NULL,

    CONSTRAINT CK_KhoaHoc_TrangThaiDuyet
        CHECK (TrangThaiDuyet IN (N'Bản nháp', N'Chờ duyệt', N'Đã duyệt', N'Từ chối')),

    CONSTRAINT FK_KhoaHoc_DanhMuc FOREIGN KEY (MaDanhMuc)
        REFERENCES DanhMuc(MaDanhMuc),

    CONSTRAINT FK_KhoaHoc_GiangVien FOREIGN KEY (MaGiangVien)
        REFERENCES GiangVien(MaGiangVien)
);
GO

-- =========================================
-- 6. BẢNG BÀI GIẢNG (Hỗ trợ học tuần tự & điều kiện tiên quyết)
-- =========================================
CREATE TABLE BaiGiang
(
    MaBaiGiang INT IDENTITY(1,1) PRIMARY KEY,
    MaKhoaHoc INT NOT NULL,
    SoThuTu INT NOT NULL,
    TieuDe NVARCHAR(200) NOT NULL,
    LoaiBaiGiang NVARCHAR(20) NOT NULL DEFAULT N'Video' CHECK (LoaiBaiGiang = N'Video'),
    ThoiLuong INT NOT NULL DEFAULT 0 CHECK (ThoiLuong >= 0), -- phút
    URL VARCHAR(500) NOT NULL,
    BaiGiangTienQuyetId INT NULL,
    TrangThai BIT NOT NULL DEFAULT 1,
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    DaXoa BIT NOT NULL DEFAULT 0,
    NguoiTao INT NULL,
    NgayCapNhat DATETIME NULL,
    NguoiCapNhat INT NULL,

    CONSTRAINT FK_BaiGiang_KhoaHoc FOREIGN KEY (MaKhoaHoc)
        REFERENCES KhoaHoc(MaKhoaHoc),

    CONSTRAINT FK_BaiGiang_TienQuyet FOREIGN KEY (BaiGiangTienQuyetId)
        REFERENCES BaiGiang(MaBaiGiang)
);
GO

CREATE UNIQUE INDEX UX_BaiGiang_KhoaHoc_SoThuTu ON BaiGiang(MaKhoaHoc, SoThuTu) WHERE DaXoa = 0;
GO

-- =========================================
-- 7. BẢNG ĐĂNG KÝ KHÓA HỌC
-- =========================================
CREATE TABLE DangKyKhoaHoc
(
    MaDangKy INT IDENTITY(1,1) PRIMARY KEY,
    MaSinhVien INT NOT NULL,
    MaKhoaHoc INT NOT NULL,
    NgayDangKy DATETIME NOT NULL DEFAULT GETDATE(),
    TienDoPhanTram DECIMAL(5,2) NOT NULL DEFAULT 0 CHECK (TienDoPhanTram BETWEEN 0 AND 100),
    TrangThai NVARCHAR(50) NOT NULL DEFAULT N'Đang học',
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    DaXoa BIT NOT NULL DEFAULT 0,
    NguoiTao INT NULL,
    NgayCapNhat DATETIME NULL,
    NguoiCapNhat INT NULL,

    CONSTRAINT FK_DangKy_SinhVien FOREIGN KEY (MaSinhVien)
        REFERENCES SinhVien(MaSinhVien),

    CONSTRAINT FK_DangKy_KhoaHoc FOREIGN KEY (MaKhoaHoc)
        REFERENCES KhoaHoc(MaKhoaHoc)
);
GO

CREATE UNIQUE INDEX UX_DangKy_SinhVien_KhoaHoc ON DangKyKhoaHoc(MaSinhVien, MaKhoaHoc) WHERE DaXoa = 0;
GO

-- =========================================
-- 8. BẢNG BÀI KIỂM TRA (Hỗ trợ cấu hình chống gian lận & điều kiện dự thi)
-- =========================================
CREATE TABLE BaiKiemTra
(
    MaBaiKiemTra INT IDENTITY(1,1) PRIMARY KEY,
    MaKhoaHoc INT NOT NULL,
    TieuDe NVARCHAR(200) NOT NULL,
    ThoiGianLamBai INT NOT NULL CHECK (ThoiGianLamBai > 0),  -- phút
    DiemToiDa DECIMAL(5,2) NOT NULL CHECK (DiemToiDa > 0),
    DiemDat AS (CAST(DiemToiDa * 0.5 AS DECIMAL(5,2))) PERSISTED,  -- ngưỡng đạt 50%
    SoLanLamToiDa INT NOT NULL DEFAULT 3 CHECK (SoLanLamToiDa >= 1),
    TronCauHoi BIT NOT NULL DEFAULT 1,
    GioiHanChuyenTab INT NOT NULL DEFAULT 3 CHECK (GioiHanChuyenTab >= 1),
    YeuCauTienDoToiThieu DECIMAL(5,2) NOT NULL DEFAULT 0 CHECK (YeuCauTienDoToiThieu BETWEEN 0 AND 100),
    TrangThai BIT NOT NULL DEFAULT 1,
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    DaXoa BIT NOT NULL DEFAULT 0,
    NguoiTao INT NULL,
    NgayCapNhat DATETIME NULL,
    NguoiCapNhat INT NULL,

    CONSTRAINT FK_BaiKiemTra_KhoaHoc FOREIGN KEY (MaKhoaHoc)
        REFERENCES KhoaHoc(MaKhoaHoc)
);
GO

-- =========================================
-- 9. BẢNG KẾT QUẢ KIỂM TRA (BẢNG ĐIỂM)
-- =========================================
CREATE TABLE KetQuaKiemTra
(
    MaKetQua INT IDENTITY(1,1) PRIMARY KEY,
    MaDangKy INT NOT NULL,
    MaBaiKiemTra INT NOT NULL,
    LanThu INT NOT NULL DEFAULT 1 CHECK (LanThu >= 1),
    NgayNop DATETIME NOT NULL DEFAULT GETDATE(),
    DiemSo DECIMAL(5,2) NOT NULL CHECK (DiemSo >= 0),
    DiemDat DECIMAL(5,2) NULL,               -- trigger sao chép từ BaiKiemTra khi nộp bài
    DanhGia AS (CASE WHEN DiemSo >= DiemDat THEN N'Đạt' ELSE N'Không đạt' END),
    SoCauDung INT NULL,
    TongSoCau INT NULL,
    SoLanChuyenTab INT NOT NULL DEFAULT 0,
    TrangThai NVARCHAR(50) NOT NULL DEFAULT N'Đã chấm',
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    DaXoa BIT NOT NULL DEFAULT 0,
    NguoiTao INT NULL,
    NgayCapNhat DATETIME NULL,
    NguoiCapNhat INT NULL,

    CONSTRAINT FK_KetQua_DangKy FOREIGN KEY (MaDangKy)
        REFERENCES DangKyKhoaHoc(MaDangKy),

    CONSTRAINT FK_KetQua_BaiKiemTra FOREIGN KEY (MaBaiKiemTra)
        REFERENCES BaiKiemTra(MaBaiKiemTra)
);
GO

CREATE UNIQUE INDEX UX_KetQua_DangKy_BaiKT_LanThu
    ON KetQuaKiemTra(MaDangKy, MaBaiKiemTra, LanThu) WHERE DaXoa = 0;
GO

-- =========================================
-- 10. BẢNG THÔNG BÁO
-- =========================================
CREATE TABLE ThongBao
(
    MaThongBao INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung INT NOT NULL,
    TieuDe NVARCHAR(200) NOT NULL,
    NoiDung NVARCHAR(1000) NOT NULL,
    LoaiThongBao NVARCHAR(50) NOT NULL DEFAULT N'Hệ thống',
    NgayGui DATETIME NOT NULL DEFAULT GETDATE(),
    TrangThai BIT NOT NULL DEFAULT 0,        -- 0: chưa đọc, 1: đã đọc
    DaGuiEmail BIT NOT NULL DEFAULT 0,
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    DaXoa BIT NOT NULL DEFAULT 0,
    NguoiTao INT NULL,
    NgayCapNhat DATETIME NULL,
    NguoiCapNhat INT NULL,

    CONSTRAINT FK_ThongBao_NguoiDung FOREIGN KEY (MaNguoiDung)
        REFERENCES NguoiDung(MaNguoiDung)
);
GO

-- =========================================
-- 11. BẢNG REFRESH TOKENS
-- =========================================
CREATE TABLE RefreshTokens
(
    MaRefreshToken INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung INT NOT NULL,
    TokenHash VARCHAR(255) NOT NULL,
    JwtId VARCHAR(100) NOT NULL,
    ExpiresAtUtc DATETIME2 NOT NULL,
    CreatedAtUtc DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    RevokedAtUtc DATETIME2 NULL,
    ReplacedByTokenHash VARCHAR(255) NULL,
    ReasonRevoked NVARCHAR(200) NULL,
    RemoteIpAddress VARCHAR(64) NULL,
    DaXoa BIT NOT NULL DEFAULT 0,

    CONSTRAINT FK_RefreshTokens_NguoiDung FOREIGN KEY (MaNguoiDung)
        REFERENCES NguoiDung(MaNguoiDung)
);
GO

CREATE UNIQUE INDEX UX_RefreshTokens_TokenHash ON RefreshTokens(TokenHash) WHERE DaXoa = 0;
CREATE INDEX IX_RefreshTokens_NguoiDung_Expires ON RefreshTokens(MaNguoiDung, ExpiresAtUtc) WHERE DaXoa = 0 AND RevokedAtUtc IS NULL;
GO

-- =========================================
-- 12. BẢNG AUDIT LOGS
-- =========================================
CREATE TABLE AuditLogs
(
    MaAuditLog BIGINT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung INT NULL,
    TenDangNhap VARCHAR(50) NULL,
    HanhDong VARCHAR(100) NOT NULL,          -- LOGIN, CHANGE_PASSWORD, LOCK_USER, DELETE_USER, APPROVE_COURSE, SUBMIT_QUIZ...
    TenBang VARCHAR(100) NOT NULL,
    MaBanGhi VARCHAR(50) NULL,
    DuLieuCu NVARCHAR(MAX) NULL,
    DuLieuMoi NVARCHAR(MAX) NULL,
    DiaChiIp VARCHAR(64) NULL,
    CorrelationId VARCHAR(100) NULL,
    ThoiGianUtc DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
GO

CREATE INDEX IX_AuditLogs_ThoiGianUtc ON AuditLogs(ThoiGianUtc DESC);
CREATE INDEX IX_AuditLogs_NguoiDung_HanhDong ON AuditLogs(MaNguoiDung, HanhDong);
GO

-- =========================================
-- 13. BẢNG NGÂN HÀNG CÂU HỎI (Phục vụ thi trắc nghiệm thực tế)
-- =========================================
CREATE TABLE CauHoi
(
    MaCauHoi INT IDENTITY(1,1) PRIMARY KEY,
    MaBaiKiemTra INT NOT NULL,
    NoiDung NVARCHAR(1000) NOT NULL,
    Diem DECIMAL(5,2) NOT NULL DEFAULT 1.0 CHECK (Diem > 0),
    GiaiThich NVARCHAR(1000) NULL,
    SoThuTu INT NOT NULL DEFAULT 1,
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    DaXoa BIT NOT NULL DEFAULT 0,
    NguoiTao INT NULL,
    NgayCapNhat DATETIME NULL,
    NguoiCapNhat INT NULL,

    CONSTRAINT FK_CauHoi_BaiKiemTra FOREIGN KEY (MaBaiKiemTra)
        REFERENCES BaiKiemTra(MaBaiKiemTra)
);
GO

CREATE INDEX IX_CauHoi_BaiKiemTra ON CauHoi(MaBaiKiemTra, SoThuTu) WHERE DaXoa = 0;
GO

-- =========================================
-- 14. BẢNG LỰA CHỌN ĐÁP ÁN
-- =========================================
CREATE TABLE LuaChon
(
    MaLuaChon INT IDENTITY(1,1) PRIMARY KEY,
    MaCauHoi INT NOT NULL,
    NoiDung NVARCHAR(500) NOT NULL,
    LaDapAnDung BIT NOT NULL DEFAULT 0,
    SoThuTu INT NOT NULL DEFAULT 1,
    DaXoa BIT NOT NULL DEFAULT 0,

    CONSTRAINT FK_LuaChon_CauHoi FOREIGN KEY (MaCauHoi)
        REFERENCES CauHoi(MaCauHoi) ON DELETE CASCADE
);
GO

CREATE INDEX IX_LuaChon_CauHoi ON LuaChon(MaCauHoi, SoThuTu) WHERE DaXoa = 0;
GO

-- =========================================
-- 15. BẢNG PHIÊN LÀM BÀI (Kiểm soát đồng hồ phía Server & chống gian lận chuyển tab)
-- =========================================
CREATE TABLE PhienLamBai
(
    MaPhien INT IDENTITY(1,1) PRIMARY KEY,
    MaDangKy INT NOT NULL,
    MaBaiKiemTra INT NOT NULL,
    ThoiGianBatDau DATETIME NOT NULL DEFAULT GETDATE(),
    ThoiGianHetHan DATETIME NOT NULL,
    ThoiGianNop DATETIME NULL,
    SoLanChuyenTab INT NOT NULL DEFAULT 0 CHECK (SoLanChuyenTab >= 0),
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'Đang làm', -- Đang làm, Đã nộp, Hết giờ, Hủy do vi phạm
    DuLieuBaiLamJson NVARCHAR(MAX) NULL,
    MaKetQua INT NULL,
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    DaXoa BIT NOT NULL DEFAULT 0,
    NgayCapNhat DATETIME NULL,

    CONSTRAINT CK_PhienLamBai_TrangThai
        CHECK (TrangThai IN (N'Đang làm', N'Đã nộp', N'Hết giờ', N'Vi phạm quy chế')),

    CONSTRAINT FK_PhienLamBai_DangKy FOREIGN KEY (MaDangKy)
        REFERENCES DangKyKhoaHoc(MaDangKy),

    CONSTRAINT FK_PhienLamBai_BaiKiemTra FOREIGN KEY (MaBaiKiemTra)
        REFERENCES BaiKiemTra(MaBaiKiemTra),

    CONSTRAINT FK_PhienLamBai_KetQua FOREIGN KEY (MaKetQua)
        REFERENCES KetQuaKiemTra(MaKetQua)
);
GO

CREATE INDEX IX_PhienLamBai_DangKy_BaiKT ON PhienLamBai(MaDangKy, MaBaiKiemTra, TrangThai) WHERE DaXoa = 0;
GO

-- =========================================
-- 16. BẢNG TIẾN ĐỘ BÀI GIẢNG (Tách biệt hoàn toàn DaHoanThanh & ThoiLuongDaXem theo giây)
-- =========================================
CREATE TABLE TienDoBaiGiang
(
    MaTienDo INT IDENTITY(1,1) PRIMARY KEY,
    MaDangKy INT NOT NULL,
    MaBaiGiang INT NOT NULL,
    DaHoanThanh BIT NOT NULL DEFAULT 0,
    ThoiLuongDaXem INT NOT NULL DEFAULT 0 CHECK (ThoiLuongDaXem >= 0), -- đơn vị: GIÂY (seconds)
    NgayHoanThanh DATETIME NULL,
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    DaXoa BIT NOT NULL DEFAULT 0,
    NgayCapNhat DATETIME NULL,

    CONSTRAINT FK_TienDo_DangKy FOREIGN KEY (MaDangKy)
        REFERENCES DangKyKhoaHoc(MaDangKy),

    CONSTRAINT FK_TienDo_BaiGiang FOREIGN KEY (MaBaiGiang)
        REFERENCES BaiGiang(MaBaiGiang)
);
GO

CREATE UNIQUE INDEX UX_TienDo_DangKy_BaiGiang ON TienDoBaiGiang(MaDangKy, MaBaiGiang) WHERE DaXoa = 0;
GO

-- =========================================
-- CHỈ MỤC TỐI ƯU HÓA TRUY VẤN & PHÂN TRANG
-- =========================================
CREATE INDEX IX_KhoaHoc_DanhMuc ON KhoaHoc(MaDanhMuc, MaKhoaHoc) INCLUDE (TenKhoaHoc, Gia, MaGiangVien, TrangThai, TrangThaiDuyet) WHERE DaXoa = 0;
CREATE INDEX IX_KhoaHoc_GiangVien ON KhoaHoc(MaGiangVien, MaKhoaHoc) INCLUDE (TenKhoaHoc, Gia, MaDanhMuc, TrangThai, TrangThaiDuyet) WHERE DaXoa = 0;
CREATE INDEX IX_DangKy_KhoaHoc ON DangKyKhoaHoc(MaKhoaHoc, MaSinhVien) INCLUDE (TienDoPhanTram, TrangThai, NgayDangKy) WHERE DaXoa = 0;
CREATE INDEX IX_KetQua_BaiKiemTra ON KetQuaKiemTra(MaBaiKiemTra, MaDangKy) INCLUDE (DiemSo, DanhGia, LanThu, NgayNop) WHERE DaXoa = 0;
CREATE INDEX IX_ThongBao_NguoiDung ON ThongBao(MaNguoiDung, NgayGui DESC) INCLUDE (TieuDe, TrangThai) WHERE DaXoa = 0;
GO

SET NOEXEC OFF;
GO
