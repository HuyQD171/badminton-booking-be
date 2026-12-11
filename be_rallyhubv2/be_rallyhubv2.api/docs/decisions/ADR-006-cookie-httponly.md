# ADR-006: Token trong cookie HttpOnly, chống CSRF bằng kiểm origin

- Trạng thái: Đã chốt
- Ngày: 2026-12-12

## Bối cảnh
Frontend cần đăng nhập và gọi API. Cần chỗ cất access token và refresh token an toàn, và chống các request giả mạo từ trang web khác.

## Quyết định
- Access token và refresh token nằm trong **cookie HttpOnly**. FE không đọc, không lưu, không tự gắn token.
- FE gọi API với `credentials: "include"`; origin của FE phải nằm trong `Cors:AllowedOrigins`.
- Request ghi (`POST`, `PUT`, `PATCH`, `DELETE`) từ origin lạ bị chặn (chống CSRF).
- Trong handler, lấy người đang đăng nhập qua `ICurrentUser`.
- Endpoint: `GET /api/v1/auth/me`, `POST /api/v1/auth/login`, `/google`, `/refresh`, `/logout`.

## Lý do
- Cookie HttpOnly thì JavaScript không đọc được, nên lỗi XSS không lấy được token.
- FE không phải giữ token nên ít chỗ để làm sai.
- Cookie tự gửi theo request nên cần chống CSRF; kiểm origin cho request ghi là cách chặn.

## Phương án đã loại
- Cất token trong `localStorage` hoặc biến JavaScript rồi gắn header `Authorization`: XSS lấy được token.

## Hệ quả
- FE bắt buộc `credentials: "include"` và phải khai báo origin trong CORS.
- Refresh token bị thu hồi khi đăng xuất.
