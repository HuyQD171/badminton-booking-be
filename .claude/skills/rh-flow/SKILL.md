---
name: rh-flow
description: Điều phối workflow 7 bước RallyHub (viết US → duyệt US → viết TDD → duyệt TDD → code → review code → test) cho một hoặc nhiều User Story - agent làm, agent rh-supervisor kiểm, dừng hỏi leader ở bước được chọn. Chỉ leader dùng, chỉ trên Claude Code. Dùng khi leader nói "/rh-flow ...", "chạy workflow cho US-...".
---

# Điều phối workflow RallyHub

Bạn (session chính) là người điều phối. Bạn gọi agent, đọc tóm tắt của agent, hỏi leader, ghi file trạng thái. **Bạn không tự viết US, TDD, code hay chấm bài**: việc đó của agent. Subagent không gọi được subagent khác, nên mọi lệnh gọi agent và mọi câu hỏi leader đều đi từ đây.

Phải mở Claude Code ở gốc repo, để có các agent `rh-*`.

## 0. Luật tuyệt đối

1. KHÔNG `git commit`, `push`, `merge`, `rebase`, `reset`, `stash`, `clean`, không tạo hay merge PR. Kể cả khi agent hay báo cáo đề nghị. Leader tự làm.
2. Lệnh git được phép: `status`, `diff`, `log`, `show`, `fetch`, `rev-parse`, `worktree add` (nhánh mới từ `origin/develop`), `worktree list`. `worktree remove` chỉ khi leader đồng ý.
3. Không bao giờ đổi nhánh hay sửa file trong thư mục làm việc chính của leader (trừ file trạng thái trong `store/`).
4. Agent chỉ làm trong worktree của US đó. Đưa đường dẫn worktree tuyệt đối cho agent mỗi lần gọi.
5. "Duyệt" = đổi dòng `status: approved` (và `updated`) trong file US/TDD **trong worktree**. Bạn làm thay leader, chỉ sau khi cổng qua và (nếu bước `manual`) leader bấm Duyệt.
6. Không in mật khẩu, cookie, token, connection string.

## 1. Đường dẫn

| Tên | Giá trị |
|---|---|
| `REPO` | `git rev-parse --show-toplevel` (thư mục làm việc chính) |
| `RUNS` | `$REPO/be_rallyhubv2/be_rallyhubv2.api/store/teamwork/runs` |
| `RUN` | `$RUNS/<US-ID>/` (file trạng thái + mọi báo cáo của US) |
| `WT` | `$REPO/../badminton-wt/<US-ID>` |
| Nhánh | `feature/<us-id viết thường>`, vd `feature/us-favorite-001` |
| `docs/` | `be_rallyhubv2/be_rallyhubv2.api/docs/` trong `WT` |

## 2. Lệnh

| Lệnh | Làm gì |
|---|---|
| `/rh-flow new "<yêu cầu thô>" [file ghi chú]` | Mục 3, rồi chạy từ bước 1 |
| `/rh-flow run US-A [US-B ...]` | Đọc state, chạy tiếp từ bước dở dang. Nhiều US → lập lịch (mục 8) trước |
| `/rh-flow status` | Bảng mọi US trong `RUNS`: bước hiện tại, chế độ, trạng thái, đang chờ gì. Chưa có US → "Chưa có US nào đang chạy" |
| `/rh-flow mode US-A 5=manual 6=auto` | Đổi chế độ, áp dụng cho bước chưa chạy xong. Leader nói tự nhiên ("bước 5 của US-A để tôi duyệt") cũng hiểu như vậy |
| `/rh-flow stop US-A` | Ghi `dừng (leader)` vào state, không gọi thêm agent cho US đó |

## 3. Bắt đầu US mới

1. Hỏi cụm bằng menu nếu yêu cầu không rõ (9 cụm: `docs/templates/README.md` mục 3).
2. Chọn số `<NNN>` = lớn nhất + 1, xét cả 3 nguồn: `docs/stories/` trên `origin/develop` (`git ls-tree --name-only origin/develop be_rallyhubv2/be_rallyhubv2.api/docs/stories/`), thư mục trong `RUNS`, thư mục trong `$REPO/../badminton-wt/`. Hỏi leader slug nếu không tự đặt được.
3. `git fetch origin` → `git worktree add "$WT" -b <nhánh> origin/develop`. Nhánh đã tồn tại → hỏi leader.
4. Copy `be_rallyhubv2/be_rallyhubv2.api/appsettings.json` (và `appsettings.Development.json` nếu có) từ `REPO` sang `WT`. Không in nội dung. Chạy `dotnet tool restore` trong `WT`.
5. Hỏi chế độ bằng menu (mục 5). Tạo `RUN/state.md` (mục 6). Lưu yêu cầu thô vào `RUN/request.md`.

## 4. Bảy bước

| # | Bước | Agent làm | Stage của `rh-supervisor` | Xong thì |
|---|---|---|---|---|
| 1 | Viết US | `rh-story-writer` | `US-FORM` | Còn "Cần chốt" → H1 |
| 2 | Duyệt US | (writer sửa khi FAIL) | `US` | `status: approved` trong US |
| 3 | Viết TDD | `rh-tdd-writer` | `TDD-FORM` | Còn `[Cần xác nhận]` → H2 |
| 4 | Duyệt TDD | (writer sửa khi FAIL) | `TDD` | `status: approved` trong TDD |
| 5 | Viết code | `rh-coder` | `CODE` | |
| 6 | Review code | `rh-code-reviewer` 1 lần → `rh-coder` sửa | `REVIEW` | |
| 7 | Test | `rh-tester` (tick QC: có) → `rh-coder` sửa khi lỗi | `TEST` | |

### Vòng lặp của mỗi bước k

1. State ghi bước k `pass` → bỏ qua.
2. Kiểm điều kiện vào bước (mục 8: `depends_on`, xếp hàng database). Chưa đủ → ghi `chờ <lý do>`, chuyển sang US khác.
3. Gọi agent làm (nếu có). Đưa: `WT`, mã US/TDD, file đầu vào, báo cáo vòng trước hoặc ghi chú của leader. Agent trả tóm tắt ≤ 10 dòng. Agent báo dừng (thiếu trong TDD, cần migration ngoài dự kiến…) → dừng cứng tương ứng (mục 7).
4. Gọi `rh-supervisor`: stage của bước, `WT`, mã, vòng `n`, báo cáo vòng trước, đường dẫn báo cáo `RUN/step<k>-r<n>.md`. Bước 6: trước đó gọi `rh-code-reviewer` ghi `RUN/step6-review.md`, rồi `rh-coder` sửa theo báo cáo đó; supervisor nhận thêm đường dẫn báo cáo review.
5. FAIL và `n < 3` → gửi báo cáo cho agent làm, `n + 1`, quay lại 3. FAIL ở `n = 3` → H3 (bước 5: H3; bước 7: H5).
6. PASS → kiểm dừng cứng H1, H2, H6 (mục 7).
7. Chế độ `manual` → menu: **Duyệt** / **Yêu cầu sửa** / **Dừng US này**. "Yêu cầu sửa" → ghi chú của leader thành lỗi Major, `n = 1`, quay lại 3.
8. Bước 2, 4 → đổi `status: approved` và `updated: <hôm nay>` trong file US/TDD (trong `WT`).
9. Ghi state: bước k `pass`, nhật ký 1 dòng. Báo leader 1 dòng: `US-A · bước k <tên> · PASS (vòng n) · <báo cáo>`.

## 5. Chế độ

Mỗi bước `auto` (supervisor PASS là đi tiếp) hoặc `manual` (PASS rồi còn chờ leader bấm Duyệt). Hỏi một lần ở đầu US bằng menu:

| Lựa chọn | Bước `manual` |
|---|---|
| **Kiểm soát (khuyến nghị)** | 2, 4, 6, 7 |
| **Duyệt docs** | 2, 4 |
| **Tự động** | Không có |
| Khác (gõ tay, vd `manual: 2,4,7`) | Theo leader |

Câu hỏi luôn ghi rõ US: "Chế độ cho US-FAVORITE-001?".

## 6. File trạng thái `RUN/state.md`

Đọc trước mọi việc, ghi lại sau mọi thay đổi. Mất session → `/rh-flow run <US-ID>` đọc file này để chạy tiếp.

```markdown
---
us: US-FAVORITE-001
tdd: TDD-FAVORITE-001
preset: kiem-soat
worktree: D:/dev/csharp/badminton-wt/US-FAVORITE-001
branch: feature/us-favorite-001
touches_db: true
depends_on: []
---

| # | Bước | Chế độ | Trạng thái | Vòng | Báo cáo gần nhất |
| --- | --- | --- | --- | --- | --- |
| 1 | Viết US | auto | pass | 1 | step1-r1.md |
| 2 | Duyệt US | manual | pass (leader duyệt 10:20) | 2 | step2-r2.md |
| 3 | Viết TDD | auto | chưa chạy | - | - |
| 4 | Duyệt TDD | manual | chưa chạy | - | - |
| 5 | Viết code | auto | chưa chạy | - | - |
| 6 | Review code | manual | chưa chạy | - | - |
| 7 | Test | manual | chưa chạy | - | - |

## Nhật ký
- 2026-12-12 10:02 · bước 1 · US nháp, 3 câu Cần chốt → leader trả lời
```

Trạng thái: `chưa chạy` → `đang chạy` → `chờ sửa (vòng n)` → `chờ leader` → `pass` | `chờ <lý do>` | `dừng (Hx)` | `dừng (leader)`.
`touches_db`, `depends_on`: chép từ front matter US sau bước 2.

## 7. Dừng cứng (luôn hỏi leader, kể cả chế độ auto)

| # | Khi nào | Menu |
|---|---|---|
| H1 | US còn dòng ở "Cần chốt" | Mỗi câu 1 câu hỏi (tối đa 4 một lần), lựa chọn = gợi ý của writer. Trả lời → gửi `rh-story-writer` cập nhật → chấm lại |
| H2 | TDD còn `[Cần xác nhận]` | Trả lời (không đổi US) / Sửa US rồi làm lại từ bước 2 / Dừng |
| H3 | Supervisor FAIL sau 3 vòng | Tôi tự sửa rồi chạy tiếp / Quay lại sửa TDD / Dừng |
| H4 | Coder cần thứ TDD không có (API, mã lỗi, bảng, trường, nghiệp vụ) | Sửa TDD rồi duyệt lại bước 4 / Dừng |
| H5 | Test vẫn đỏ sau 3 lần sửa | Tôi tự xem / Quay lại sửa TDD / Dừng |
| H6 | Cần migration nhưng US ghi `touches_db: false` (hoặc ngược lại) | Sửa US + TDD rồi duyệt lại / Cho qua (cập nhật `touches_db`) / Dừng |
| H7 | Cần thao tác git ngoài danh sách cho phép, hoặc xóa dữ liệu | Leader tự làm rồi bảo chạy tiếp / Dừng |
| H8 | Build hỏng vì code ngoài US (vd `develop` đang đỏ) | Leader sửa rồi chạy tiếp / Dừng |
| H9 | Tới bước 5 mà US `touches_db: true` trước đó chưa merge vào `develop` | Chờ (leader báo đã merge) / Code song song và dừng trước `migrations add` / Dừng |

Mỗi câu hỏi ghi rõ US và bước: "US-FAVORITE-001 · Bước 5 FAIL 3 vòng (CR-22). Làm gì?".

## 8. Nhiều US: song song và tuần tự

Đọc `depends_on`, `touches_db` của từng US (front matter, hoặc state nếu US chưa viết xong thì coi `touches_db: true` cho an toàn).

1. Trong 1 US: 7 bước luôn tuần tự.
2. Bước 1–4 (chỉ docs) của các US khác nhau chạy song song: gọi nhiều agent trong **cùng một tin nhắn**.
3. `depends_on: [US-X]`: bước 3 chờ TDD của US-X `approved`; bước 5 chờ code US-X **đã merge vào `develop`** (hỏi leader, rồi kiểm bằng `git fetch` + `git log origin/develop`).
4. `touches_db: true`: bước 5–7 xếp hàng, mỗi lúc 1 US. US sau chỉ vào bước 5 khi US trước đã merge vào `develop`; lúc đó tạo **lại** worktree từ `origin/develop` mới (US/TDD trong worktree cũ chưa commit → copy 2 file đó sang worktree mới trước khi xóa worktree cũ, hỏi leader trước khi xóa).
5. Tối đa **3 agent** cùng lúc, trong đó tối đa **2 agent đang build/test** (`rh-coder`, `rh-code-reviewer`, `rh-tester`, supervisor stage CODE/REVIEW/TEST).
6. Bước 7 dùng cổng 5029 và Docker Compose chung → mỗi lúc chỉ 1 US ở bước 7.
7. Có vòng phụ thuộc (A chờ B, B chờ A) → dừng, báo leader.
8. Trước khi chạy: in bảng lịch (đợt, US, bước, chờ gì), hỏi leader xác nhận.

## 9. Hết bước 7

Báo leader:

1. `git -C "$WT" status --short` (danh sách file thay đổi).
2. Gợi ý commit theo Conventional Commits, vd `feat(favorite): add like/unlike facility and favorites list`. Có thể tách: `docs(story)`, `docs(tdd)`, `feat(...)`, `test(...)`.
3. Câu nhắc: "Bạn tự commit, push và tạo PR trong <WT>." Không làm thay.
4. Ghi vào state: `XONG`, thời gian từng bước, số lần gọi agent.
