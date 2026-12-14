# Checklist bước Test tính năng

Review code trả lời "code có đúng quy ước, đúng TDD không". Bước Test trả lời câu khác: **tính năng có chạy đúng như US mô tả khi gọi thật không**.

Dùng cho: leader (`/rh-test`), agent test ở workflow tự động. Mức lỗi và định dạng báo cáo: `README.md` cùng thư mục.

## 1. Tiêu chí

| # | Tiêu chí | Cách làm | Mức |
|---|---|---|---|
| TF-01 | Build + toàn bộ test (unit + integration) xanh | Lệnh 2–4 trong `review-code.md` mục 1 | Blocker |
| TF-02 | Mỗi ID trong Test Plan có test chạy và PASS | Với từng ID: `dotnet test <project> --no-build -c Release --filter "Spec=<TDD-ID>/T01"`; số test chạy phải > 0 ở ít nhất 1 project | Blocker |
| TF-03 | Mỗi AC có ít nhất 1 request trong file `.http`, chạy thật, status và `code` khớp TDD | Mục 2, 3 | Blocker |
| TF-04 | Các "Trường hợp cần lưu ý" (US mục 9) đã thử thật hoặc có test tương ứng | Ghi cách thử từng dòng | Major |
| TF-05 | Không có lỗi 500 hay exception lạ trong log khi chạy kịch bản | Đọc log console của app | Blocker |
| TF-06 | Chức năng cũ không hỏng (test cũ xanh) | Đã có ở TF-01 | Blocker |
| TF-07 | Tick cột **QC** trong US cho mục đạt; mục không đạt ghi lý do | Sửa US mục 3, 5, 6, 8, 9 | Major |

**Kết luận:** `PASS` khi **0 Blocker, 0 Major**.

## 2. File `.http` theo từng US

- Đường dẫn: `be_rallyhubv2/be_rallyhubv2.api/http/<US-ID>.http`. **Có commit**, để FE và người sau dùng lại.
- Mỗi request ghi rõ AC nó kiểm (`### AC-01: ...`) và kết quả mong đợi (`# Mong đợi: 201`).
- Mật khẩu **không** ghi trong file. Dùng biến của HTTP client trong IDE (Rider, VS Code REST Client), đặt trong `http/http-client.private.env.json` (đã gitignore):

```json
{ "local": { "adminEmail": "<email BootstrapAdmin>", "adminPassword": "<mật khẩu BootstrapAdmin>" } }
```

- Request ghi (POST, PUT, PATCH, DELETE) phải gửi `Origin` thuộc `Cors:AllowedOrigins`, nếu không sẽ bị chặn chống CSRF (`OriginValidationMiddleware`).

```http
@host = http://localhost:5029
@origin = http://localhost:3000

### Đăng nhập (cookie tự lưu cho các request sau)
POST {{host}}/api/v1/auth/login
Content-Type: application/json
Origin: {{origin}}

{ "email": "{{adminEmail}}", "password": "{{adminPassword}}" }

### AC-01: <mô tả>
# Mong đợi: 201
POST {{host}}/api/v1/<route>
Content-Type: application/json
Origin: {{origin}}

{ }
```

## 3. Gọi API thật bằng dòng lệnh (agent dùng)

Chạy từ thư mục `be_rallyhubv2/` (của repo hoặc worktree đang test). Cần Docker đang chạy, và `be_rallyhubv2.api/appsettings.json` có `BootstrapAdmin`.

```bash
# 1. Hạ tầng + app (Development tự migrate và seed khi khởi động)
docker compose up -d --wait
dotnet run --project be_rallyhubv2.api --launch-profile http > "$TMP/rh-api.log" 2>&1 &   # ghi lại PID để tắt sau
# chờ tới khi: curl -s -o /dev/null -w "%{http_code}" http://localhost:5029/api/v1/auth/me  trả 401

# 2. Đăng nhập: đọc tài khoản từ appsettings.json, KHÔNG in mật khẩu ra màn hình hay đưa vào dòng lệnh
JAR="$TMP/rh-cookies.txt"
node -e 'const fs=require("fs");const c=JSON.parse(fs.readFileSync("be_rallyhubv2.api/appsettings.json","utf8").replace(/^﻿/,"")).BootstrapAdmin;process.stdout.write(JSON.stringify({email:c.Email,password:c.Password}))' \
  | curl -s -c "$JAR" -o /dev/null -w "%{http_code}\n" -H "Content-Type: application/json" -H "Origin: http://localhost:3000" --data-binary @- http://localhost:5029/api/v1/auth/login
# Mong đợi: 200

# 3. Gọi từng request trong file .http
curl -s -b "$JAR" -w "\n%{http_code}\n" -H "Content-Type: application/json" -H "Origin: http://localhost:3000" -X POST --data '{ }' http://localhost:5029/api/v1/<route>

# 4. Xong: tắt đúng tiến trình app đã bật (theo PID). docker compose để nguyên.
```

- Ghi vào báo cáo: request, status thật, `code` thật (nếu lỗi), so với TDD.
- Không in cookie, mật khẩu, token ra báo cáo.
- Cổng 5029 và database `docker compose` dùng chung: mỗi lúc chỉ test 1 US.
