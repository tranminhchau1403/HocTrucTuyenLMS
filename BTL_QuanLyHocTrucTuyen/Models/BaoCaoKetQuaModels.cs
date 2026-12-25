using System;
using System.Collections.Generic;

namespace Models
{
    public class BaoCaoTongQuanModel
    {
        public int TongNguoiDung { get; set; }
        public int TongGiangVien { get; set; }
        public int TongHocVien { get; set; }
        public int SoKhoaHocChoDuyet { get; set; }
        public int TongKhoaHoc { get; set; }
        public int TongLuotDangKy { get; set; }
        public List<KhoaHocPhoBienModel> TopKhoaHoc { get; set; } = new();
    }

    public class KhoaHocPhoBienModel
    {
        public int MaKhoaHoc { get; set; }
        public string TenKhoaHoc { get; set; } = string.Empty;
        public string TenGiangVien { get; set; } = string.Empty;
        public decimal Gia { get; set; }
        public int SoLuongHocVien { get; set; }
    }

    public class ThongKeGiangVienModel
    {
        public int SoKhoaHocDaDuyet { get; set; }
        public int TongLuotDangKy { get; set; }
        public int SoHocVienHoanThanh { get; set; }
    }

    public class KetQuaHocTapMonHocModel
    {
        public int MaDangKy { get; set; }
        public int MaKhoaHoc { get; set; }
        public string TenKhoaHoc { get; set; } = string.Empty;
        public string TenDanhMuc { get; set; } = string.Empty;
        public string TenGiangVien { get; set; } = string.Empty;
        public decimal TienDoBaiHocPhanTram { get; set; }
        public int TongThoiLuongVideoGiay { get; set; }
        public int ThoiLuongDaXemGiay { get; set; }
        public decimal PhanTramXemVideo { get; set; }
        public decimal DiemVideoThang10 { get; set; }
        public bool DaLamKiemTra { get; set; }
        public int SoLanThi { get; set; }
        public decimal DiemKiemTra { get; set; }
        public decimal DiemTrungBinh { get; set; }
        public bool DaHoanThanhKhoaHoc { get; set; }
    }

    public class TongHopKetQuaHocTapModel
    {
        public List<KetQuaHocTapMonHocModel> MonDaHoanThanh { get; set; } = new();
        public List<KetQuaHocTapMonHocModel> MonChuaHoanThanh { get; set; } = new();
    }
}
