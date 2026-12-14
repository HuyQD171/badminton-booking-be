---
name: rh-test
description: Leader test tính năng một nhánh/PR theo docs/checklists/test-feature.md - chạy test theo Test Plan, sinh file .http theo từng AC, gọi API thật trên máy, đề xuất tick QC. Gọi agent rh-tester. Chỉ leader dùng. Dùng khi leader nói "/rh-test US-... <nhánh>", "test tính năng ...".
---

# Test tính năng một nhánh

Đầu vào: mã US và tên nhánh trên remote. Cần Docker đang chạy (`docker info` thoát 0); không có thì hỏi leader: bật Docker rồi chạy tiếp / chỉ chạy unit test (TF-01 integration và TF-03 ghi "Chưa kiểm được").

Phải mở Claude Code ở gốc repo, để có agent `rh-tester`.

## Luật

- KHÔNG `git commit`, `push`, `merge`, không tạo hay merge PR, không bình luận lên GitHub.
- Không `docker compose down`. Không tắt tiến trình nào ngoài app do agent bật.
- Cổng 5029 dùng chung: trước khi chạy, `curl -s -o /dev/null -w "%{http_code}" http://localhost:5029/api/v1/auth/me` mà có trả lời → đang có app khác chạy → hỏi leader tắt trước.

## Bước 1: Worktree

Dùng `.claude/skills/rh-review-code/SKILL.md` bước 1 (tạo mới hoặc dùng lại worktree đã review). Mã TDD lấy từ `story` ngược lại: `TDD-<CỤM>-<NNN>` cùng số với US.

## Bước 2: Gọi agent

1. Thư mục báo cáo: `<gốc repo>/be_rallyhubv2/be_rallyhubv2.api/store/teamwork/reviews/<mã US>/`. `n` = số file `test-*.md` đang có + 1.
2. Gọi `rh-tester` với: worktree `WT`, mã US, mã TDD, đường dẫn báo cáo `test-<n>.md`, gọi API thật: có, **tick QC: không** (worktree chỉ đọc; ghi danh sách mục đạt vào báo cáo thay cho tick).
3. Agent viết file `.http` trong worktree → copy sang thư mục báo cáo (`<mã US>.http`), vì worktree này không commit.

## Bước 3: Báo leader

In tối đa 15 dòng: dòng kết luận, số AC đạt / tổng, Test Plan ID nào chạy 0 test, lỗi 500 (nếu có), đường dẫn báo cáo, đường dẫn file `.http`.

Nhắc: file `.http` cần vào PR (`be_rallyhubv2/be_rallyhubv2.api/http/<mã US>.http`) và cột QC trong US cần tick theo báo cáo: leader hoặc member thêm vào nhánh.

Rồi hỏi bằng menu: **Giữ worktree** / **Xóa worktree** (`git worktree remove "$WT"`).
