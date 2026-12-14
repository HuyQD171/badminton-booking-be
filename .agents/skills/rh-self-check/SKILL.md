---
name: rh-self-check
description: Tự kiểm việc của chính mình (TDD hoặc code) theo checklist RallyHub trước khi mở PR, xuất báo cáo để dán vào mô tả PR. Dùng khi người dùng nói "/rh-self-check tdd", "/rh-self-check code", "tự kiểm trước khi mở PR".
---

# Tự kiểm trước khi mở PR

Đầu vào: `tdd` hoặc `code`, và mã TDD (vd `TDD-FAVORITE-001`). Thiếu mã thì tìm TDD theo tên nhánh hoặc hỏi người dùng.

`docs/` dưới đây là `be_rallyhubv2/be_rallyhubv2.api/docs/`.

## Bước 1: Đọc

1. `docs/checklists/README.md` (mức lỗi, định dạng báo cáo, luật chấm).
2. Checklist: `tdd` → `docs/checklists/review-tdd.md`; `code` → `docs/checklists/review-code.md`.
3. TDD và US liên quan.

## Bước 2: Chạy lệnh

- `tdd`: `bash scripts/check-docs.sh`.
- `code`: đủ 7 lệnh ở mục 1 của `review-code.md`. Không có Docker → ghi "Chưa kiểm được" cho lệnh 4.

## Bước 3: Chấm

1. Chấm từng mục của checklist: Đạt / Không đạt / Không áp dụng, kèm bằng chứng (`file:dòng`, output lệnh).
2. **Không có bằng chứng thì không ghi "Đạt".** Đây là tự kiểm, người duyệt sẽ kiểm lại; ghi sai làm mất thời gian của cả hai.
3. `code`: đọc diff `git diff origin/develop...HEAD` và `git diff` (thay đổi chưa commit).

## Bước 4: Xuất báo cáo

1. In báo cáo đúng định dạng `docs/checklists/README.md` mục 2, ghi "Người kiểm: <tên> tự kiểm".
2. Còn Blocker/Major → liệt kê cách sửa, khuyên người dùng sửa trước khi mở PR.
3. PASS → nhắc người dùng dán báo cáo vào mô tả PR (mục "Spec" của PR template).

## Không được

- Không tự sửa code hay tài liệu trong lúc chấm. Người dùng muốn sửa thì làm sau khi xem báo cáo.
- Không `git commit`, `git push`, không tạo PR.
