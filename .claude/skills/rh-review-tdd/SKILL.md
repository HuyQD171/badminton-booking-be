---
name: rh-review-tdd
description: Leader duyệt TDD (tài liệu thiết kế) của member theo checklist RallyHub - gọi agent rh-supervisor (Opus) chấm, xuất báo cáo làm vòng sơ loại. Chỉ leader dùng. Dùng khi leader nói "/rh-review-tdd <nhánh hoặc file>", "duyệt TDD ...".
---

# Duyệt TDD (vòng sơ loại của AI)

Đầu vào: tên nhánh PR (vd `docs/tdd-favorite-001`) **hoặc** đường dẫn file TDD trên máy.

Phải mở Claude Code ở gốc repo, để có agent `rh-supervisor`.

## Luật

- KHÔNG `git commit`, `push`, `merge`, không tạo hay merge PR, không bình luận lên GitHub.
- Không tự đổi `status` của TDD. Leader đổi sang `approved` trong PR rồi merge.

## Bước 1: Lấy TDD

1. Đầu vào là file có trên máy → `WT` = gốc repo hiện tại.
2. Đầu vào là nhánh → tạo worktree chỉ đọc theo `.claude/skills/rh-review-code/SKILL.md` bước 1 (không cần copy appsettings, không cần `dotnet tool restore`).
3. Tìm file `be_rallyhubv2/be_rallyhubv2.api/docs/tdd/TDD-*.md` thay đổi trong nhánh. Nhiều file → hỏi leader chọn.
4. Mở US của TDD (`story`). US không `approved` → báo leader ngay (đây là Blocker TDD-01), vẫn chấm tiếp.

## Bước 2: Gọi agent

1. Thư mục báo cáo: `<gốc repo>/be_rallyhubv2/be_rallyhubv2.api/store/teamwork/reviews/<mã TDD>/`. `n` = số file `tdd-*.md` đang có + 1.
2. Gọi `rh-supervisor` với: `stage = TDD`, mã TDD, file TDD, worktree `WT`, vòng `n`, báo cáo vòng trước (nếu có), đường dẫn báo cáo `tdd-<n>.md`.

## Bước 3: Báo leader

In tối đa 15 dòng: dòng kết luận, số lỗi theo mức, 5 lỗi nặng nhất, mục "Cần người quyết", đường dẫn báo cáo.

Nhắc: AI chỉ là vòng sơ loại. Leader đọc "Cần người quyết" và các Blocker trước, rồi đọc lướt TDD (nhất là mục 5, 9, 10).
