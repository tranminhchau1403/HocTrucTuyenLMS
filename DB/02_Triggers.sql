USE QuanLyHocTrucTuyen;
GO

SET QUOTED_IDENTIFIER ON;
GO

-- =========================================
-- 1. TRIGGER TỰ CẬP NHẬT NgayCapNhat (13 bảng có cột NgayCapNhat)
-- =========================================
DECLARE @t TABLE (Ten SYSNAME, Pk SYSNAME);
INSERT INTO @t VALUES
('NguoiDung','MaNguoiDung'), ('SinhVien','MaSinhVien'), ('GiangVien','MaGiangVien'),
('DanhMuc','MaDanhMuc'), ('KhoaHoc','MaKhoaHoc'), ('BaiGiang','MaBaiGiang'),
('DangKyKhoaHoc','MaDangKy'), ('BaiKiemTra','MaBaiKiemTra'),
('KetQuaKiemTra','MaKetQua'), ('ThongBao','MaThongBao'),
('CauHoi','MaCauHoi'), ('PhienLamBai','MaPhien'),
('TienDoBaiGiang','MaTienDo');

DECLARE @ten SYSNAME, @pk SYSNAME, @sql NVARCHAR(MAX);
DECLARE c CURSOR FOR SELECT Ten, Pk FROM @t;
OPEN c;
FETCH NEXT FROM c INTO @ten, @pk;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @sql = N'CREATE TRIGGER TR_' + @ten + N'_CapNhat ON ' + @ten + N' AFTER UPDATE AS
    BEGIN
        SET NOCOUNT ON;
        IF TRIGGER_NESTLEVEL(OBJECT_ID(''TR_' + @ten + N'_CapNhat'')) > 1 RETURN;
        UPDATE x SET NgayCapNhat = GETDATE()
        FROM ' + @ten + N' x JOIN inserted i ON i.' + @pk + N' = x.' + @pk + N';
    END';
    EXEC (@sql);
    FETCH NEXT FROM c INTO @ten, @pk;
END
CLOSE c; DEALLOCATE c;
GO

-- =========================================
-- 2. TRIGGER ĐỒNG BỘ QUYỀN HẠN VỚI HỒ SƠ
-- SinhVien -> 'Học viên'; GiangVien -> 'Giảng viên'
-- =========================================
CREATE TRIGGER TR_SinhVien_KiemTraQuyen ON SinhVien AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i JOIN NguoiDung n ON n.MaNguoiDung = i.MaNguoiDung
               WHERE n.QuyenHan <> N'Học viên')
    BEGIN
        RAISERROR(N'Người dùng gắn hồ sơ Sinh viên phải có quyền Học viên.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

CREATE TRIGGER TR_GiangVien_KiemTraQuyen ON GiangVien AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i JOIN NguoiDung n ON n.MaNguoiDung = i.MaNguoiDung
               WHERE n.QuyenHan <> N'Giảng viên')
    BEGIN
        RAISERROR(N'Người dùng gắn hồ sơ Giảng viên phải có quyền Giảng viên.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- Đổi QuyenHan của người dùng đã có hồ sơ sẽ bị chặn
CREATE TRIGGER TR_NguoiDung_KiemTraQuyen ON NguoiDung AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(QuyenHan) RETURN;
    IF EXISTS (SELECT 1 FROM inserted i JOIN SinhVien s ON s.MaNguoiDung = i.MaNguoiDung
               WHERE s.DaXoa = 0 AND i.QuyenHan <> N'Học viên')
       OR EXISTS (SELECT 1 FROM inserted i JOIN GiangVien g ON g.MaNguoiDung = i.MaNguoiDung
               WHERE g.DaXoa = 0 AND i.QuyenHan <> N'Giảng viên')
    BEGIN
        RAISERROR(N'Không thể đổi quyền hạn: người dùng đã có hồ sơ vai trò khác.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- =========================================
-- 3. TRIGGER KẾT QUẢ KIỂM TRA
-- Kiểm tra 0 <= DiemSo <= DiemToiDa và sao chép DiemDat
-- =========================================
CREATE TRIGGER TR_KetQuaKiemTra_KiemTra ON KetQuaKiemTra AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i JOIN BaiKiemTra b ON b.MaBaiKiemTra = i.MaBaiKiemTra
               WHERE i.DiemSo > b.DiemToiDa)
    BEGIN
        RAISERROR(N'DiemSo vượt quá DiemToiDa của bài kiểm tra.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    -- Bài kiểm tra phải thuộc khóa học mà đăng ký đó tham gia
    IF EXISTS (SELECT 1 FROM inserted i
               JOIN BaiKiemTra b ON b.MaBaiKiemTra = i.MaBaiKiemTra
               JOIN DangKyKhoaHoc d ON d.MaDangKy = i.MaDangKy
               WHERE b.MaKhoaHoc <> d.MaKhoaHoc)
    BEGIN
        RAISERROR(N'Bài kiểm tra không thuộc khóa học của đăng ký này.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    UPDATE k SET DiemDat = b.DiemDat
    FROM KetQuaKiemTra k
    JOIN inserted i ON i.MaKetQua = k.MaKetQua
    JOIN BaiKiemTra b ON b.MaBaiKiemTra = k.MaBaiKiemTra
    WHERE k.DiemDat IS NULL OR k.DiemDat <> b.DiemDat;
END;
GO

-- =========================================
-- 4. TRIGGER ĐỒNG BỘ TIẾN ĐỘ BÀI GIẢNG -> ĐĂNG KÝ KHÓA HỌC
-- Tự động tính lại TienDoPhanTram khi học viên hoàn thành bài giảng
-- =========================================
CREATE TRIGGER TR_TienDoBaiGiang_DongBoDangKy ON TienDoBaiGiang AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @AffectedEnrollments TABLE (MaDangKy INT PRIMARY KEY);
    INSERT INTO @AffectedEnrollments (MaDangKy)
    SELECT DISTINCT MaDangKy FROM inserted WHERE MaDangKy IS NOT NULL
    UNION
    SELECT DISTINCT MaDangKy FROM deleted WHERE MaDangKy IS NOT NULL;

    UPDATE dk
    SET TienDoPhanTram = CASE
            WHEN ISNULL(stats.TongBaiGiang, 0) = 0 THEN 0
            WHEN CAST(stats.SoBaiHoanThanh * 100.0 / stats.TongBaiGiang AS DECIMAL(5,2)) > 100 THEN 100
            ELSE CAST(stats.SoBaiHoanThanh * 100.0 / stats.TongBaiGiang AS DECIMAL(5,2))
        END
    FROM DangKyKhoaHoc dk
    JOIN @AffectedEnrollments a ON a.MaDangKy = dk.MaDangKy
    CROSS APPLY (
        SELECT
            (SELECT COUNT(*) FROM BaiGiang bg WHERE bg.MaKhoaHoc = dk.MaKhoaHoc AND bg.DaXoa = 0 AND bg.TrangThai = 1) AS TongBaiGiang,
            (SELECT COUNT(*) FROM TienDoBaiGiang td
             JOIN BaiGiang bg2 ON bg2.MaBaiGiang = td.MaBaiGiang
             WHERE td.MaDangKy = dk.MaDangKy AND td.DaXoa = 0 AND td.DaHoanThanh = 1
               AND bg2.MaKhoaHoc = dk.MaKhoaHoc AND bg2.DaXoa = 0 AND bg2.TrangThai = 1) AS SoBaiHoanThanh
    ) stats;
END;
GO
