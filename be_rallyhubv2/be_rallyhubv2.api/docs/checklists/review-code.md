# Checklist review code

Dùng cho: leader review PR (`/rh-review-code`), agent review ở workflow tự động, member tự kiểm trước khi mở PR (`/rh-self-check code`). Mức lỗi và định dạng báo cáo: `README.md` cùng thư mục.

"TDD" = tài liệu thiết kế đã duyệt của US (`docs/tdd/`). Đường dẫn `application/`, `domain/`, `infrastructure/`, `api/` nằm trong `be_rallyhubv2/be_rallyhubv2.<tên project>/`.

## 1. Lệnh bắt buộc chạy trước khi chấm

Chạy ở gốc repo (hoặc gốc worktree đang review). Ghi kết quả vào bảng "Lệnh đã chạy" của báo cáo.

| # | Lệnh | Đạt khi |
|---|---|---|
| 1 | `git diff --stat origin/develop...HEAD` | Biết phạm vi thay đổi |
| 2 | `dotnet build be_rallyhubv2/be_rallyhubv2.sln -c Release` | 0 error |
| 3 | `dotnet test be_rallyhubv2/be_rallyhubv2.tests.unit` | 0 failed (có cả test kiến trúc) |
| 4 | `dotnet test be_rallyhubv2/be_rallyhubv2.tests.integration` (cần Docker đang chạy) | 0 failed |
| 5 | `dotnet format whitespace be_rallyhubv2/be_rallyhubv2.sln --verify-no-changes` | Thoát 0 |
| 6 | `dotnet tool restore` rồi `dotnet ef migrations has-pending-model-changes --project be_rallyhubv2/be_rallyhubv2.infrastructure --startup-project be_rallyhubv2/be_rallyhubv2.api` | Không có thay đổi model chưa tạo migration |
| 7 | Tìm `Trait("Spec", "<TDD-ID>/T` trong 2 thư mục test, so với mục 10 (Test Plan) của TDD | Đủ mọi ID |

Lệnh 4 không chạy được (không có Docker): ghi "Chưa kiểm được" (= Major), không ghi "Đạt".

## 2. Tiêu chí

| # | Nhóm | Tiêu chí | Cách kiểm | Mức |
|---|---|---|---|---|
| CR-01 | Khớp TDD | Mọi API trong TDD có trong code, đúng method, URL, quyền | So TDD mục 6.1 với `api/endpoints/*Endpoints.cs` | Blocker |
| CR-02 | Khớp TDD | Request, response, status đúng TDD | So từng API | Blocker |
| CR-03 | Khớp TDD | Mã lỗi đúng tên, đúng loại (HTTP), có ở cả 2 `.resx`, có trong `AllCodes()` | `<Cụm>Errors.cs` + `application/common/ErrorMessages*.resx` + `tests.unit/abstractions/ErrorMessagesTests.cs` | Major |
| CR-04 | Khớp TDD | Không có API, nghiệp vụ, trường nào ngoài TDD | Đọc diff | Major |
| CR-05 | Khớp TDD | File tạo/sửa đúng TDD mục 2.1; khác thì có lý do | Lệnh 1 | Minor |
| CR-06 | Nghiệp vụ | Mỗi quy tắc R làm đúng chỗ TDD mục 5 (validator / handler / database) | Đọc code từng R | Blocker |
| CR-07 | Nghiệp vụ | Nhánh lỗi và giá trị biên: null, rỗng, 0, max, đã xóa mềm, múi giờ | Đọc handler + test | Major |
| CR-08 | Nghiệp vụ | Trạng thái chỉ chuyển theo đúng state diagram | So TDD mục 4 | Major |
| CR-09 | Kiến trúc | Test kiến trúc xanh; không phụ thuộc sai tầng | Lệnh 3 | Blocker |
| CR-10 | Kiến trúc | Handler không `SaveChanges`; endpoint chỉ dùng `ISender`; lỗi nghiệp vụ trả `Result.Failure` | Tìm trong diff | Blocker |
| CR-11 | Kiến trúc | Interface database ở `domain/repositories/`; dịch vụ ngoài ở `application/common/Ports.cs` | Đọc diff | Major |
| CR-12 | Quy ước | Tên type phẳng; 1 use case 1 file; namespace theo thư mục | Đọc diff | Major |
| CR-13 | Quy ước | Tiền `long` + `.VndAmount()`; giờ qua `TimeProvider`; `DateTimeOffset` UTC; đọc dùng `AsNoTracking()`; phân trang có `OrderBy` | Tìm trong diff | Major |
| CR-14 | Quy ước | Format sạch | Lệnh 5 | Major |
| CR-15 | Bảo mật | Quyền đúng TDD; **kiểm quyền trên tài nguyên** (chủ sân chỉ đụng cơ sở của mình, staff chỉ cơ sở được giao) | Đọc handler | Blocker |
| CR-16 | Bảo mật | Response không lộ dữ liệu người khác; log không chứa mật khẩu, token, dữ liệu cá nhân | Đọc DTO + log | Blocker |
| CR-17 | Bảo mật | Không tin số từ client (giá, tiền, quyền); server tự tính lại | Đọc handler | Blocker |
| CR-18 | Bảo mật | Không có secret trong code, config, test | Tìm chuỗi giống khóa, mật khẩu, connection string | Blocker |
| CR-19 | Dữ liệu | Sửa entity thì có migration; không sửa migration đã merge | Lệnh 6 + diff thư mục `infrastructure/persistence/Migrations/` | Blocker |
| CR-20 | Dữ liệu | Ràng buộc đúng TDD mục 3.2; không nới, không xóa constraint | Đọc configuration + migration | Blocker |
| CR-21 | Dữ liệu | Không N+1; truy vấn danh sách có index phù hợp | Đọc repository | Minor |
| CR-22 | Đồng thời | Khóa / unique / idempotency đúng TDD mục 9; nhiều dòng khóa theo thứ tự `Id` (ADR-007) | Đọc handler + repository | Blocker nếu đụng tiền hoặc đặt sân, còn lại Major |
| CR-23 | Test | Mỗi dòng Test Plan có ít nhất 1 test gắn `[Trait("Spec", "<TDD-ID>/Txx")]` | Lệnh 7 | Blocker |
| CR-24 | Test | Test kiểm kết quả thật (status, `code`, dữ liệu trong database), không assert cho có | Đọc test | Major |
| CR-25 | Test | Test khớp Given/When/Then trong TDD, không bị "chỉnh cho khớp code" | So từng test với Test Plan | Major |
| CR-26 | Test | Toàn bộ test xanh | Lệnh 3, 4 | Blocker |
| CR-27 | Chất lượng | Không code chết, không TODO bỏ lửng; comment chỉ giải thích "vì sao" | Đọc diff | Minor |
| CR-28 | Chất lượng | Không sửa ngoài phạm vi (refactor tiện tay, đổi file không liên quan) | Lệnh 1 | Major |

**Kết luận:** `PASS` khi **0 Blocker, 0 Major**.
