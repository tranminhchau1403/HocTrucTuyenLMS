USE QuanLyHocTrucTuyen;
GO

-- Đếm số bản ghi từng bảng để kiểm tra số lượng >= 2.000 bản ghi
SELECT 'NguoiDung' AS Bang, COUNT(*) AS SoDong FROM NguoiDung UNION ALL
SELECT 'SinhVien', COUNT(*) FROM SinhVien UNION ALL
SELECT 'GiangVien', COUNT(*) FROM GiangVien UNION ALL
SELECT 'DanhMuc', COUNT(*) FROM DanhMuc UNION ALL
SELECT 'KhoaHoc', COUNT(*) FROM KhoaHoc UNION ALL
SELECT 'BaiGiang', COUNT(*) FROM BaiGiang UNION ALL
SELECT 'DangKyKhoaHoc', COUNT(*) FROM DangKyKhoaHoc UNION ALL
SELECT 'TienDoBaiGiang', COUNT(*) FROM TienDoBaiGiang UNION ALL
SELECT 'BaiKiemTra', COUNT(*) FROM BaiKiemTra UNION ALL
SELECT 'CauHoi', COUNT(*) FROM CauHoi UNION ALL
SELECT 'LuaChon', COUNT(*) FROM LuaChon UNION ALL
SELECT 'KetQuaKiemTra', COUNT(*) FROM KetQuaKiemTra UNION ALL
SELECT 'ThongBao', COUNT(*) FROM ThongBao UNION ALL
SELECT 'AuditLogs', COUNT(*) FROM AuditLogs;
GO

-- Kiểm tra thử mật khẩu BCrypt của admin và giảng viên/học viên
SELECT TOP 5 MaNguoiDung, TenDangNhap, MatKhau, HoTen, Email, QuyenHan, TrangThai
FROM NguoiDung;
GO

-- Kiểm tra Stored Procedure báo cáo tổng quan
EXEC sp_BaoCao_ThongKeTongQuan;
GO
