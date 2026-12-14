# ADR-008: Lỗi nghiệp vụ là `Result`, thông báo song ngữ bằng `.resx`

- Trạng thái: Đã chốt
- Ngày: 2026-12-12

## Bối cảnh
Lỗi nghiệp vụ (hết sân, không đủ quyền, không tìm thấy) xảy ra thường xuyên. Client cần mã lỗi ổn định để xử lý, và người dùng cần thông báo đúng ngôn ngữ.

## Quyết định
- Handler trả `Result.Failure(...)` cho lỗi nghiệp vụ, **không ném exception**.
- Mã lỗi khai báo trong `features/<cụm>/<Cụm>Errors.cs`, tên `<Cụm>.<ĐiềuGì>` (ví dụ `Booking.SlotTaken`).
- Mỗi mã lỗi có câu thông báo trong **cả hai** `ErrorMessages.resx` (tiếng Anh) và `ErrorMessages.vi.resx` (tiếng Việt). Ngôn ngữ theo header `Accept-Language`, mặc định `vi`.
- Mọi lỗi trả về dạng `ProblemDetails` kèm trường `code`.
- Mã HTTP: 400 dữ liệu sai kiểu; 401 chưa đăng nhập; 403 thiếu quyền; 404 không tìm thấy; 409 xung đột; 422 vi phạm luật kiểm tra.

## Lý do
- Lỗi nghiệp vụ là kết quả bình thường, không phải tình huống bất thường, nên không dùng exception.
- Client dựa vào `code` ổn định, không phụ thuộc câu chữ thông báo.
- `ErrorMessagesTests` bắt thiếu bản dịch ngay khi chạy test.

## Phương án đã loại
- Ném exception cho lỗi nghiệp vụ: khó theo dõi luồng, và đắt hơn khi lỗi xảy ra thường xuyên.
- Chỉ một ngôn ngữ: team yêu cầu song ngữ.

## Hệ quả
- Thêm mã lỗi phải: khai báo ở `<Cụm>Errors.cs`, thêm câu vào cả hai file `.resx`, thêm class lỗi vào `AllCodes()` trong `ErrorMessagesTests`.
- Lỗi sinh từ constraint database thêm vào `ConstraintErrorMap`.
- Chỉ lỗi trả từ handler mới dùng `{0}`; thông báo của validator thì không.
