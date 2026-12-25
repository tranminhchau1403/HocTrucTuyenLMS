USE QuanLyHocTrucTuyen;
GO

SET QUOTED_IDENTIFIER ON;
GO

-- =================================================================================
-- 1. STORED PROCEDURE: BÁO CÁO THỐNG KÊ TỔNG QUAN & TOP KHÓA HỌC
-- Sử dụng trong BaoCaoDAL với Dapper (CommandType.StoredProcedure)
-- =================================================================================
CREATE OR ALTER PROCEDURE sp_BaoCao_ThongKeTongQuan
AS
BEGIN
    SET NOCOUNT ON;

    -- Result Set 1: Các chỉ số KPI quản trị sạch cho Admin (đã xóa doanh thu & chứng chỉ)
    SELECT 
        (SELECT COUNT(*) FROM NguoiDung WHERE DaXoa = 0) AS TongNguoiDung,
        (SELECT COUNT(*) FROM GiangVien WHERE DaXoa = 0) AS TongGiangVien,
        (SELECT COUNT(*) FROM SinhVien WHERE DaXoa = 0) AS TongHocVien,
        (SELECT COUNT(*) FROM KhoaHoc WHERE DaXoa = 0 AND TrangThaiDuyet = N'Chờ duyệt') AS SoKhoaHocChoDuyet,
        (SELECT COUNT(*) FROM KhoaHoc WHERE DaXoa = 0) AS TongKhoaHoc,
        (SELECT COUNT(*) FROM DangKyKhoaHoc WHERE DaXoa = 0) AS TongLuotDangKy;

    -- Result Set 2: Top 5 khóa học phổ biến nhất
    SELECT TOP 5
        k.MaKhoaHoc,
        k.TenKhoaHoc,
        n.HoTen AS TenGiangVien,
        k.Gia,
        COUNT(d.MaDangKy) AS SoLuongHocVien
    FROM KhoaHoc k
    JOIN GiangVien g ON k.MaGiangVien = g.MaGiangVien
    JOIN NguoiDung n ON g.MaNguoiDung = n.MaNguoiDung
    LEFT JOIN DangKyKhoaHoc d ON k.MaKhoaHoc = d.MaKhoaHoc AND d.DaXoa = 0
    WHERE k.DaXoa = 0
    GROUP BY k.MaKhoaHoc, k.TenKhoaHoc, n.HoTen, k.Gia
    ORDER BY SoLuongHocVien DESC, k.MaKhoaHoc ASC;
END;
GO

-- =================================================================================
-- 2. STORED PROCEDURE: TÌM KIẾM, LỌC ĐA TIÊU CHÍ & PHÂN TRANG KHÓA HỌC
-- Hỗ trợ Whitelist Sort (Chống SQL Injection tuyệt đối)
-- =================================================================================
CREATE OR ALTER PROCEDURE sp_KhoaHoc_TimKiemPhanTrang
    @MaDanhMuc INT = NULL,
    @MaGiangVien INT = NULL,
    @TuKhoa NVARCHAR(200) = NULL,
    @TrangThaiDuyet NVARCHAR(30) = NULL,
    @GiaTu DECIMAL(18,2) = NULL,
    @GiaDen DECIMAL(18,2) = NULL,
    @SortBy VARCHAR(50) = 'MaKhoaHoc',
    @SortOrder VARCHAR(4) = 'DESC',
    @Trang INT = 1,
    @KichThuocTrang INT = 20
AS
BEGIN
    SET NOCOUNT ON;

    IF @Trang < 1 SET @Trang = 1;
    IF @KichThuocTrang < 1 SET @KichThuocTrang = 20;
    IF @KichThuocTrang > 100 SET @KichThuocTrang = 100;

    DECLARE @Offset INT = (@Trang - 1) * @KichThuocTrang;
    DECLARE @SearchPattern NVARCHAR(210) = CASE WHEN NULLIF(LTRIM(RTRIM(@TuKhoa)), N'') IS NULL THEN NULL ELSE N'%' + LTRIM(RTRIM(@TuKhoa)) + N'%' END;

    -- Result Set 1: Tổng số bản ghi thỏa điều kiện
    SELECT COUNT(*) AS TongSo
    FROM KhoaHoc k
    WHERE k.DaXoa = 0
      AND (@MaDanhMuc IS NULL OR k.MaDanhMuc = @MaDanhMuc)
      AND (@MaGiangVien IS NULL OR k.MaGiangVien = @MaGiangVien)
      AND (@TrangThaiDuyet IS NULL OR k.TrangThaiDuyet = @TrangThaiDuyet)
      AND (@GiaTu IS NULL OR k.Gia >= @GiaTu)
      AND (@GiaDen IS NULL OR k.Gia <= @GiaDen)
      AND (@SearchPattern IS NULL OR k.TenKhoaHoc LIKE @SearchPattern OR k.MoTa LIKE @SearchPattern);

    -- Result Set 2: Danh sách phân trang với Whitelist Sort
    SELECT
        k.MaKhoaHoc, k.MaDanhMuc, k.MaGiangVien, k.TenKhoaHoc, k.MoTa, k.Gia,
        k.TrangThai, k.TrangThaiDuyet, k.LyDoTuChoi, k.YeuCauHoanThanhBaiGiang,
        k.NgayTao, k.DaXoa, k.NgayCapNhat,
        d.TenDanhMuc, n.HoTen AS TenGiangVien
    FROM KhoaHoc k
    JOIN DanhMuc d ON k.MaDanhMuc = d.MaDanhMuc
    JOIN GiangVien g ON k.MaGiangVien = g.MaGiangVien
    JOIN NguoiDung n ON g.MaNguoiDung = n.MaNguoiDung
    WHERE k.DaXoa = 0
      AND (@MaDanhMuc IS NULL OR k.MaDanhMuc = @MaDanhMuc)
      AND (@MaGiangVien IS NULL OR k.MaGiangVien = @MaGiangVien)
      AND (@TrangThaiDuyet IS NULL OR k.TrangThaiDuyet = @TrangThaiDuyet)
      AND (@GiaTu IS NULL OR k.Gia >= @GiaTu)
      AND (@GiaDen IS NULL OR k.Gia <= @GiaDen)
      AND (@SearchPattern IS NULL OR k.TenKhoaHoc LIKE @SearchPattern OR k.MoTa LIKE @SearchPattern)
    ORDER BY
        CASE WHEN @SortBy = 'Gia' AND @SortOrder = 'ASC' THEN k.Gia END ASC,
        CASE WHEN @SortBy = 'Gia' AND @SortOrder = 'DESC' THEN k.Gia END DESC,
        CASE WHEN @SortBy = 'TenKhoaHoc' AND @SortOrder = 'ASC' THEN k.TenKhoaHoc END ASC,
        CASE WHEN @SortBy = 'TenKhoaHoc' AND @SortOrder = 'DESC' THEN k.TenKhoaHoc END DESC,
        CASE WHEN @SortBy = 'NgayTao' AND @SortOrder = 'ASC' THEN k.NgayTao END ASC,
        CASE WHEN @SortBy = 'NgayTao' AND @SortOrder = 'DESC' THEN k.NgayTao END DESC,
        CASE WHEN @SortOrder = 'ASC' THEN k.MaKhoaHoc END ASC,
        k.MaKhoaHoc DESC
    OFFSET @Offset ROWS FETCH NEXT @KichThuocTrang ROWS ONLY;
END;
GO

-- =================================================================================
-- 3. STORED PROCEDURE: ĐÁNH DẤU HOÀN THÀNH BÀI GIẢNG TUẦN TỰ (PREREQUISITES)
-- QUY TẮC BẮT BUỘC: KHÔNG thay đổi ThoiLuongDaXem thực tế của video
-- =================================================================================
CREATE OR ALTER PROCEDURE sp_BaiGiang_HoanThanhTuanTu
    @MaDangKy INT,
    @MaBaiGiang INT,
    @MaSinhVien INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @MaKhoaHoc INT, @OwnerSinhVien INT, @SoThuTu INT, @TienQuyetId INT, @YeuCauTuanTu BIT;

        SELECT @MaKhoaHoc = dk.MaKhoaHoc, @OwnerSinhVien = dk.MaSinhVien, @YeuCauTuanTu = kh.YeuCauHoanThanhBaiGiang
        FROM DangKyKhoaHoc dk WITH (UPDLOCK, HOLDLOCK)
        JOIN KhoaHoc kh ON kh.MaKhoaHoc = dk.MaKhoaHoc
        WHERE dk.MaDangKy = @MaDangKy AND dk.DaXoa = 0;

        IF @MaKhoaHoc IS NULL
            THROW 50001, N'Thông tin đăng ký khóa học không tồn tại.', 1;

        IF @OwnerSinhVien <> @MaSinhVien
            THROW 50002, N'Bạn không có quyền cập nhật tiến độ của học viên khác.', 1;

        SELECT @SoThuTu = bg.SoThuTu, @TienQuyetId = bg.BaiGiangTienQuyetId
        FROM BaiGiang bg
        WHERE bg.MaBaiGiang = @MaBaiGiang AND bg.MaKhoaHoc = @MaKhoaHoc AND bg.DaXoa = 0;

        IF @SoThuTu IS NULL
            THROW 50003, N'Bài giảng không thuộc khóa học đã đăng ký.', 1;

        -- Kiểm tra điều kiện tiên quyết nếu khóa học yêu cầu học tuần tự
        IF @YeuCauTuanTu = 1
        BEGIN
            IF @TienQuyetId IS NOT NULL
            BEGIN
                IF NOT EXISTS (SELECT 1 FROM TienDoBaiGiang WHERE MaDangKy = @MaDangKy AND MaBaiGiang = @TienQuyetId AND DaHoanThanh = 1 AND DaXoa = 0)
                    THROW 50004, N'Bạn cần hoàn thành bài giảng đứng trước trước khi học bài này.', 1;
            END
            ELSE IF @SoThuTu > 1
            BEGIN
                DECLARE @PrevBaiGiangId INT;
                SELECT TOP 1 @PrevBaiGiangId = MaBaiGiang
                FROM BaiGiang
                WHERE MaKhoaHoc = @MaKhoaHoc AND SoThuTu < @SoThuTu AND DaXoa = 0 AND TrangThai = 1
                ORDER BY SoThuTu DESC;

                IF @PrevBaiGiangId IS NOT NULL AND NOT EXISTS (
                    SELECT 1 FROM TienDoBaiGiang WHERE MaDangKy = @MaDangKy AND MaBaiGiang = @PrevBaiGiangId AND DaHoanThanh = 1 AND DaXoa = 0
                )
                    THROW 50005, N'Vui lòng hoàn thành bài giảng đứng trước theo đúng thứ tự lộ trình.', 1;
            END
        END

        -- Upsert TienDoBaiGiang: CHỈ bật DaHoanThanh = 1, giữ nguyên tuyệt đối ThoiLuongDaXem
        IF EXISTS (SELECT 1 FROM TienDoBaiGiang WHERE MaDangKy = @MaDangKy AND MaBaiGiang = @MaBaiGiang AND DaXoa = 0)
        BEGIN
            UPDATE TienDoBaiGiang
            SET DaHoanThanh = 1,
                NgayHoanThanh = ISNULL(NgayHoanThanh, GETDATE())
            WHERE MaDangKy = @MaDangKy AND MaBaiGiang = @MaBaiGiang AND DaXoa = 0;
        END
        ELSE
        BEGIN
            INSERT INTO TienDoBaiGiang (MaDangKy, MaBaiGiang, DaHoanThanh, ThoiLuongDaXem, NgayHoanThanh)
            VALUES (@MaDangKy, @MaBaiGiang, 1, 0, GETDATE());
        END

        COMMIT TRANSACTION;

        -- Trả về thông tin đăng ký sau khi Trigger đã tự động đồng bộ TienDoPhanTram
        SELECT MaDangKy, MaSinhVien, MaKhoaHoc, TienDoPhanTram, TrangThai
        FROM DangKyKhoaHoc
        WHERE MaDangKy = @MaDangKy;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- =================================================================================
-- 3B. STORED PROCEDURE: CẬP NHẬT THỜI LƯỢNG THỰC XEM VIDEO (ĐƠN VỊ: GIÂY)
-- KHÔNG tự động đánh dấu DaHoanThanh = 1
-- =================================================================================
CREATE OR ALTER PROCEDURE sp_BaiGiang_CapNhatThoiLuongXem
    @MaDangKy INT,
    @MaBaiGiang INT,
    @MaSinhVien INT,
    @ThoiLuongDaXemGiay INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @ThoiLuongDaXemGiay < 0 SET @ThoiLuongDaXemGiay = 0;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @MaKhoaHoc INT, @OwnerSinhVien INT, @MaxGiay INT;

        SELECT @MaKhoaHoc = dk.MaKhoaHoc, @OwnerSinhVien = dk.MaSinhVien
        FROM DangKyKhoaHoc dk WITH (UPDLOCK, HOLDLOCK)
        WHERE dk.MaDangKy = @MaDangKy AND dk.DaXoa = 0;

        IF @MaKhoaHoc IS NULL
            THROW 50001, N'Thông tin đăng ký khóa học không tồn tại.', 1;

        IF @OwnerSinhVien <> @MaSinhVien
            THROW 50002, N'Bạn không có quyền cập nhật thời lượng xem của học viên khác.', 1;

        SELECT @MaxGiay = bg.ThoiLuong * 60
        FROM BaiGiang bg
        WHERE bg.MaBaiGiang = @MaBaiGiang AND bg.MaKhoaHoc = @MaKhoaHoc AND bg.DaXoa = 0;

        IF @MaxGiay IS NULL
            THROW 50003, N'Bài giảng không thuộc khóa học đã đăng ký.', 1;

        DECLARE @SafeGiay INT = CASE WHEN @MaxGiay > 0 AND @ThoiLuongDaXemGiay > @MaxGiay THEN @MaxGiay ELSE @ThoiLuongDaXemGiay END;

        IF EXISTS (SELECT 1 FROM TienDoBaiGiang WHERE MaDangKy = @MaDangKy AND MaBaiGiang = @MaBaiGiang AND DaXoa = 0)
        BEGIN
            UPDATE TienDoBaiGiang
            SET ThoiLuongDaXem = CASE WHEN @SafeGiay > ThoiLuongDaXem THEN @SafeGiay ELSE ThoiLuongDaXem END
            WHERE MaDangKy = @MaDangKy AND MaBaiGiang = @MaBaiGiang AND DaXoa = 0;
        END
        ELSE
        BEGIN
            INSERT INTO TienDoBaiGiang (MaDangKy, MaBaiGiang, DaHoanThanh, ThoiLuongDaXem, NgayHoanThanh)
            VALUES (@MaDangKy, @MaBaiGiang, 0, @SafeGiay, NULL);
        END

        COMMIT TRANSACTION;

        SELECT MaDangKy, MaBaiGiang, DaHoanThanh, ThoiLuongDaXem AS ThoiLuongDaXemGiay
        FROM TienDoBaiGiang
        WHERE MaDangKy = @MaDangKy AND MaBaiGiang = @MaBaiGiang AND DaXoa = 0;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- =================================================================================
-- 4. STORED PROCEDURE: PHÊ DUYỆT / TỪ CHỐI KHÓA HỌC & GHI AUDIT LOG + THÔNG BÁO
-- =================================================================================
CREATE OR ALTER PROCEDURE sp_KhoaHoc_PheDuyet
    @MaKhoaHoc INT,
    @TrangThaiDuyetMoi NVARCHAR(30), -- N'Đã duyệt' hoặc N'Từ chối'
    @LyDoTuChoi NVARCHAR(500) = NULL,
    @MaAdmin INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @TenKhoaHoc NVARCHAR(200), @MaGiangVien INT, @MaNguoiDungGV INT, @TrangThaiCu NVARCHAR(30);

        SELECT @TenKhoaHoc = k.TenKhoaHoc, @MaGiangVien = k.MaGiangVien,
               @MaNguoiDungGV = g.MaNguoiDung, @TrangThaiCu = k.TrangThaiDuyet
        FROM KhoaHoc k WITH (UPDLOCK, HOLDLOCK)
        JOIN GiangVien g ON g.MaGiangVien = k.MaGiangVien
        WHERE k.MaKhoaHoc = @MaKhoaHoc AND k.DaXoa = 0;

        IF @TenKhoaHoc IS NULL
            THROW 50010, N'Không tìm thấy khóa học cần phê duyệt.', 1;

        UPDATE KhoaHoc
        SET TrangThaiDuyet = @TrangThaiDuyetMoi,
            LyDoTuChoi = CASE WHEN @TrangThaiDuyetMoi = N'Từ chối' THEN @LyDoTuChoi ELSE NULL END,
            TrangThai = CASE WHEN @TrangThaiDuyetMoi = N'Đã duyệt' THEN 1 ELSE 0 END,
            NguoiCapNhat = @MaAdmin
        WHERE MaKhoaHoc = @MaKhoaHoc;

        -- Ghi Audit Log
        INSERT INTO AuditLogs (MaNguoiDung, HanhDong, TenBang, MaBanGhi, DuLieuCu, DuLieuMoi)
        VALUES (@MaAdmin, 'APPROVE_COURSE', 'KhoaHoc', CAST(@MaKhoaHoc AS VARCHAR(50)),
                @TrangThaiCu, @TrangThaiDuyetMoi + ISNULL(N' - Lý do: ' + @LyDoTuChoi, N''));

        -- Gửi thông báo tự động cho Giảng viên
        DECLARE @TieuDeTB NVARCHAR(200) = CASE
            WHEN @TrangThaiDuyetMoi = N'Đã duyệt' THEN N'Khóa học đã được phê duyệt'
            ELSE N'Khóa học cần chỉnh sửa thêm'
        END;
        DECLARE @NoiDungTB NVARCHAR(1000) = CASE
            WHEN @TrangThaiDuyetMoi = N'Đã duyệt' THEN N'Khóa học "' + @TenKhoaHoc + N'" của bạn đã được Admin phê duyệt và xuất bản.'
            ELSE N'Khóa học "' + @TenKhoaHoc + N'" bị từ chối duyệt. Lý do: ' + ISNULL(@LyDoTuChoi, N'Chưa đạt tiêu chuẩn nội dung.')
        END;

        INSERT INTO ThongBao (MaNguoiDung, TieuDe, NoiDung, LoaiThongBao)
        VALUES (@MaNguoiDungGV, @TieuDeTB, @NoiDungTB, N'Kiểm duyệt khóa học');

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- =================================================================================
-- 5. STORED PROCEDURE: BẮT ĐẦU PHIÊN LÀM BÀI KIỂM TRA (SERVER-SIDE TIMER)
-- Kiểm tra điều kiện tiên quyết, số lần làm tối đa, tạo phiên thi có ThoiGianHetHan
-- =================================================================================
CREATE OR ALTER PROCEDURE sp_KiemTra_BatDauPhienLamBai
    @MaDangKy INT,
    @MaBaiKiemTra INT,
    @MaSinhVien INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @MaKhoaHocDK INT, @OwnerSV INT, @TienDoHienTai DECIMAL(5,2);
        DECLARE @MaKhoaHocKT INT, @ThoiGianLamBai INT, @SoLanLamToiDa INT, @YeuCauTienDo DECIMAL(5,2);

        SELECT @MaKhoaHocDK = MaKhoaHoc, @OwnerSV = MaSinhVien, @TienDoHienTai = TienDoPhanTram
        FROM DangKyKhoaHoc WITH (UPDLOCK, HOLDLOCK)
        WHERE MaDangKy = @MaDangKy AND DaXoa = 0;

        IF @MaKhoaHocDK IS NULL
            THROW 50020, N'Không tìm thấy thông tin đăng ký khóa học.', 1;

        IF @OwnerSV <> @MaSinhVien
            THROW 50021, N'Bạn không có quyền thực hiện bài kiểm tra của học viên khác.', 1;

        SELECT @MaKhoaHocKT = MaKhoaHoc, @ThoiGianLamBai = ThoiGianLamBai,
               @SoLanLamToiDa = SoLanLamToiDa, @YeuCauTienDo = YeuCauTienDoToiThieu
        FROM BaiKiemTra
        WHERE MaBaiKiemTra = @MaBaiKiemTra AND DaXoa = 0 AND TrangThai = 1;

        IF @MaKhoaHocKT IS NULL OR @MaKhoaHocKT <> @MaKhoaHocDK
            THROW 50022, N'Bài kiểm tra không tồn tại hoặc không thuộc khóa học đã đăng ký.', 1;

        IF @TienDoHienTai < 100
            THROW 50023, N'Bạn phải hoàn thành 100% các bài học trong khóa để mở khóa bài kiểm tra cuối khóa.', 1;

        -- Đóng các phiên làm bài cũ đã quá hạn
        UPDATE PhienLamBai
        SET TrangThai = N'Hết giờ'
        WHERE MaDangKy = @MaDangKy AND MaBaiKiemTra = @MaBaiKiemTra
          AND TrangThai = N'Đang làm' AND ThoiGianHetHan < GETDATE();

        -- Nếu đang có phiên làm bài còn hạn thì trả về phiên đó
        DECLARE @MaPhienHienTai INT;
        SELECT TOP 1 @MaPhienHienTai = MaPhien
        FROM PhienLamBai
        WHERE MaDangKy = @MaDangKy AND MaBaiKiemTra = @MaBaiKiemTra
          AND TrangThai = N'Đang làm' AND ThoiGianHetHan >= GETDATE() AND DaXoa = 0
        ORDER BY MaPhien DESC;

        IF @MaPhienHienTai IS NULL
        BEGIN
            DECLARE @SoLanDaThi INT;
            SELECT @SoLanDaThi = COUNT(*)
            FROM KetQuaKiemTra
            WHERE MaDangKy = @MaDangKy AND MaBaiKiemTra = @MaBaiKiemTra AND DaXoa = 0;

            IF @SoLanDaThi >= @SoLanLamToiDa
                THROW 50024, N'Bạn đã hết số lượt làm bài tối đa cho bài kiểm tra này.', 1;

            INSERT INTO PhienLamBai (MaDangKy, MaBaiKiemTra, ThoiGianBatDau, ThoiGianHetHan, TrangThai)
            VALUES (@MaDangKy, @MaBaiKiemTra, GETDATE(), DATEADD(MINUTE, @ThoiGianLamBai, GETDATE()), N'Đang làm');

            SET @MaPhienHienTai = SCOPE_IDENTITY();
        END

        COMMIT TRANSACTION;

        SELECT p.MaPhien, p.MaDangKy, p.MaBaiKiemTra, p.ThoiGianBatDau, p.ThoiGianHetHan,
               p.SoLanChuyenTab, p.TrangThai, b.TieuDe, b.ThoiGianLamBai, b.DiemToiDa,
               b.DiemDat, b.TronCauHoi, b.GioiHanChuyenTab
        FROM PhienLamBai p
        JOIN BaiKiemTra b ON b.MaBaiKiemTra = p.MaBaiKiemTra
        WHERE p.MaPhien = @MaPhienHienTai;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- =================================================================================
-- 6. STORED PROCEDURE: LẤY KẾT QUẢ HỌC TẬP CỦA HỌC VIÊN (CHUẨN 3 ĐIỀU KIỆN HOÀN THÀNH)
-- Công thức:
--   DiemVideoThang10 = ROUND(PhanTramXemVideo / 10.0, 2)
--   DiemKiemTra = MAX(DiemSo) các lần thi hợp lệ
--   DiemTrungBinh = ROUND((DiemVideoThang10 + DiemKiemTra) / 2.0, 2)
--   Hoàn thành khi: PhanTramXemVideo >= 80 AND DiemKiemTra >= 5 AND DiemTrungBinh >= 7
-- =================================================================================
CREATE OR ALTER PROCEDURE sp_HocVien_LayKetQuaHocTap
    @MaSinhVien INT,
    @MaDangKy INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH CourseProgress AS (
        SELECT
            dk.MaDangKy,
            dk.MaKhoaHoc,
            kh.TenKhoaHoc,
            dm.TenDanhMuc,
            gv_nd.HoTen AS TenGiangVien,
            dk.TienDoPhanTram AS TienDoBaiHocPhanTram,
            ISNULL(vid.TongThoiLuongVideoGiay, 0) AS TongThoiLuongVideoGiay,
            ISNULL(vid.ThoiLuongDaXemGiay, 0) AS ThoiLuongDaXemGiay,
            CASE
                WHEN ISNULL(vid.TongThoiLuongVideoGiay, 0) = 0 THEN CAST(0 AS DECIMAL(5,2))
                WHEN vid.ThoiLuongDaXemGiay * 100.0 / vid.TongThoiLuongVideoGiay > 100 THEN CAST(100 AS DECIMAL(5,2))
                ELSE CAST(ROUND(vid.ThoiLuongDaXemGiay * 100.0 / vid.TongThoiLuongVideoGiay, 2) AS DECIMAL(5,2))
            END AS PhanTramXemVideo,
            CASE WHEN quiz.SoLanThi > 0 THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END AS DaLamKiemTra,
            ISNULL(quiz.SoLanThi, 0) AS SoLanThi,
            ISNULL(quiz.DiemKiemTra, CAST(0 AS DECIMAL(5,2))) AS DiemKiemTra
        FROM DangKyKhoaHoc dk
        JOIN KhoaHoc kh ON kh.MaKhoaHoc = dk.MaKhoaHoc AND kh.DaXoa = 0
        JOIN DanhMuc dm ON dm.MaDanhMuc = kh.MaDanhMuc
        JOIN GiangVien gv ON gv.MaGiangVien = kh.MaGiangVien
        JOIN NguoiDung gv_nd ON gv_nd.MaNguoiDung = gv.MaNguoiDung
        OUTER APPLY (
            SELECT
                SUM(bg.ThoiLuong * 60) AS TongThoiLuongVideoGiay,
                SUM(
                    CASE
                        WHEN ISNULL(td.ThoiLuongDaXem, 0) > bg.ThoiLuong * 60 THEN bg.ThoiLuong * 60
                        ELSE ISNULL(td.ThoiLuongDaXem, 0)
                    END
                ) AS ThoiLuongDaXemGiay
            FROM BaiGiang bg
            LEFT JOIN TienDoBaiGiang td
                ON td.MaBaiGiang = bg.MaBaiGiang AND td.MaDangKy = dk.MaDangKy AND td.DaXoa = 0
            WHERE bg.MaKhoaHoc = dk.MaKhoaHoc AND bg.DaXoa = 0 AND bg.TrangThai = 1
        ) vid
        OUTER APPLY (
            SELECT
                COUNT(*) AS SoLanThi,
                MAX(kq.DiemSo) AS DiemKiemTra
            FROM KetQuaKiemTra kq
            WHERE kq.MaDangKy = dk.MaDangKy AND kq.DaXoa = 0
        ) quiz
        WHERE dk.MaSinhVien = @MaSinhVien
          AND dk.DaXoa = 0
          AND (@MaDangKy IS NULL OR dk.MaDangKy = @MaDangKy)
    ),
    Scored AS (
        SELECT *,
            CAST(ROUND(PhanTramXemVideo / 10.0, 2) AS DECIMAL(5,2)) AS DiemVideoThang10,
            CAST(ROUND(((PhanTramXemVideo / 10.0) + DiemKiemTra) / 2.0, 2) AS DECIMAL(5,2)) AS DiemTrungBinh
        FROM CourseProgress
    )
    SELECT
        MaDangKy,
        MaKhoaHoc,
        TenKhoaHoc,
        TenDanhMuc,
        TenGiangVien,
        TienDoBaiHocPhanTram,
        TongThoiLuongVideoGiay,
        ThoiLuongDaXemGiay,
        PhanTramXemVideo,
        DiemVideoThang10,
        DaLamKiemTra,
        SoLanThi,
        DiemKiemTra,
        DiemTrungBinh,
        CASE
            WHEN PhanTramXemVideo >= 80 AND DaLamKiemTra = 1 AND DiemKiemTra >= 5.0 AND DiemTrungBinh >= 7.0
            THEN CAST(1 AS BIT)
            ELSE CAST(0 AS BIT)
        END AS DaHoanThanhKhoaHoc
    FROM Scored
    ORDER BY MaDangKy DESC;
END;
GO

-- =================================================================================
-- 7. STORED PROCEDURE: THỐNG KÊ DASHBOARD GIẢNG VIÊN (ĐÚNG 3 CHỈ SỐ THỰC TẾ)
-- 1. Số khóa học đã được phê duyệt
-- 2. Lượt đăng ký khóa học
-- 3. Số học viên đã hoàn thành khóa học (theo đúng 3 điều kiện)
-- =================================================================================
CREATE OR ALTER PROCEDURE sp_BaoCao_ThongKeGiangVien
    @MaGiangVien INT
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH EnrollmentScores AS (
        SELECT
            dk.MaDangKy,
            dk.MaSinhVien,
            CASE
                WHEN ISNULL(vid.TongThoiLuongVideoGiay, 0) = 0 THEN CAST(0 AS DECIMAL(5,2))
                WHEN vid.ThoiLuongDaXemGiay * 100.0 / vid.TongThoiLuongVideoGiay > 100 THEN CAST(100 AS DECIMAL(5,2))
                ELSE CAST(ROUND(vid.ThoiLuongDaXemGiay * 100.0 / vid.TongThoiLuongVideoGiay, 2) AS DECIMAL(5,2))
            END AS PhanTramXemVideo,
            ISNULL(quiz.SoLanThi, 0) AS SoLanThi,
            ISNULL(quiz.DiemKiemTra, CAST(0 AS DECIMAL(5,2))) AS DiemKiemTra
        FROM DangKyKhoaHoc dk
        JOIN KhoaHoc kh ON kh.MaKhoaHoc = dk.MaKhoaHoc
        OUTER APPLY (
            SELECT
                SUM(bg.ThoiLuong * 60) AS TongThoiLuongVideoGiay,
                SUM(CASE WHEN ISNULL(td.ThoiLuongDaXem, 0) > bg.ThoiLuong * 60 THEN bg.ThoiLuong * 60 ELSE ISNULL(td.ThoiLuongDaXem, 0) END) AS ThoiLuongDaXemGiay
            FROM BaiGiang bg
            LEFT JOIN TienDoBaiGiang td ON td.MaBaiGiang = bg.MaBaiGiang AND td.MaDangKy = dk.MaDangKy AND td.DaXoa = 0
            WHERE bg.MaKhoaHoc = dk.MaKhoaHoc AND bg.DaXoa = 0 AND bg.TrangThai = 1
        ) vid
        OUTER APPLY (
            SELECT COUNT(*) AS SoLanThi, MAX(kq.DiemSo) AS DiemKiemTra
            FROM KetQuaKiemTra kq
            WHERE kq.MaDangKy = dk.MaDangKy AND kq.DaXoa = 0
        ) quiz
        WHERE kh.MaGiangVien = @MaGiangVien AND kh.DaXoa = 0 AND dk.DaXoa = 0
    )
    SELECT
        (SELECT COUNT(*) FROM KhoaHoc WHERE MaGiangVien = @MaGiangVien AND DaXoa = 0 AND TrangThaiDuyet = N'Đã duyệt') AS SoKhoaHocDaDuyet,
        (SELECT COUNT(*) FROM EnrollmentScores) AS TongLuotDangKy,
        (SELECT COUNT(*) FROM EnrollmentScores
         WHERE PhanTramXemVideo >= 80
           AND SoLanThi > 0
           AND DiemKiemTra >= 5.0
           AND ROUND(((PhanTramXemVideo / 10.0) + DiemKiemTra) / 2.0, 2) >= 7.0) AS SoHocVienHoanThanh;
END;
GO
