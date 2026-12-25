/**
 * tien-ich.js — Tiện ích thông báo nổi (Toast Notifications) và xuất dữ liệu bảng cho CT LMS
 */

const TienIch = {
  thongBao: function (thongDiep, loai = 'thong-tin') {
    let container = document.getElementById('toast-container');
    if (!container) {
      container = document.createElement('div');
      container.id = 'toast-container';
      container.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        z-index: 9999;
        display: flex;
        flex-direction: column;
        gap: 10px;
        pointer-events: none;
      `;
      document.body.appendChild(container);
    }

    const toast = document.createElement('div');
    toast.style.cssText = `
      min-width: 280px;
      max-width: 420px;
      padding: 12px 18px;
      border-radius: 10px;
      font-size: 14px;
      font-weight: 500;
      color: #ffffff;
      box-shadow: 0 10px 25px -5px rgba(0,0,0,0.25);
      display: flex;
      align-items: center;
      gap: 12px;
      pointer-events: auto;
      transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
      transform: translateX(100%);
      opacity: 0;
    `;

    let icon = 'bi-info-circle-fill';
    let bgColor = '#0284c7';

    if (loai === 'thanh-cong') {
      bgColor = '#10b981';
      icon = 'bi-check-circle-fill';
    } else if (loai === 'canh-bao') {
      bgColor = '#f59e0b';
      icon = 'bi-exclamation-triangle-fill';
    } else if (loai === 'nguy-hiem' || loai === 'loi') {
      bgColor = '#ef4444';
      icon = 'bi-x-circle-fill';
    }

    toast.style.backgroundColor = bgColor;
    toast.innerHTML = `<i class="bi ${icon}" style="font-size: 18px;"></i> <span>${thongDiep}</span>`;
    container.appendChild(toast);

    requestAnimationFrame(() => {
      toast.style.transform = 'translateX(0)';
      toast.style.opacity = '1';
    });

    setTimeout(() => {
      toast.style.transform = 'translateX(100%)';
      toast.style.opacity = '0';
      setTimeout(() => {
        if (toast.parentNode) {
          toast.parentNode.removeChild(toast);
        }
      }, 300);
    }, 3500);
  }
};
