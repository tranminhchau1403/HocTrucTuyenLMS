/**
 * goi-api.js — Dịch vụ gọi API Gateway qua AngularJS $http cho Hệ Thống CT LMS
 */

(function () {
  'use strict';

  var app = angular.module('lmsApp');

  app.factory('ApiService', ['$http', function ($http) {
    return {
      // 1. Xác thực & Tài khoản
      dangNhap: function (data) {
        return $http.post(TIEN_TO_API.login + '/DangNhap', data);
      },
      lamMoiToken: function (data) {
        return $http.post(TIEN_TO_API.login + '/RefreshToken', data);
      },
      thuHoiToken: function (data) {
        return $http.post(TIEN_TO_API.login + '/RevokeToken', data);
      },
      dangKy: function (data) {
        return $http.post(TIEN_TO_API.login + '/DangKy', data);
      },
      dangKyHocVien: function (data) {
        return $http.post(TIEN_TO_API.login + '/DangKyHocVien', data);
      },
      layThongTin: function () {
        return $http.get(TIEN_TO_API.login + '/LayThongTin');
      },
      doiMatKhau: function (data) {
        return $http.post(TIEN_TO_API.login + '/DoiMatKhau', data);
      },
      resetDuLieuMau: function () {
        return $http.post(TIEN_TO_API.login + '/ResetDuLieuMau');
      },

      // 2. Thông báo
      layThongBaoCuaToi: function () {
        return $http.get(TIEN_TO_API.thongbao + '/CuaToi');
      },
      danhDauDaDoc: function (id) {
        return $http.put(TIEN_TO_API.thongbao + '/DaDoc/' + id);
      },
      xoaThongBao: function (id) {
        return $http.delete(TIEN_TO_API.thongbao + '/Xoa/' + id);
      },

      // 3. Admin: Báo cáo quản trị, Phê duyệt, Quản lý người dùng, Danh mục
      layBaoCaoTongQuan: function () {
        return $http.get(TIEN_TO_API.admin + '/BaoCao/TongQuan');
      },
      xuatExcelBaoCaoTongQuan: function () {
        return TIEN_TO_API.admin + '/BaoCao/XuatExcel';
      },
      pheDuyetKhoaHoc: function (maKh, data) {
        return $http.put(TIEN_TO_API.admin + '/BaoCao/PheDuyetKhoaHoc/' + maKh, data);
      },
      layDanhSachNguoiDung: function (params) {
        return $http.get(TIEN_TO_API.admin + '/NguoiDung/LayDanhSach', { params: params });
      },
      xacMinhGiangVien: function (id) {
        return $http.put(TIEN_TO_API.admin + '/NguoiDung/XacMinhGiangVien/' + id);
      },
      doiTrangThaiNguoiDung: function (id, data) {
        return $http.put(TIEN_TO_API.admin + '/NguoiDung/DoiTrangThai/' + id, data);
      },
      xoaNguoiDung: function (id) {
        return $http.delete(TIEN_TO_API.admin + '/NguoiDung/Xoa/' + id);
      },
      layDanhSachDanhMuc: function () {
        return $http.get(TIEN_TO_API.admin + '/DanhMuc/LayDanhSach');
      },
      themDanhMuc: function (data) {
        return $http.post(TIEN_TO_API.admin + '/DanhMuc/Them', data);
      },
      suaDanhMuc: function (id, data) {
        return $http.put(TIEN_TO_API.admin + '/DanhMuc/Sua/' + id, data);
      },
      xoaDanhMuc: function (id) {
        return $http.delete(TIEN_TO_API.admin + '/DanhMuc/Xoa/' + id);
      },

      // 4. Giảng viên: Thống kê, Quản lý Khóa học, Gửi duyệt, Bài giảng, Đề kiểm tra, Bảng điểm, Hồ sơ
      layThongKeGiangVien: function () {
        return $http.get(TIEN_TO_API.giangvien + '/KhoaHoc/ThongKeGiangVien');
      },
      layKhoaHocCuaToiGV: function (params) {
        return $http.get(TIEN_TO_API.giangvien + '/KhoaHoc/LayDanhSachCuaToi', { params: params });
      },
      taoKhoaHoc: function (data) {
        return $http.post(TIEN_TO_API.giangvien + '/KhoaHoc/TaoKhoaHoc', data);
      },
      suaKhoaHoc: function (id, data) {
        return $http.put(TIEN_TO_API.giangvien + '/KhoaHoc/Sua/' + id, data);
      },
      guiDuyetKhoaHoc: function (id) {
        return $http.post(TIEN_TO_API.giangvien + '/KhoaHoc/GuiDuyet/' + id);
      },
      xoaKhoaHoc: function (id) {
        return $http.delete(TIEN_TO_API.giangvien + '/KhoaHoc/Xoa/' + id);
      },
      layBaiGiangTheoKhoaHoc: function (maKh, maDk) {
        var url = TIEN_TO_API.giangvien + '/BaiGiang/LayTheoKhoaHoc/' + maKh;
        if (maDk) url += '?maDangKy=' + maDk;
        return $http.get(url);
      },
      layBaiTestTheoKhoaHoc: function (maKh) {
        return $http.get(TIEN_TO_API.giangvien + '/BaiKiemTra/LayTheoKhoaHoc/' + maKh);
      },
      layBangDiemKhoaHoc: function (maKh, params) {
        return $http.get(TIEN_TO_API.giangvien + '/BangDiem/LayKetQuaTheoKhoaHoc/' + maKh, { params: params });
      },
      capNhatHoSoGV: function (data) {
        return $http.put(TIEN_TO_API.giangvien + '/HoSo/CapNhat', data);
      },

      // 5. Học viên: Khám phá, Ghi danh, Tuần tự, Thời lượng xem, Thi chống gian lận, Kết quả học tập, Hồ sơ
      traCuuKhoaHoc: function (params) {
        return $http.get(TIEN_TO_API.sinhvien + '/KhoaHoc/TraCuu', { params: params });
      },
      layChiTietKhoaHoc: function (id) {
        return $http.get(TIEN_TO_API.sinhvien + '/KhoaHoc/ChiTiet/' + id);
      },
      ghiDanhKhoaHoc: function (maKh) {
        return $http.post(TIEN_TO_API.sinhvien + '/DangKyKhoaHoc/GhiDanh/' + maKh);
      },
      layKhoaHocCuaToiHV: function (params) {
        return $http.get(TIEN_TO_API.sinhvien + '/DangKyKhoaHoc/KhoaHocCuaToi', { params: params });
      },
      hoanThanhBaiGiangTuanTu: function (data) {
        return $http.post(TIEN_TO_API.sinhvien + '/DangKyKhoaHoc/HoanThanhBaiGiang', data);
      },
      capNhatThoiLuongXem: function (data) {
        return $http.put(TIEN_TO_API.sinhvien + '/DangKyKhoaHoc/CapNhatThoiLuongXem', data);
      },
      layBaiTestTheoKhoaHocHV: function (maKh) {
        return $http.get(TIEN_TO_API.sinhvien + '/BaiKiemTra/LayDanhSach/' + maKh);
      },
      batDauPhienLamBai: function (maBkt, maDk) {
        return $http.post(TIEN_TO_API.sinhvien + '/BaiKiemTra/BatDau/' + maBkt + '?maDangKy=' + maDk);
      },
      nopBaiTest: function (data) {
        return $http.post(TIEN_TO_API.sinhvien + '/KetQuaKiemTra/NopBai', data);
      },
      layLichSuLamBai: function (maDk) {
        return $http.get(TIEN_TO_API.sinhvien + '/KetQuaKiemTra/LichSuLamBai/' + maDk);
      },
      layKetQuaHocTapCuaToi: function () {
        return $http.get(TIEN_TO_API.sinhvien + '/KetQuaHocTap/CuaToi');
      },
      layKetQuaHocTapTheoDangKy: function (maDk) {
        return $http.get(TIEN_TO_API.sinhvien + '/KetQuaHocTap/TheoDangKy/' + maDk);
      },
      capNhatHoSoHV: function (data) {
        return $http.put(TIEN_TO_API.sinhvien + '/HoSo/CapNhat', data);
      }
    };
  }]);

})();
