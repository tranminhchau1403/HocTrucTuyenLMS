using System.Security.Claims;
using BLL;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Models;

namespace API_SinhVien.Controllers
{
    [Route("api/[controller]")]
    [Route("api/v1/learning-results")]
    [ApiController]
    [Authorize(Roles = "Học viên")]
    public class KetQuaHocTapController : ControllerBase
    {
        private readonly BaoCaoBLL _baoCaoBLL;
        private readonly SinhVienBLL _sinhVienBLL;

        public KetQuaHocTapController(BaoCaoBLL baoCaoBLL, SinhVienBLL sinhVienBLL)
        {
            _baoCaoBLL = baoCaoBLL;
            _sinhVienBLL = sinhVienBLL;
        }

        private int LayMaSinhVien()
        {
            var svClaim = User.FindFirst("MaSinhVien")?.Value;
            if (int.TryParse(svClaim, out int msv) && msv > 0) return msv;

            var idClaim = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (int.TryParse(idClaim, out int uid))
            {
                var sv = _sinhVienBLL.GetByMaNguoiDung(uid);
                return sv?.MaSinhVien ?? 0;
            }
            return 0;
        }

        /// <summary>Lấy toàn bộ kết quả học tập của học viên chia thành 2 nhóm: Đã hoàn thành và Chưa hoàn thành</summary>
        [HttpGet("CuaToi")]
        [HttpGet]
        public IActionResult CuaToi()
        {
            int msv = LayMaSinhVien();
            if (msv <= 0)
                return Unauthorized(ApiResponse<object>.Fail(401, "Không tìm thấy thông tin học viên."));

            var result = _baoCaoBLL.GetKetQuaHocTapSinhVien(msv);
            return Ok(ApiResponse<TongHopKetQuaHocTapModel>.Ok(result));
        }

        /// <summary>Lấy kết quả học tập chi tiết của một lượt đăng ký khóa học</summary>
        [HttpGet("TheoDangKy/{maDangKy}")]
        [HttpGet("{maDangKy}")]
        public IActionResult TheoDangKy(int maDangKy)
        {
            int msv = LayMaSinhVien();
            var item = _baoCaoBLL.GetKetQuaHocTapTheoDangKy(msv, maDangKy);
            if (item == null)
                return NotFound(ApiResponse<object>.Fail(404, "Không tìm thấy kết quả học tập cho lượt đăng ký này."));

            return Ok(ApiResponse<KetQuaHocTapMonHocModel>.Ok(item));
        }
    }
}
