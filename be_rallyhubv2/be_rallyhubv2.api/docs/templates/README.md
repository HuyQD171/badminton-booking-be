# Hướng dẫn viết User Story (US) và TDD

Mỗi tính năng đi qua 2 tài liệu. **US** trả lời *làm gì, vì sao, đúng là thế nào*. **TDD** trả lời *làm thế nào, API ra sao, test những gì*. Code và test chỉ được viết **theo TDD đã duyệt**.

> "TDD" trong repo này là **Technical Design Document** (tài liệu thiết kế kỹ thuật), không phải test-driven development.

```
Yêu cầu thô ──▶ US-<CỤM>-<NNN>.md ── duyệt ──▶ approved
                    │
                    ▼
                TDD-<CỤM>-<NNN>.md ── duyệt ──▶ approved   (có Test Plan: test được duyệt ngay trên docs)
                    │
                    ▼
                Code + test theo TDD ──▶ review code ──▶ test ──▶ merge
```

| File | Dùng để |
|---|---|
| `docs/templates/user-story.md` | Khung US. Copy sang `docs/stories/` |
| `docs/templates/tdd.md` | Khung TDD. Copy sang `docs/tdd/` |
| `docs/checklists/review-user-story.md` | Tiêu chí duyệt US |
| `docs/checklists/review-tdd.md` | Tiêu chí duyệt TDD |

---

## 1. Vai trò từng tài liệu

| | User Story (US) | TDD |
|---|---|---|
| Trả lời | **Làm gì, cho ai, vì sao, thế nào là đúng** | **Làm thế nào**: API, dữ liệu, luồng xử lý, lỗi, test |
| Ngôn ngữ | Nghiệp vụ, người không code đọc được | Kỹ thuật, theo quy ước RallyHub |
| Ai viết | Leader (AI nháp được, leader chốt) | Member, hoặc leader khi task khó |
| Ai duyệt | Leader | Leader (AI review sơ loại trước) |
| Đơn vị đo "đúng" | Quy tắc `R…` và tiêu chí nghiệm thu `AC-…` | Mỗi `AC` và mỗi `R` trỏ được tới API và test trong TDD |
| Không chứa | Tên bảng, tên class, JSON | Quyết định nghiệp vụ mới (phải quay lại US) |

**Luật quan trọng nhất:** TDD **không được tự thêm nghiệp vụ**. Viết TDD mà thấy US thiếu hoặc mâu thuẫn: ghi `[Cần xác nhận]` vào mục 12 của TDD và **dừng**. Leader sửa US trước, TDD mới đi tiếp.

## 2. Chuỗi truy vết

Mọi thứ có mã, để người và máy đối chiếu được:

```
US-FAVORITE-001
 ├─ R1, R2, ...          quy tắc nghiệp vụ
 ├─ AC-01, AC-02, ...    tiêu chí nghiệm thu
 └─ M1, M2, ...          thông báo người dùng thấy
        │
        ▼
TDD-FAVORITE-001
 ├─ API: POST /api/v1/favorites        (thực hiện R1, R2; trả M1)
 ├─ Error code: Favorite.AlreadyExists (ứng với M1)
 └─ Test Plan: T01 (AC-01), T02 (AC-02, R2), ...
        │
        ▼
Test trong code: [Trait("Spec", "TDD-FAVORITE-001/T01")]
```

Chạy riêng test của một TDD: `dotnet test be_rallyhubv2/be_rallyhubv2.tests.unit --filter "Spec~TDD-FAVORITE-001"`.

## 3. Tên file và mã

| Loại | Đường dẫn | Ví dụ |
|---|---|---|
| US | `docs/stories/US-<CỤM>-<NNN>-<slug>.md` | `docs/stories/US-FAVORITE-001-thich-co-so.md` |
| TDD | `docs/tdd/TDD-<CỤM>-<NNN>-<slug>.md` | `docs/tdd/TDD-FAVORITE-001-thich-co-so.md` |

- `<CỤM>` viết HOA, theo 9 cụm trong `docs/database/overview.md` mục 4: `IDENTITY`, `FACILITY` (Setup sân), `BOOKING`, `CAMPAIGN`, `PAYMENT` (Giao dịch, hoa hồng), `FEEDBACK`, `REPORT`, `FAVORITE`, `PLATFORM`.
- `<NNN>`: số tăng dần trong cụm, 3 chữ số. **TDD dùng đúng số của US** nó thực hiện. Một US có một TDD.
- `<slug>`: tiếng Việt không dấu, gạch nối, ngắn.
- `docs/` = `be_rallyhubv2/be_rallyhubv2.api/docs/`.

## 4. Front matter, trạng thái, duyệt

### 4.1 Front matter

Mỗi US và TDD bắt đầu bằng khối YAML. Script CI (`scripts/check-docs.sh`) đọc khối này.

US:

```yaml
---
id: US-FAVORITE-001
title: Thích và bỏ thích cơ sở
cluster: FAVORITE
status: draft            # draft | in-review | approved | superseded
author: <github username>
depends_on: []           # vd [US-FACILITY-002]: US phải xong trước
touches_db: true         # có sửa entity/configuration/migration không
updated: 2026-12-12
---
```

TDD:

```yaml
---
id: TDD-FAVORITE-001
story: US-FAVORITE-001
status: draft            # draft | in-review | approved | superseded
author: <github username>
reviewer: <github username>
version: 1
updated: 2026-12-12
---
```

### 4.2 Trạng thái

| Trạng thái | Nghĩa | Ai đổi sang |
|---|---|---|
| `draft` | Đang viết | Người viết |
| `in-review` | Đã xong, tự kiểm đạt, chờ duyệt | Người viết |
| `approved` | Đã duyệt, được dùng cho bước sau | **Chỉ leader** |
| `superseded` | Bị thay bằng bản khác (ghi thêm `superseded_by:`) | Leader |

### 4.3 Duyệt ghi nhận thế nào

| | Member làm task | Leader làm trên máy, có tự động |
|---|---|---|
| Duyệt US | Leader viết US, PR lên `develop`. Merge = duyệt | Đổi `status: approved` trong file, chưa cần git |
| Duyệt TDD | Member mở PR chỉ chứa TDD (`status: in-review`). Leader review, **sửa dòng thành `status: approved`** trong PR rồi merge | Như trên |

Vì sao phải sửa dòng `status` mà không chỉ merge: AI đọc file chứ không đọc lịch sử PR. `AGENTS.md` dùng dòng này làm cổng ("không code khi TDD chưa `approved`").

### 4.4 Vòng đời

```mermaid
stateDiagram-v2
    [*] --> draft: Tạo từ template
    draft --> in_review: Người viết xong, tự kiểm theo checklist
    in_review --> draft: Duyệt không đạt (có danh sách lỗi)
    in_review --> approved: Leader duyệt
    approved --> superseded: Thay bằng bản mới
    approved --> approved: Sửa nhỏ không đổi nghĩa (tăng version, ghi Change Log)
    superseded --> [*]
```

| Sửa tài liệu đã `approved` | Làm thế nào |
|---|---|
| Lỗi chính tả, thêm ví dụ, không đổi nghĩa | Sửa trực tiếp, tăng `version`, ghi 1 dòng Change Log |
| Đổi nghiệp vụ, đổi API, đổi Test Plan | Quay về `in-review`, duyệt lại. Code đang làm phải dừng tới khi duyệt xong |
| Bỏ hẳn, làm lại | Tạo số mới, bản cũ thành `superseded` |

## 5. Định dạng API thật của RallyHub

Viết request, response, lỗi trong TDD **đúng như code đang trả**. Nguồn: `api/endpoints/ApiEndpoint.cs`, `api/setup/ErrorHandling.cs`, `application/common/Pagination.cs`.

| Trường hợp | Code tạo ra | Hình dạng |
|---|---|---|
| Thành công có dữ liệu | `ApiEndpoint.ToResponse<T>` → `Results.Ok(value)` | 200, object trả thẳng, **không** bọc `isSuccess`/`value` |
| Thành công không dữ liệu | `ApiEndpoint.ToResponse` → `Results.NoContent()` | 204, không body |
| Lỗi nghiệp vụ | `ApiProblem.FromError` | `title`, `status`, `detail` (đã dịch), `code`, `traceId` |
| Lỗi validate | `ApiProblem.Validation` | Như trên, `code = "Validation.Failed"`, thêm `errors: [{ field, code, message }]` |
| Mã lỗi → HTTP | `ApiProblem.StatusOf` | Validation 422, NotFound 404, Conflict 409, Unauthorized 401, Forbidden 403, còn lại 400 |
| Phân trang | `PagedResult<T>` | `items`, `page`, `pageSize`, `totalCount`, `totalPages`, `hasPreviousPage`, `hasNextPage`. Mặc định 10, tối đa 100 |
| Route | `ApiEndpoint.MapApiGroup` | `/api/v1/<route>` |

Lỗi nghiệp vụ:

```json
{
  "title": "Not Found",
  "status": 404,
  "detail": "<câu trong ErrorMessages.vi.resx>",
  "code": "Platform.ConfigNotFound",
  "traceId": "<id>"
}
```

Lỗi validate:

```json
{
  "title": "Unprocessable Entity",
  "status": 422,
  "detail": "<câu của Validation.Failed>",
  "code": "Validation.Failed",
  "traceId": "<id>",
  "errors": [
    { "field": "value", "code": "Platform.ValueRequired", "message": "<câu đã dịch>" }
  ]
}
```

Đổi `ErrorHandling.cs` hay `ApiEndpoint.cs` thì sửa mục này trong cùng PR.

## 6. Ví dụ một mục API đã điền đủ 8 phần

Lấy `PUT /api/v1/platform-configs/{key}` vì code đã có (`PlatformEndpoints.cs`, `UpdatePlatformConfig.cs`). Mỗi API trong TDD phải có đủ: mục đích, quyền, request, validation, xử lý, response, lỗi, **sequence diagram**.

````markdown
#### PUT /api/v1/platform-configs/{key}

**Mục đích:** Admin đổi giá trị một cấu hình nền tảng. **AC:** AC-03. **Quy tắc:** R2, R3.

**Quyền:** `.RequirePermission(PermissionCodes.SystemConfigManage)` (đặt ở group).

**Request**

| Vị trí | Trường | Kiểu | Bắt buộc | Mô tả |
| --- | --- | --- | --- | --- |
| path | `key` | string | Có | Vd `payment_hold_minutes` |
| body | `value` | int | Có | Nằm trong khoảng của `PlatformConfigRules.Ranges` |

```json
{ "value": 20 }
```

**Validation**

| Trường | Luật | Mã lỗi |
| --- | --- | --- |
| `value` | Bắt buộc | `Platform.ValueRequired` |

**Xử lý**

1. Key không có trong `PlatformConfigRules.Ranges` → `Platform.ConfigNotFound`.
2. `value` ngoài khoảng → `Platform.ValueOutOfRange`.
3. Lấy dòng config `PLATFORM` theo key; không có → `Platform.ConfigNotFound`.
4. Ghi giá trị mới. Transaction behavior lưu khi `Result` thành công.

**Response 204**: không body.

**Lỗi**

| HTTP | `code` | Khi nào |
| --- | --- | --- |
| 401 | (mặc định) | Chưa đăng nhập |
| 403 | (mặc định) | Không có `SystemConfigManage` |
| 404 | `Platform.ConfigNotFound` | Key lạ hoặc chưa seed |
| 422 | `Validation.Failed` / `Platform.ValueOutOfRange` | Thiếu `value` / ngoài khoảng |

**Sequence**

```mermaid
sequenceDiagram
    actor A as Admin
    participant E as PlatformEndpoints
    participant P as Pipeline
    participant H as UpdatePlatformConfigHandler
    participant R as IConfigRepository
    participant DB as PostgreSQL
    A->>E: PUT /api/v1/platform-configs/payment_hold_minutes {value: 20}
    E->>E: Cookie + quyền SystemConfigManage (thiếu → 401/403)
    E->>P: Send(UpdatePlatformConfigCommand)
    P->>P: Validate value (thiếu → 422)
    P->>H: Handle
    H->>H: Key có trong Ranges? value trong khoảng?
    alt key lạ / ngoài khoảng
        H-->>E: Failure(ConfigNotFound / ValueOutOfRange)
        E-->>A: 404 / 422 ProblemDetails
    else hợp lệ
        H->>R: Lấy config PLATFORM theo key
        R->>DB: SELECT configs WHERE scope = 'PLATFORM' AND key = ...
        H->>H: Gán value mới
        P->>DB: SaveChanges + COMMIT
        E-->>A: 204
    end
```
````

## 7. Nguyên tắc viết

### 7.1 US

| Nguyên tắc | Vì sao |
|---|---|
| Mỗi quy tắc có **mã** (`R1`, `R2`…) và **một ví dụ bằng số** | Ví dụ bằng số là chỗ dễ hiểu sai nhất nếu thiếu. Mã để TDD và test trỏ tới |
| Ngôn ngữ người dùng, **không** tên bảng, tên class | Leader, member, FE, tester cùng đọc |
| Mỗi AC **kiểm được bằng một thao tác cụ thể**, có kết quả nhìn thấy | AC mơ hồ ("chạy ổn định") thì không viết được test |
| Cột **Dev / QC** ở quy tắc, thông báo, AC | Dev tick khi code xong. QC tick ở bước Test |
| Mục **Cần chốt** phải **rỗng** trước khi duyệt | Còn câu hỏi mở mà duyệt thì member sẽ tự đoán |
| Có mục **Ngoài phạm vi** | Chặn làm thêm thứ không ai yêu cầu |
| Ưu tiên **bảng** và **ví dụ** hơn văn xuôi | Dễ đọc, dễ đối chiếu |

### 7.2 TDD

| Nguyên tắc | Vì sao |
|---|---|
| **Mỗi API đủ 8 phần**, có **sequence diagram riêng** (API đơn giản dùng sequence ngắn) | Không API nào được thiếu |
| Response và lỗi **đúng định dạng mục 5** | Mẫu từ project khác (`isSuccess`, `messageCode`) không đúng code này |
| Mã lỗi `<Cụm>.<ĐiềuGì>`, có **câu tiếng Việt và tiếng Anh** | Để thêm đúng vào 2 file `.resx` (ADR-008) |
| Ghi rõ luật nào **database chặn**, luật nào **handler kiểm** | `docs/database/overview.md` mục 3: chỗ dễ nhầm nhất |
| Có **Test Plan**: mỗi AC, mỗi quy tắc, mỗi mã lỗi mới có ít nhất 1 test | Leader duyệt test trên docs trước khi code |
| Mục không áp dụng thì **ghi "Không áp dụng" + lý do**, không xóa mục | Xóa thì không biết là quên hay cố ý |
| Không đổi nghiệp vụ so với US | Thiếu thì hỏi, không tự quyết |
| Dẫn đúng file code sẽ tạo/sửa theo `CONTRIBUTING.md` mục 2 | Member và AI biết làm ở đâu, reviewer biết kiểm ở đâu |
