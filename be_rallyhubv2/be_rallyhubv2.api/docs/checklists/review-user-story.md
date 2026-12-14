# Checklist duyệt User Story

Dùng chung cho: leader tự duyệt, skill `rh-story` tự kiểm, AI review. "Mục N" trong bảng = mục N của file US (theo `docs/templates/user-story.md`).

**Luật chấm:** có bằng chứng (dòng trong US, mục tài liệu) mới ghi "Đạt". Không kiểm được thì ghi "Chưa kiểm được" và tính là **Major**.

| # | Tiêu chí | Cách kiểm | Mức nếu sai |
|---|---|---|---|
| US-01 | Front matter đủ trường, `id` đúng định dạng, `cluster` thuộc 9 cụm | Đọc khối YAML | Blocker |
| US-02 | Mỗi vai trò liên quan có ít nhất 1 user story | So vai trò trong quy tắc/AC với mục 1 | Major |
| US-03 | Có ít nhất 2 ví dụ bằng số thật | Đếm dòng mục 2 | Major |
| US-04 | Mỗi quy tắc có mã duy nhất và 1 ví dụ hoặc ghi chú cụ thể | Quét mục 5 | Major |
| US-05 | Không có từ mơ hồ không đo được ("nhanh", "ổn định", "hợp lý", "v.v.") | Tìm từ trong toàn file | Major |
| US-06 | Không có tên bảng, tên class, JSON | Tìm `snake_case`, `PascalCase` kiểu code, dấu `{` | Minor |
| US-07 | Mỗi AC kiểm được bằng một thao tác cụ thể và có kết quả nhìn thấy | Đọc từng AC | Blocker |
| US-08 | Mỗi quy tắc `R` được ít nhất 1 AC nhắc tới | Đối chiếu cột "Quy tắc" ở mục 8 | Major |
| US-09 | Mỗi thông báo `M` gắn với 1 trường hợp lỗi cụ thể | Đọc mục 6 | Major |
| US-10 | Trạng thái (nếu có) có đủ đường chuyển, không có trạng thái "chết" | Đọc mục 4 | Major |
| US-11 | Có trường hợp: thao tác lặp (bấm 2 lần), đồng thời (2 người cùng lúc), dữ liệu đã xóa/tắt | Đọc mục 9 | Major |
| US-12 | Có mục Ngoài phạm vi | Mục 10 không rỗng | Minor |
| US-13 | **Mục Cần chốt rỗng** | Bảng mục 11 không có dòng | Blocker |
| US-14 | Không mâu thuẫn với ADR, `docs/database/overview.md` (mô hình tiền, cụm, quy ước) | Đối chiếu ADR liên quan | Blocker |
| US-15 | `depends_on` và `touches_db` hợp lý với nội dung | Đọc quy tắc: có thêm dữ liệu mới không | Minor |
| US-16 | Đọc lên một lần là hiểu: không câu dài quá 2 dòng, ưu tiên bảng | Đọc lướt | Nit |

**Mức:** `Blocker` (không duyệt được), `Major` (phải sửa trước khi duyệt), `Minor` (nên sửa), `Nit` (tùy).
**Kết luận:** chỉ `PASS` khi **0 Blocker và 0 Major**.
