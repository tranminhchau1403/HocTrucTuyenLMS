using System.Collections.Generic;
using System.IO;
using ClosedXML.Excel;
using Models;

namespace BLL.Export
{
    public interface IExportService
    {
        byte[] GenerateOverviewExcel(BaoCaoTongQuanModel report);
        byte[] GenerateGradebookExcel(string tenKhoaHoc, IEnumerable<KetQuaKiemTraModel> ketQuaList);
    }

    /// <summary>
    /// Dịch vụ xuất báo cáo tổng quan và bảng điểm khóa học ra định dạng Excel (.xlsx)
    /// </summary>
    public class ExportService : IExportService
    {
        public static readonly ExportService Shared = new();

        public byte[] GenerateOverviewExcel(BaoCaoTongQuanModel report)
        {
            using var workbook = new XLWorkbook();
            var ws = workbook.Worksheets.Add("BaoCaoTongQuan");

            ws.Cell(1, 1).Value = "BÁO CÁO QUẢN TRỊ HỆ THỐNG CT LMS";
            ws.Cell(1, 1).Style.Font.Bold = true;
            ws.Cell(1, 1).Style.Font.FontSize = 16;
            ws.Cell(1, 1).Style.Font.FontColor = XLColor.White;
            ws.Range(1, 1, 1, 4).Merge().Style.Fill.BackgroundColor = XLColor.Navy;
            ws.Row(1).Height = 30;

            ws.Cell(3, 1).Value = "Tổng số người dùng:";
            ws.Cell(3, 2).Value = report.TongNguoiDung;
            ws.Cell(3, 3).Value = "Tổng số khóa học:";
            ws.Cell(3, 4).Value = report.TongKhoaHoc;

            ws.Cell(4, 1).Value = "Tổng số học viên:";
            ws.Cell(4, 2).Value = report.TongHocVien;
            ws.Cell(4, 3).Value = "Tổng lượt đăng ký:";
            ws.Cell(4, 4).Value = report.TongLuotDangKy;

            ws.Cell(5, 1).Value = "Tổng số giảng viên:";
            ws.Cell(5, 2).Value = report.TongGiangVien;
            ws.Cell(5, 3).Value = "Khóa học chờ duyệt:";
            ws.Cell(5, 4).Value = report.SoKhoaHocChoDuyet;

            ws.Range(3, 1, 5, 4).Style.Border.OutsideBorder = XLBorderStyleValues.Thin;
            ws.Range(3, 1, 5, 4).Style.Font.FontSize = 11;

            ws.Cell(7, 1).Value = "TOP KHÓA HỌC ĐƯỢC ĐĂNG KÝ NHIỀU NHẤT";
            ws.Cell(7, 1).Style.Font.Bold = true;
            ws.Range(7, 1, 7, 4).Merge().Style.Fill.BackgroundColor = XLColor.LightBlue;

            ws.Cell(8, 1).Value = "Mã KH";
            ws.Cell(8, 2).Value = "Tên Khóa Học";
            ws.Cell(8, 3).Value = "Giảng Viên";
            ws.Cell(8, 4).Value = "Số Lượng Học Viên";
            ws.Range(8, 1, 8, 4).Style.Font.Bold = true;
            ws.Range(8, 1, 8, 4).Style.Fill.BackgroundColor = XLColor.AliceBlue;

            int row = 9;
            if (report.TopKhoaHoc != null)
            {
                foreach (var kh in report.TopKhoaHoc)
                {
                    ws.Cell(row, 1).Value = kh.MaKhoaHoc;
                    ws.Cell(row, 2).Value = kh.TenKhoaHoc;
                    ws.Cell(row, 3).Value = kh.TenGiangVien;
                    ws.Cell(row, 4).Value = kh.SoLuongHocVien;
                    row++;
                }
            }

            ws.Columns().AdjustToContents();
            using var stream = new MemoryStream();
            workbook.SaveAs(stream);
            return stream.ToArray();
        }

        public byte[] GenerateGradebookExcel(string tenKhoaHoc, IEnumerable<KetQuaKiemTraModel> ketQuaList)
        {
            using var workbook = new XLWorkbook();
            var ws = workbook.Worksheets.Add("BangDiem");

            ws.Cell(1, 1).Value = $"BẢNG ĐIỂM CHI TIẾT - KHÓA HỌC: {tenKhoaHoc.ToUpper()}";
            ws.Cell(1, 1).Style.Font.Bold = true;
            ws.Cell(1, 1).Style.Font.FontSize = 14;
            ws.Range(1, 1, 1, 7).Merge().Style.Fill.BackgroundColor = XLColor.FromHtml("#1b4b72");
            ws.Cell(1, 1).Style.Font.FontColor = XLColor.White;

            string[] headers = { "Mã KQ", "Mã Đăng Ký", "Tên Học Viên", "Bài Kiểm Tra", "Lần Thi", "Điểm Số", "Ngày Nộp" };
            for (int i = 0; i < headers.Length; i++)
            {
                ws.Cell(3, i + 1).Value = headers[i];
                ws.Cell(3, i + 1).Style.Font.Bold = true;
                ws.Cell(3, i + 1).Style.Fill.BackgroundColor = XLColor.LightGray;
            }

            int row = 4;
            foreach (var kq in ketQuaList)
            {
                ws.Cell(row, 1).Value = kq.MaKetQua;
                ws.Cell(row, 2).Value = kq.MaDangKy;
                ws.Cell(row, 3).Value = kq.HoTenSinhVien ?? $"Học viên #{kq.MaDangKy}";
                ws.Cell(row, 4).Value = kq.TieuDeBaiKiemTra ?? $"Bài kiểm tra #{kq.MaBaiKiemTra}";
                ws.Cell(row, 5).Value = kq.LanThu;
                ws.Cell(row, 6).Value = kq.DiemSo;
                ws.Cell(row, 7).Value = kq.NgayNop.ToString("dd/MM/yyyy HH:mm");
                row++;
            }

            ws.Columns().AdjustToContents();
            using var stream = new MemoryStream();
            workbook.SaveAs(stream);
            return stream.ToArray();
        }
    }
}
