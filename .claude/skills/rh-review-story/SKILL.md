---
name: rh-review-story
description: Leader kiểm một User Story RallyHub theo checklist trước khi duyệt - gọi agent rh-supervisor (Opus) chấm, xuất báo cáo. Chỉ leader dùng. Dùng khi leader nói "/rh-review-story <file>", "kiểm US ...".
---

# Kiểm User Story

Đầu vào: đường dẫn file US, hoặc mã US (tìm `be_rallyhubv2/be_rallyhubv2.api/docs/stories/<mã>-*.md`).

Phải mở Claude Code ở gốc repo, để có agent `rh-supervisor`.

## Bước 1: Gọi agent

1. Thư mục báo cáo: `<gốc repo>/be_rallyhubv2/be_rallyhubv2.api/store/teamwork/reviews/<mã US>/`. `n` = số file `us-*.md` đang có + 1.
2. Gọi `rh-supervisor` với: `stage = US`, mã US, file US, worktree = gốc repo, vòng `n`, báo cáo vòng trước (nếu có), đường dẫn báo cáo `us-<n>.md`.

## Bước 2: Báo leader

In tối đa 15 dòng: dòng kết luận, số lỗi theo mức, 5 lỗi nặng nhất, mục "Cần người quyết", đường dẫn báo cáo.

PASS → nhắc: đổi `status: approved` (hoặc để `in-review` nếu muốn PR duyệt), tự commit `docs(story): add <mã US> <tên>`, tự mở PR.

## Không được

- Không sửa US. Không đổi `status`. Không `git commit`, `push`, không tạo PR.
