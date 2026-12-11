# ADR-001: Gộp còn 4 project, phụ thuộc một chiều

- Trạng thái: Đã chốt
- Ngày: 2026-12-12

## Bối cảnh
Src ban đầu có 7 project (domain, contract, application, persistence, infrastructure, presentation, api). Thêm 1 API mới phải mở 3 project và khoảng 5 file. Cùng một loại code nằm ở 2 chỗ (ví dụ `security` ở 2 project). Team mới không theo kịp.

## Quyết định
Còn 4 project: `domain`, `application`, `infrastructure`, `api`.

```
api → application, infrastructure
infrastructure → application → domain
```

- `domain`: không phụ thuộc gì.
- `application`: chỉ phụ thuộc `domain`, không có package EF Core, Npgsql, Redis.
- `infrastructure`: gồm `persistence/` (EF Core, repository, migration, seeder) và `services/` (JWT, mail, ảnh, Redis, Google).
- `api`: `Program.cs`, `endpoints/`, `setup/`.
- Namespace viết thường, đúng theo thư mục.

## Lý do
- Mỗi loại code có đúng 1 chỗ để đặt, nên người mới biết file nằm đâu.
- Thêm 1 API mới chỉ mở 2 project thay vì 3.
- Logic nghiệp vụ và các behavior của pipeline không đổi, vì chúng nằm trong từng file chứ không phụ thuộc ranh giới project.

## Phương án đã loại
- Giữ 7 project: quá nhiều ranh giới cho quy mô team, người mới khó theo kịp.
- Giữ `contract` tách riêng: chỉ có ích khi có client .NET dùng chung DTO. RallyHub không có.

## Hệ quả
- Trình biên dịch không còn chặn "endpoint dùng thẳng `AppDbContext`", vì `api` phải tham chiếu `infrastructure`. Phần này bù bằng test kiến trúc ở `be_rallyhubv2.tests.unit/architecture/ArchitectureTests.cs` (3 luật: domain độc lập, application không phụ thuộc infrastructure hoặc api, endpoint không dùng database trực tiếp).
- Test kiến trúc đỏ thì sửa code, không nới luật.
- Tên schema Swagger đổi theo tên type phẳng (xem ADR-003).
