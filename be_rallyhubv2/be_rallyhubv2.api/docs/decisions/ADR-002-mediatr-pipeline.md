# ADR-002: MediatR + pipeline behavior, handler không gọi `SaveChanges`

- Trạng thái: Đã chốt
- Ngày: 2026-12-12

## Bối cảnh
Mọi use case cần cùng một bộ việc: ghi log, kiểm dữ liệu, dịch lỗi constraint của database, mở transaction và lưu. Nếu để từng handler tự làm thì mỗi người làm một kiểu và dễ quên.

## Quyết định
- Dùng MediatR. Endpoint chỉ gửi `XCommand` / `XQuery` qua `ISender`.
- Các việc chung nằm trong pipeline behavior, chạy theo thứ tự:

```
Logging → Validation → (Caching, query có ICacheable) → ConstraintViolation → Transaction (command) → Handler → Repository
```

- Handler **không** gọi `SaveChanges`. Transaction behavior tự lưu khi `Result` thành công và rollback khi thất bại.
- Endpoint **không** dùng repository hay `AppDbContext`.

## Lý do
- Handler chỉ còn nghiệp vụ, nên ngắn và giống nhau giữa các tính năng.
- Lưu và rollback ở một chỗ duy nhất, nên không có handler quên lưu hay lưu hai lần.
- Lỗi constraint của PostgreSQL được dịch thành mã lỗi nghiệp vụ ở một chỗ (`ConstraintErrorMap`).

## Phương án đã loại
- Handler tự gọi `SaveChanges`: dễ quên, và khó đảm bảo mỗi command là một transaction.
- Endpoint gọi thẳng `AppDbContext` hoặc repository: bỏ qua pipeline nên mất log, validate, transaction.

## Hệ quả
- Luật "endpoint không dùng database trực tiếp" được test tự động (`Endpoints_do_not_use_the_database_directly`).
- Muốn dịch thêm lỗi constraint thì thêm vào `ConstraintErrorMap` (`application/common/ConstraintViolationBehavior.cs`).
