---
name: rh-implement
description: Viết code và test RallyHub theo một TDD đã duyệt (TDD = tài liệu thiết kế kỹ thuật). Dùng khi người dùng nói "code theo TDD-...", "/rh-implement TDD-...", hoặc bắt đầu code một User Story.
---

# Code theo TDD đã duyệt

Đầu vào: mã TDD, ví dụ `TDD-FAVORITE-001`.

`docs/` dưới đây là `be_rallyhubv2/be_rallyhubv2.api/docs/`. Đường dẫn `application/`, `domain/`, `infrastructure/`, `api/` nằm trong `be_rallyhubv2/be_rallyhubv2.<tên project>/`.

## Bước 1: Kiểm điều kiện

1. Mở `docs/tdd/<mã TDD>-*.md`. Không có → DỪNG, báo người dùng.
2. `status` khác `approved` → DỪNG. Không code khi TDD chưa duyệt.
3. Đang ở nhánh `main` hoặc `develop` → DỪNG, nhắc người dùng tạo nhánh `feature/<mã-us-viết-thường>` từ `develop`.

## Bước 2: Đọc context (bắt buộc)

1. `AGENTS.md`, `CONTRIBUTING.md`.
2. Toàn bộ TDD và US của nó (`docs/stories/<story>-*.md`).
3. ADR được TDD nhắc tới (`docs/decisions/`).
4. Code mẫu: `application/features/platform/`, `api/endpoints/PlatformEndpoints.cs`, test tương ứng.
5. Mọi file TDD mục 2.1 ghi "Sửa": đọc bản hiện tại trước khi sửa.

## Bước 3: Code

1. Tạo/sửa đúng các file trong TDD mục 2.1. File không có trong danh sách mà buộc phải sửa → ghi lý do để báo người dùng.
2. API đúng TDD mục 6: method, URL, quyền, request, response, status.
3. Mã lỗi đúng TDD mục 8: `<Cụm>Errors.cs`, câu ở cả `ErrorMessages.resx` và `ErrorMessages.vi.resx`, thêm vào `AllCodes()` trong `tests.unit/abstractions/ErrorMessagesTests.cs`.
4. Mỗi quy tắc làm đúng chỗ TDD mục 5 (validator / handler / database).
5. Đồng thời và transaction đúng TDD mục 9.
6. Sửa entity/configuration → tạo migration, tên theo TDD mục 3.3: `dotnet ef migrations add <Tên> --project be_rallyhubv2/be_rallyhubv2.infrastructure --startup-project be_rallyhubv2/be_rallyhubv2.api`.

## Bước 4: Test theo Test Plan

1. Mỗi dòng TDD mục 10 có ít nhất 1 test, đúng loại (Unit / Integration), đúng Given/When/Then.
2. Gắn `[Trait("Spec", "<mã TDD>/Txx")]` cho từng test.
3. Unit: `be_rallyhubv2.tests.unit/features/<cụm>/`. Integration: `be_rallyhubv2.tests.integration/api/`. Theo kiểu test có sẵn ở đó.
4. Test kiểm kết quả thật: status, `code`, dữ liệu trong database. Không assert cho có.

## Bước 5: Chạy lệnh kiểm

1. `dotnet build be_rallyhubv2/be_rallyhubv2.sln -c Release`
2. `dotnet test be_rallyhubv2/be_rallyhubv2.tests.unit`
3. `dotnet test be_rallyhubv2/be_rallyhubv2.tests.integration` (cần Docker)
4. `dotnet format whitespace be_rallyhubv2/be_rallyhubv2.sln`
5. `dotnet tool restore` rồi `dotnet ef migrations has-pending-model-changes --project be_rallyhubv2/be_rallyhubv2.infrastructure --startup-project be_rallyhubv2/be_rallyhubv2.api`

Đỏ → sửa code (không sửa test cho khớp code sai, không nới luật kiến trúc). Sau 3 lần vẫn đỏ → DỪNG, báo người dùng.

## Bước 6: Báo kết quả

In: danh sách file tạo/sửa, kết quả 5 lệnh, Test Plan ID nào đã có test. Nhắc người dùng chạy `/rh-self-check code` rồi tự commit và mở PR.

## Dừng và hỏi người dùng (không tự quyết)

- Cần API, mã lỗi, bảng, trường, nghiệp vụ mà TDD không có. TDD sai hoặc mâu thuẫn với code hiện có.
- Cần migration mà TDD ghi không (hoặc ngược lại).

## Không được

- Không đổi API, mã lỗi, nghiệp vụ so với TDD. Không sửa US, TDD. Không sửa migration đã merge.
- Không `git commit`, `git push`, không tạo PR. Người dùng tự làm.
