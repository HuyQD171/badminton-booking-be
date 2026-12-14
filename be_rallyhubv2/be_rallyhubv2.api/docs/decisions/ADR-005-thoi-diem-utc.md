# ADR-005: Thời điểm là `DateTimeOffset` UTC, giờ qua `TimeProvider`

- Trạng thái: Đã chốt
- Ngày: 2026-12-12

## Bối cảnh
Hệ thống phục vụ người dùng giờ Việt Nam (UTC+7), nhưng database lưu thời điểm. Nếu mỗi nơi tự lấy giờ và tự đổi múi giờ thì dữ liệu lệch và test khó viết.

## Quyết định
- Thời điểm (một mốc trên trục thời gian) dùng `DateTimeOffset`, **lưu UTC**. `UtcDateTimeOffsetConverter` (đăng ký qua `ConfigureConventions` trong `AppDbContext`) đổi về UTC khi ghi.
- Ngày và giờ trong ngày (lịch sân) dùng `DateOnly` (`yyyy-MM-dd`) và `TimeOnly` (`HH:mm`), hiểu theo giờ Việt Nam.
- Cần giờ hiện tại thì nhận `TimeProvider`, không gọi `DateTime.Now`. Đổi giữa giờ Việt Nam và UTC bằng `VietnamTime` (`domain/VietnamTime.cs`).

## Lý do
- UTC là một chuẩn duy nhất, so sánh và sắp xếp không phụ thuộc múi giờ.
- `TimeProvider` cho phép test cố định giờ.
- Việc đổi giờ Việt Nam gom vào một class.

## Phương án đã loại
- `DateTime` không kèm offset: không biết là giờ nào, dễ lệch múi giờ.
- Lưu giờ Việt Nam trong database: khó so sánh, sai khi đổi múi giờ hiển thị.
- Gọi `DateTime.Now` trực tiếp trong nghiệp vụ: không test được.

## Hệ quả
- `DateTimeOffset ==` so sánh theo thời điểm, không so offset. Đọc lại từ database ra offset 0; không có bước nào tự đổi về +7.
- `DateTimeOffset.UtcNow` vẫn xuất hiện ở `AuditableEntityInterceptor` và `BootstrapAdminSeeder` (hạ tầng, không phải nghiệp vụ). Luật `TimeProvider` áp cho logic nghiệp vụ.
