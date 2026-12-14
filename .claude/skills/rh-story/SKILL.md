---
name: rh-story
description: Viết User Story (US) RallyHub từ yêu cầu thô theo template, đưa mọi điểm chưa rõ vào "Cần chốt", hỏi leader rồi tự kiểm. Chỉ leader dùng. Dùng khi người dùng nói "viết US", "viết user story", "/rh-story ...".
---

# Viết User Story cho RallyHub

Đầu vào: yêu cầu thô (văn bản), có thể kèm đường dẫn file ghi chú.

`docs/` dưới đây là `be_rallyhubv2/be_rallyhubv2.api/docs/`.

## Bước 1: Đọc context

1. `AGENTS.md`.
2. `docs/templates/README.md`, `docs/templates/user-story.md`, `docs/checklists/review-user-story.md`.
3. `docs/database/overview.md`: cụm nghiệp vụ, từ điển nghiệp vụ, mô hình tiền, phần đã làm và chưa làm.
4. ADR trong `docs/decisions/` nếu yêu cầu đụng tới tiền, thời gian, đặt sân, đăng nhập.
5. Các US đã có trong `docs/stories/` cùng cụm, để không trùng và để biết `depends_on`.

## Bước 2: Chọn mã

1. Xác định `<CỤM>` (9 cụm trong `docs/templates/README.md` mục 3). Không chắc → hỏi người dùng bằng menu.
2. `<NNN>` = số lớn nhất của cụm trong `docs/stories/` + 1 (chưa có thì `001`).
3. File: `docs/stories/US-<CỤM>-<NNN>-<slug>.md`, `<slug>` tiếng Việt không dấu, gạch nối.

## Bước 3: Viết nháp

1. Copy template, điền front matter: `status: draft`, `updated` = hôm nay, `touches_db` theo việc có thêm hoặc đổi dữ liệu không.
2. Điền đủ 12 mục. Mỗi quy tắc `R` có 1 ví dụ bằng số. Mỗi `AC` là một thao tác cụ thể với kết quả nhìn thấy, cột "Quy tắc" trỏ tới `R`.
3. Mục 9: luôn xét bấm 2 lần, 2 người cùng lúc, dữ liệu đã xóa hoặc đã tắt.
4. Không viết tên bảng, tên class, JSON.
5. Mọi điểm yêu cầu thô không nói rõ → thêm 1 dòng vào mục 11 "Cần chốt" kèm 2–3 gợi ý trả lời. **Không tự quyết nghiệp vụ.**

## Bước 4: Hỏi leader

1. Mục 11 có dòng → hỏi bằng menu (AskUserQuestion), tối đa 4 câu một lần, mỗi câu dùng gợi ý làm lựa chọn.
2. Câu trả lời → chuyển dòng sang mục 12 "Đã chốt" (ghi ngày), sửa quy tắc, AC liên quan.
3. Lặp tới khi mục 11 rỗng, hoặc leader bảo dừng (giữ `status: draft`).

## Bước 5: Tự kiểm

1. Chấm từng tiêu chí trong `docs/checklists/review-user-story.md`, có bằng chứng cho mỗi "Đạt".
2. In bảng: tiêu chí | Đạt / Không đạt / Không áp dụng | ghi chú.
3. Còn Blocker hoặc Major → sửa rồi chấm lại.
4. Có `bash scripts/check-docs.sh` thì chạy, phải thoát 0.
5. Đạt hết và mục 11 rỗng → đổi `status: in-review`. Không tự đổi sang `approved`: leader đổi.

## Kết thúc

In: đường dẫn file, số `R` / `AC` / `M`, các tiêu chí Minor còn lại, gợi ý commit `docs(story): add US-<CỤM>-<NNN> <tên>`.

## Không được

- Không viết TDD, không viết code.
- Không `git commit`, `git push`, không tạo PR. Leader tự làm.
