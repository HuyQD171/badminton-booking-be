# ADR-007: Đặt sân khóa dòng sân theo thứ tự `Id`

- Trạng thái: Đã chốt
- Ngày: 2026-12-12

## Bối cảnh
Hai người có thể đặt cùng một sân, cùng khung giờ, cùng lúc. Một lần đặt có thể gồm nhiều sân. Nếu hai transaction khóa các sân theo thứ tự ngược nhau thì chúng chờ nhau và PostgreSQL phải hủy một bên (deadlock).

## Quyết định
- Trong transaction đặt sân, khóa dòng sân trước khi ghi: `SELECT 1 FROM courts WHERE id = ... FOR NO KEY UPDATE`.
- Nhiều sân thì khóa **theo thứ tự `Id` tăng dần**.
- Nếu vẫn xảy ra deadlock (`40P01`) hoặc lỗi serialization, `PostgresErrorTranslator` dịch thành `ConcurrencyConflictException`, trả về cho client dưới dạng xung đột (409, mã `Common.ConcurrencyConflict`).

## Lý do
- Khóa trước khi ghi thì hai người đặt cùng sân phải xếp hàng, người sau thấy sân đã bị chiếm.
- Mọi transaction cùng một thứ tự khóa thì không tạo vòng chờ, nên không deadlock.
- Có test chứng minh: `DeadlockTranslationTests` và các test guardrail đặt sân.

## Phương án đã loại
- Không khóa, chỉ dựa vào constraint cuối cùng: lỗi xuất hiện muộn, người dùng nhận thông báo khó hiểu.
- Khóa theo thứ tự tùy ý: dễ deadlock khi đặt nhiều sân.

## Hệ quả
- Mọi tính năng ghi nhiều sân phải theo đúng thứ tự `Id`.
- Không nới hay xóa constraint database để "cho chạy được".
- Webhook thanh toán có thể gửi lặp: giao dịch đã ghi rồi thì trả thành công và bỏ qua.
