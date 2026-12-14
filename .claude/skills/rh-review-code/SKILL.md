---
name: rh-review-code
description: Leader review code một nhánh/PR của member theo checklist RallyHub - tạo worktree chỉ đọc, gọi agent rh-code-reviewer (Opus) chạy build/test thật, xuất báo cáo. Chỉ leader dùng. Dùng khi leader nói "/rh-review-code <nhánh>", "review PR của ...".
---

# Review code một nhánh

Đầu vào: tên nhánh trên remote (vd `feature/us-favorite-001`), có thể kèm mã TDD.

Phải mở Claude Code ở gốc repo (`git rev-parse --show-toplevel`), để có agent `rh-code-reviewer`.

## Luật

- KHÔNG `git commit`, `push`, `merge`, `rebase`, `reset`, không tạo hay merge PR, không bình luận lên GitHub. Leader tự dán kết quả.
- Không bao giờ đổi nhánh hay sửa file trong thư mục làm việc chính của leader.

## Bước 1: Worktree chỉ đọc (dùng chung cho /rh-review-tdd, /rh-test)

1. `git fetch origin`. Nhánh không có trên `origin` → DỪNG, báo leader.
2. `REPO=$(git rev-parse --show-toplevel)`, `WT="$REPO/../badminton-review/<nhánh, thay / bằng ->"`.
3. Chưa có `$WT`: `git worktree add "$WT" origin/<nhánh> --detach`.
   Đã có: `git -C "$WT" status --short` phải rỗng (bỏ qua file `appsettings*.json`); rỗng thì `git -C "$WT" checkout --detach origin/<nhánh>`, không rỗng thì hỏi leader.
4. Copy `be_rallyhubv2/be_rallyhubv2.api/appsettings.json` (bị gitignore) từ `$REPO` sang `$WT`, nếu có thì copy cả `appsettings.Development.json`. Không in nội dung file.
5. `dotnet tool restore` trong `$WT`.

## Bước 2: Xác định TDD

1. Leader đưa mã TDD → dùng.
2. Không có: tìm trong `git -C "$WT" diff --name-only origin/develop...HEAD` file `docs/tdd/TDD-*.md`, hoặc `Trait("Spec", "TDD-...` trong diff, hoặc tên nhánh `feature/us-<cụm>-<nnn>`.
3. Vẫn không có → hỏi leader. Leader trả lời "không có TDD" → review không có phần Khớp TDD (CR-01…05 ghi "Không áp dụng: không có TDD") và đánh **Major** "PR tính năng không có TDD đã duyệt".

## Bước 3: Gọi agent

1. Thư mục báo cáo: `$REPO/be_rallyhubv2/be_rallyhubv2.api/store/teamwork/reviews/<mã TDD hoặc tên nhánh>/`. Số vòng `n` = số file `code-*.md` đang có + 1.
2. Gọi agent `rh-code-reviewer` với: worktree `$WT`, mã TDD, nhánh so sánh `origin/develop`, đường dẫn báo cáo `code-<n>.md`, vòng `n`, báo cáo vòng trước (nếu có).

## Bước 4: Báo leader

In tối đa 15 dòng: dòng kết luận, số lỗi theo mức, 5 lỗi nặng nhất, mục "Cần người quyết" (nếu có), đường dẫn báo cáo, đường dẫn worktree.

Rồi hỏi bằng menu: **Giữ worktree** (để chạy /rh-test) / **Xóa worktree** (`git worktree remove "$WT"`).
