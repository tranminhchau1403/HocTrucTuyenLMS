using System;
using System.Collections.Generic;
using System.Data;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using Dapper;
using Microsoft.Data.SqlClient;
using Models;

namespace DAL
{
    public interface IBaoCaoRepository
    {
        BaoCaoTongQuanModel GetTongQuan();
        ThongKeGiangVienModel GetThongKeGiangVien(int maGiangVien);
        List<KetQuaHocTapMonHocModel> GetKetQuaHocTapSinhVien(int maSinhVien, int? maDangKy = null);
        void ResetDuLieuMau();
    }

    public class BaoCaoDAL : IBaoCaoRepository
    {
        public BaoCaoTongQuanModel GetTongQuan()
        {
            using var conn = KetNoi.GetConnection();
            conn.Open();

            using var multi = conn.QueryMultiple("sp_BaoCao_ThongKeTongQuan", commandType: CommandType.StoredProcedure);
            var res = multi.ReadFirstOrDefault<BaoCaoTongQuanModel>() ?? new BaoCaoTongQuanModel();
            res.TopKhoaHoc = multi.Read<KhoaHocPhoBienModel>().ToList();
            return res;
        }

        public ThongKeGiangVienModel GetThongKeGiangVien(int maGiangVien)
        {
            using var conn = KetNoi.GetConnection();
            conn.Open();
            return conn.QueryFirstOrDefault<ThongKeGiangVienModel>(
                "sp_BaoCao_ThongKeGiangVien",
                new { MaGiangVien = maGiangVien },
                commandType: CommandType.StoredProcedure) ?? new ThongKeGiangVienModel();
        }

        public List<KetQuaHocTapMonHocModel> GetKetQuaHocTapSinhVien(int maSinhVien, int? maDangKy = null)
        {
            using var conn = KetNoi.GetConnection();
            conn.Open();
            return conn.Query<KetQuaHocTapMonHocModel>(
                "sp_HocVien_LayKetQuaHocTap",
                new { MaSinhVien = maSinhVien, MaDangKy = maDangKy },
                commandType: CommandType.StoredProcedure).ToList();
        }

        public void ResetDuLieuMau()
        {
            string? seedPath = FindSeedFile();
            if (seedPath == null)
                throw new InvalidOperationException("Không tìm thấy tệp DB/03_SeedMau.sql để khôi phục dữ liệu mẫu.");

            string script = File.ReadAllText(seedPath);
            // Tách theo dòng GO (chuẩn SQL Server)
            var batches = Regex.Split(script, @"^\s*GO\s*$", RegexOptions.Multiline | RegexOptions.IgnoreCase)
                .Select(b => b.Trim())
                .Where(b => !string.IsNullOrWhiteSpace(b)
                            && !b.StartsWith("USE ", StringComparison.OrdinalIgnoreCase))
                .ToList();

            using var conn = KetNoi.GetConnection();
            conn.Open();
            using var tran = conn.BeginTransaction();
            try
            {
                // Xóa sạch dữ liệu theo đúng thứ tự khóa ngoại và reset IDENTITY về 0
                string[] clearSql =
                {
                    "DELETE FROM PhienLamBai;",
                    "DELETE FROM KetQuaKiemTra;",
                    "DELETE FROM TienDoBaiGiang;",
                    "DELETE FROM ChungChi;",
                    "DELETE FROM DangKyKhoaHoc;",
                    "DELETE FROM LuaChon;",
                    "DELETE FROM CauHoi;",
                    "DELETE FROM BaiKiemTra;",
                    "DELETE FROM BaiGiang;",
                    "DELETE FROM KhoaHoc;",
                    "DELETE FROM DanhMuc;",
                    "DELETE FROM ThongBao;",
                    "DELETE FROM RefreshTokens;",
                    "DELETE FROM AuditLogs;",
                    "DELETE FROM SinhVien;",
                    "DELETE FROM GiangVien;",
                    "DELETE FROM NguoiDung;",
                    "DBCC CHECKIDENT ('PhienLamBai', RESEED, 0);",
                    "DBCC CHECKIDENT ('KetQuaKiemTra', RESEED, 0);",
                    "DBCC CHECKIDENT ('TienDoBaiGiang', RESEED, 0);",
                    "DBCC CHECKIDENT ('ChungChi', RESEED, 0);",
                    "DBCC CHECKIDENT ('DangKyKhoaHoc', RESEED, 0);",
                    "DBCC CHECKIDENT ('LuaChon', RESEED, 0);",
                    "DBCC CHECKIDENT ('CauHoi', RESEED, 0);",
                    "DBCC CHECKIDENT ('BaiKiemTra', RESEED, 0);",
                    "DBCC CHECKIDENT ('BaiGiang', RESEED, 0);",
                    "DBCC CHECKIDENT ('KhoaHoc', RESEED, 0);",
                    "DBCC CHECKIDENT ('DanhMuc', RESEED, 0);",
                    "DBCC CHECKIDENT ('ThongBao', RESEED, 0);",
                    "DBCC CHECKIDENT ('RefreshTokens', RESEED, 0);",
                    "DBCC CHECKIDENT ('AuditLogs', RESEED, 0);",
                    "DBCC CHECKIDENT ('SinhVien', RESEED, 0);",
                    "DBCC CHECKIDENT ('GiangVien', RESEED, 0);",
                    "DBCC CHECKIDENT ('NguoiDung', RESEED, 0);"
                };

                foreach (var sql in clearSql)
                {
                    conn.Execute(sql, transaction: tran);
                }

                foreach (var batch in batches)
                {
                    conn.Execute(batch, transaction: tran);
                }

                tran.Commit();
            }
            catch
            {
                tran.Rollback();
                throw;
            }
        }

        private static string? FindSeedFile()
        {
            var candidates = new[]
            {
                Path.Combine(AppContext.BaseDirectory, "DB", "03_SeedMau.sql"),
                Path.Combine(Directory.GetCurrentDirectory(), "DB", "03_SeedMau.sql"),
                Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "..", "..", "DB", "03_SeedMau.sql")),
                Path.GetFullPath(Path.Combine(Directory.GetCurrentDirectory(), "..", "..", "DB", "03_SeedMau.sql")),
                Path.GetFullPath(Path.Combine(Directory.GetCurrentDirectory(), "..", "DB", "03_SeedMau.sql"))
            };
            return candidates.FirstOrDefault(File.Exists);
        }
    }
}
