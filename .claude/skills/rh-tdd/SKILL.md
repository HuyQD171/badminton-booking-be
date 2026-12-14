---
name: rh-tdd
description: Viết TDD (tài liệu thiết kế kỹ thuật, không phải test-driven development) cho một User Story RallyHub đã duyệt. Dùng khi người dùng nói "viết TDD", "/rh-tdd US-...", hoặc bắt đầu thiết kế một US.
---

# Viết TDD cho RallyHub

Đầu vào: mã US, ví dụ `US-FAVORITE-001`.

`docs/` dưới đây là `be_rallyhubv2/be_rallyhubv2.api/docs/`. Đường dẫn `application/`, `domain/`, `infrastructure/`, `api/` nằm trong `be_rallyhubv2/be_rallyhubv2.<tên project>/`.

## Bước 1: Kiểm điều kiện

1. Mở `docs/stories/<mã US>-*.md`. Không có file → DỪNG, báo người dùng.
2. `status` khác `approved` → DỪNG, báo người dùng. Không viết TDD cho US chưa duyệt.
3. Đã có `docs/tdd/TDD-<CỤM>-<NNN>-*.md` → hỏi người dùng: sửa bản đang có hay dừng. Không tạo bản thứ hai.

## Bước 2: Đọc context (bắt buộc, theo thứ tự)

1. `AGENTS.md`, `CONTRIBUTING.md`.
2. `docs/templates/README.md` (định dạng API thật, ví dụ một API đã điền đủ 8 phần).
3. `docs/database/overview.md`; rồi entity (`domain/entities/`) và configuration (`infrastructure/persistence/configurations/`) của mọi bảng US đụng tới.
4. ADR liên quan trong `docs/decisions/`.
5. Code mẫu: `application/features/platform/`, `api/endpoints/PlatformEndpoints.cs`, và test tương ứng trong `be_rallyhubv2.tests.unit/features/` và `be_rallyhubv2.tests.integration/api/`.
6. Template `docs/templates/tdd.md`, checklist `docs/checklists/review-tdd.md`.

## Bước 3: Viết

1. Copy `docs/templates/tdd.md` sang `docs/tdd/TDD-<CỤM>-<NNN>-<slug>.md`: cùng `<CỤM>-<NNN>` và `<slug>` với US.
2. Điền front matter: `story` = mã US, `status: draft`, `version: 1`, `updated` = hôm nay.
3. Điền đủ 13 mục. Mục không dùng thì ghi "Không áp dụng: <lý do>", không xóa mục.
4. Mỗi API đủ 8 phần: mục đích, quyền, request, validation, xử lý, response, lỗi, **sequence diagram riêng**.
5. Mục 5: mọi `R` của US có một dòng. Mục 10 (Test Plan): mọi `AC`, mọi `R`, mọi mã lỗi mới có ít nhất 1 test, có Given/When/Then cụ thể.
6. Ràng buộc (mục 3.2): mở configuration và migration thật để biết database có chặn không. Không đoán.
7. Không tự thêm nghiệp vụ. US thiếu hoặc mâu thuẫn → ghi `[Cần xác nhận] <câu hỏi>` ở mục 12, viết tiếp phần còn lại.

## Bước 4: Tự kiểm

1. Chấm từng tiêu chí trong `docs/checklists/review-tdd.md`, có bằng chứng cho mỗi "Đạt".
2. In bảng: tiêu chí | Đạt / Không đạt / Không áp dụng | bằng chứng hoặc ghi chú.
3. Còn Blocker hoặc Major → sửa rồi chấm lại.
4. Có `bash scripts/check-docs.sh` thì chạy, phải thoát 0.
5. Còn `[Cần xác nhận]` → giữ `status: draft`, liệt kê câu hỏi cho người dùng.
6. Đạt hết → đổi `status: in-review`. Không bao giờ tự đổi sang `approved`.

## Không được

- Không viết code, không sửa test. Không sửa US.
- Không `git commit`, `git push`, không tạo PR. Người dùng tự làm.
