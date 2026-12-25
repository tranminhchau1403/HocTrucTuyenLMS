using System;
using System.Collections.Generic;
using System.Linq;
using BLL.Caching;
using DAL;
using Models;

namespace BLL
{
    public class BaoCaoBLL
    {
        private const string ReportOverviewCacheKey = "lms:reports:overview";
        private readonly IBaoCaoRepository _dal;
        private readonly ICacheService _cache;

        public BaoCaoBLL(IBaoCaoRepository? dal = null, ICacheService? cache = null)
        {
            _dal = dal ?? new BaoCaoDAL();
            _cache = cache ?? HybridCacheService.Shared;
        }

        public BaoCaoTongQuanModel GetTongQuan()
        {
            return _cache.GetOrCreate(
                ReportOverviewCacheKey,
                () => _dal.GetTongQuan(),
                TimeSpan.FromMinutes(2),
                TimeSpan.FromMinutes(1)) ?? new BaoCaoTongQuanModel();
        }

        public ThongKeGiangVienModel GetThongKeGiangVien(int maGiangVien)
        {
            if (maGiangVien <= 0)
                throw new ArgumentException("Mã giảng viên không hợp lệ.");
            return _dal.GetThongKeGiangVien(maGiangVien);
        }

        public TongHopKetQuaHocTapModel GetKetQuaHocTapSinhVien(int maSinhVien)
        {
            if (maSinhVien <= 0)
                return new TongHopKetQuaHocTapModel();

            var all = _dal.GetKetQuaHocTapSinhVien(maSinhVien);
            return new TongHopKetQuaHocTapModel
            {
                MonDaHoanThanh = all.Where(x => x.DaHoanThanhKhoaHoc).ToList(),
                MonChuaHoanThanh = all.Where(x => !x.DaHoanThanhKhoaHoc).ToList()
            };
        }

        public KetQuaHocTapMonHocModel? GetKetQuaHocTapTheoDangKy(int maSinhVien, int maDangKy)
        {
            if (maSinhVien <= 0 || maDangKy <= 0) return null;
            return _dal.GetKetQuaHocTapSinhVien(maSinhVien, maDangKy).FirstOrDefault();
        }

        public void ResetDuLieuMau()
        {
            _dal.ResetDuLieuMau();
            _cache.RemoveByPrefix("lms:");
        }
    }
}
