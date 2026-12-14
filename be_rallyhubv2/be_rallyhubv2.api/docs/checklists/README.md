# Khung chung cho mọi lần review

Mọi checklist trong thư mục này, mọi skill review và agent kiểm duyệt dùng **cùng mức lỗi** và **cùng định dạng báo cáo**. Đọc báo cáo nào cũng quen.

| Checklist | Dùng ở bước |
|---|---|
| `review-user-story.md` | Duyệt US |
| `review-tdd.md` | Duyệt TDD |
| `review-code.md` | Review code (và member tự kiểm trước khi mở PR) |
| `test-feature.md` | Test tính năng: gọi API thật theo từng AC |

## 1. Mức lỗi

| Mức | Nghĩa | Ví dụ |
|---|---|---|
| **Blocker** | Sai nghiệp vụ, sai bảo mật, mất dữ liệu, trái luật cứng `AGENTS.md`. Không được qua | Endpoint thiếu quyền; handler gọi `SaveChanges`; AC không có test |
| **Major** | Sai quy ước hoặc thiếu sót sẽ gây lỗi về sau. Phải sửa trước khi qua | Thiếu câu lỗi tiếng Anh; phân trang không `OrderBy` |
| **Minor** | Nên sửa, không chặn | Tên biến khó hiểu |
| **Nit** | Tùy | Thứ tự `using` |

**PASS** khi **0 Blocker và 0 Major**. Còn lại là **FAIL**.

## 2. Định dạng báo cáo

```markdown
**Kết luận: PASS | FAIL** (Blocker: x · Major: y · Minor: z · Nit: w)

# Review <US | TDD | CODE | TEST> — <ID> — vòng <n>

Người kiểm: <agent / leader / member tự kiểm> · Ngày: <yyyy-mm-dd HH:mm>

## Lệnh đã chạy
| Lệnh | Kết quả |
| --- | --- |
| `dotnet test ...` | 128 passed, 0 failed |

## Checklist
| Mục | Kết quả | Bằng chứng |
| --- | --- | --- |
| CR-01 | Đạt | `FavoriteEndpoints.cs:18` |
| CR-02 | Không đạt | Xem phát hiện #1 |
| CR-21 | Không áp dụng | Không có truy vấn danh sách |

## Phát hiện
| # | Mức | Mục | Vị trí | Vấn đề | Đề xuất sửa |
| --- | --- | --- | --- | --- | --- |
| 1 | Blocker | CR-02 | `AddFavorite.cs:40` | Trả 200, TDD ghi 201 | Đổi theo TDD hoặc sửa TDD (cần leader) |

## Cần người quyết
- <Chỗ AI không tự quyết được: mâu thuẫn US/TDD, đánh đổi thiết kế>

## Vòng trước
<Vòng ≥ 2: từng lỗi vòng trước → đã sửa / chưa sửa>
```

Dòng đầu tiên luôn là dòng **Kết luận**, để người và máy đọc 1 dòng là biết kết quả.

## 3. Luật cho người chấm (người hay AI)

1. **Có bằng chứng mới được ghi "Đạt"**: dòng code (`file:dòng`), output lệnh, mục tài liệu. Không kiểm được thì ghi "Chưa kiểm được" và tính là **Major**.
2. Không đổi tiêu chí giữa các vòng.
3. Người chấm **không tự sửa** bài. Sửa là việc của người làm.
4. Chỗ cần quyết định nghiệp vụ hoặc đánh đổi thiết kế: ghi vào "Cần người quyết", không tự quyết.

## 4. Báo cáo để ở đâu

| Ai | Để ở đâu |
|---|---|
| Member tự kiểm (soát theo checklist) | Dán vào mô tả PR |
| Leader review (`/rh-review-*`, `/rh-test`) | Máy leader: `be_rallyhubv2/be_rallyhubv2.api/store/teamwork/reviews/<ID>/` (không lên git). Leader tự dán phần "Phát hiện" lên PR |
| Workflow tự động (`/rh-flow`) | Máy leader: `be_rallyhubv2/be_rallyhubv2.api/store/teamwork/runs/<US-ID>/` |
