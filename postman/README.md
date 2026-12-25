# Bộ kiểm thử Postman cho CT LMS

Thư mục này chứa cả định dạng **Postman v3 (YAML)** (tối ưu cho Git diff/review) và **Postman v2.1 (JSON)** (tương thích với Postman Desktop App và Newman).

## 1. Cấu trúc tệp
- `collections/CT LMS/` — Collection v3 YAML gồm 10 thư mục (186 requests), bao phủ toàn bộ 5 services (`API_GateWay` 5200, `API_Login` 5201, `API_Admin` 5202, `API_GiangVien` 5203, `API_SinhVien` 5204).
- `environments/CT_LMS_Local.environment.yaml` — Environment v3 YAML (`CT_LMS_Local`).
- `CT_LMS.postman_collection.json` — Bản xuất v2.1 JSON đồng bộ từ collection v3.
- `CT_LMS.postman_environment.json` — Bản xuất Environment JSON (`CT_LMS_Local`).

> **Bảo mật Git:** Các biến `admin_password`, `teacher_password`, `student_password`, `admin_token`, `teacher_token`, `student_token`, `refresh_token` được để rỗng (`""`) và đánh dấu `secret`. Không commit mật khẩu thật lên Git.

## 2. Chạy kiểm thử bằng Postman CLI
```powershell
postman collection run "postman/collections/CT LMS" `
  -e "postman/environments/CT_LMS_Local.environment.yaml" `
  --env-var "admin_password=ad@123" `
  --env-var "teacher_password=gv01@123" `
  --env-var "student_password=hv001@123" `
  --no-report-events
```

## 3. Chạy kiểm thử bằng Newman (JSON v2.1)
```bash
npx newman run postman/CT_LMS.postman_collection.json \
  -e postman/CT_LMS.postman_environment.json \
  --env-var "admin_password=$ADMIN_PASSWORD" \
  --env-var "teacher_password=$TEACHER_PASSWORD" \
  --env-var "student_password=$STUDENT_PASSWORD"
```

## 4. Tích hợp vào GitHub Actions (`.github/workflows/ci-cd.yml`)
Thêm step sau khi khởi chạy Docker Compose hoặc các service nền:
```yaml
      - name: Run Postman API Tests
        run: |
          npm install -g postman-cli
          postman collection run "postman/collections/CT LMS" \
            -e "postman/environments/CT_LMS_Local.environment.yaml" \
            --env-var "admin_password=${{ secrets.CTLMS_TEST_PASSWORD }}" \
            --env-var "teacher_password=${{ secrets.CTLMS_TEST_PASSWORD }}" \
            --env-var "student_password=${{ secrets.CTLMS_TEST_PASSWORD }}" \
            --no-report-events
```
