# ADR-004: Tiền là `long`, đơn vị đồng

- Trạng thái: Đã chốt
- Ngày: 2026-12-12

## Bối cảnh
Đặt sân, hoa hồng, phí nền tảng đều tính tiền VND. VND không có phần lẻ.

## Quyết định
Mọi số tiền là `long`, đơn vị đồng. Validator dùng `.VndAmount()` (`application/common/MoneyRules.cs`).

## Lý do
- `long` cộng trừ chính xác, không có sai số làm tròn.
- VND không có phần thập phân nên không cần kiểu thập phân.
- Không cho lọt giá trị lẻ như 1000.5 vào dữ liệu.

## Phương án đã loại
- `double`: sai số dấu phẩy động, không dùng cho tiền.
- `decimal`: thừa phần thập phân so với nhu cầu, và cho phép giá trị lẻ lọt vào.

## Hệ quả
- Giá trị theo phần trăm (ví dụ `platform_fee_percent`) tính xong phải làm tròn về `long`. Làm tròn ở **một chỗ**, không rải nhiều nơi.
