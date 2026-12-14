# Checklist duyệt TDD

Dùng chung cho: leader duyệt, skill `rh-tdd` tự kiểm, AI review. "Mục N" trong bảng = mục N của file TDD (theo `docs/templates/tdd.md`). Định dạng API chuẩn và ví dụ ở `docs/templates/README.md`.

**Luật chấm:** có bằng chứng (dòng trong TDD, file code, mục tài liệu) mới ghi "Đạt". Không kiểm được thì ghi "Chưa kiểm được" và tính là **Major**.

| # | Tiêu chí | Cách kiểm | Mức |
|---|---|---|---|
| TDD-01 | Front matter đủ; `story` trỏ US có `status: approved` | Đọc YAML + mở US | Blocker |
| TDD-02 | Đủ 13 mục; mục không dùng ghi "Không áp dụng" + lý do | Đếm heading | Major |
| TDD-03 | **Mọi R của US** có dòng ở mục 5 | Đối chiếu US mục 5 với TDD mục 5 | Blocker |
| TDD-04 | **Mọi AC của US** có ít nhất 1 API (mục 6.1) và ít nhất 1 test (mục 10) | Đối chiếu | Blocker |
| TDD-05 | **Mỗi API đủ 8 phần**, có **sequence diagram riêng** | Quét từng `#### <METHOD>` | Blocker |
| TDD-06 | Request/response đúng định dạng RallyHub (`docs/templates/README.md` mục 5): không bọc, ProblemDetails có `code` | Đọc JSON mẫu | Major |
| TDD-07 | Mã lỗi đúng `<Cụm>.<ĐiềuGì>`, có câu vi + en, gắn thông báo `M` của US | Mục 8 | Major |
| TDD-08 | Mỗi mã lỗi mới có ít nhất 1 test | Mục 8 với mục 10 | Major |
| TDD-09 | Quyền rõ cho từng API; API không cần đăng nhập ghi lý do | Mục 6.1 | Blocker |
| TDD-10 | Ràng buộc ghi rõ database chặn hay handler kiểm; không giả định database chặn hộ | Mục 3.2 + mở configuration thật | Major |
| TDD-11 | Có migration thì ghi tên dự kiến; `touches_db` của US khớp | Mục 3.3 | Major |
| TDD-12 | Đồng thời: thao tác lặp và 2 người cùng lúc có cách chặn (khóa theo ADR-007, unique, idempotency) | Mục 9 với US mục 9 | Major |
| TDD-13 | Tuân thủ `AGENTS.md` (handler không `SaveChanges`, endpoint chỉ `ISender`, tiền `long`, giờ `TimeProvider`…) và ADR | Đọc mục 2, 6 | Blocker |
| TDD-14 | File tạo/sửa đúng chỗ theo `CONTRIBUTING.md`, tên type phẳng (`XCommand`…) | Mục 2.1 | Major |
| TDD-15 | Test Plan: mỗi dòng có Given/When/Then cụ thể, kết quả kiểm được (status, code, dữ liệu) | Mục 10 | Major |
| TDD-16 | Test Plan có ca biên: rỗng, trùng, không có quyền, không tồn tại, đồng thời | Mục 10 | Major |
| TDD-17 | **Không có `[Cần xác nhận]`** còn mở | Tìm chuỗi | Blocker |
| TDD-18 | Không thêm nghiệp vụ ngoài US | So với US mục 5, 10 | Blocker |
| TDD-19 | Đoạn sequence khớp mục "Xử lý" (cùng thứ tự, cùng nhánh lỗi) | So từng API | Minor |

**Kết luận:** `PASS` khi **0 Blocker, 0 Major**.
**Mức:** `Blocker` (không duyệt được), `Major` (phải sửa trước khi duyệt), `Minor` (nên sửa), `Nit` (tùy).
