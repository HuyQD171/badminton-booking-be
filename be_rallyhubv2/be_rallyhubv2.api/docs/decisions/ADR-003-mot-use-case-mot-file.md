# ADR-003: 1 use case = 1 file, tên type phẳng

- Trạng thái: Đã chốt
- Ngày: 2026-12-12

## Bối cảnh
Trước đây type lồng trong `static class Command` / `Query` / `Request` / `Response` (ví dụ `Command.Login`, `Response.Session`), và một use case rải ra nhiều file nhỏ. Khó tìm, khó đọc, tên không nói được loại type nào.

## Quyết định
- Mỗi use case một file `<UseCase>.cs`, chứa `XCommand` hoặc `XQuery`, `XValidator` và `XHandler`.
- Tên type phẳng: `XCommand`, `XQuery`, `XRequest`, `XResponse`. Ví dụ `LoginCommand`, `GetMeQuery`, `SessionResponse`.
- DTO của một cụm nằm chung trong `<Cụm>Dtos.cs`, mã lỗi trong `<Cụm>Errors.cs`.
- Những thứ nhỏ và hay đi cùng nhau thì gộp một file. Thứ sẽ lớn dần (entity, handler, repository, configuration) thì mỗi cái một file.

## Lý do
- Mở một file là thấy cả use case.
- Tên type tự cho biết nó là command, query, request hay response.

## Phương án đã loại
- Type lồng trong `static class`: tên dài, khó tìm bằng tìm kiếm tên type.
- Mỗi type một file cho cả những thứ nhỏ: nhiều file, một use case rải nhiều nơi.

## Hệ quả
- Tên schema Swagger đổi theo tên type (ví dụ `UserInfo` thành `UserInfoResponse`). `SwaggerSetup.SchemaId` đặt tên dễ đọc cho kiểu generic (`PagedResult<X>` thành `PagedResultOfX`).
- Mẫu để copy: `application/features/platform/`.
