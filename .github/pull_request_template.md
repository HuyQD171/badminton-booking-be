## Spec

<!-- PR tính năng: bắt buộc. PR chỉ sửa hạ tầng, CI, tài liệu chung: ghi "Không áp dụng". -->

- US: `US-<CỤM>-<NNN>` · TDD: `TDD-<CỤM>-<NNN>` (phải `approved`)
- Kết quả tự kiểm theo `be_rallyhubv2/be_rallyhubv2.api/docs/checklists/review-code.md`: <dòng Kết luận và các lỗi còn lại>

## Làm gì và vì sao

<!-- 1-3 câu. Link issue/task nếu có. -->

## Cách kiểm tra

<!-- Các bước hoặc test chứng minh nó chạy đúng. -->

## Checklist

- [ ] Có test cho phần mới (handler và endpoint)
- [ ] Mã lỗi mới có đủ tiếng Việt và tiếng Anh
- [ ] Endpoint mới đã gắn quyền (hoặc cố ý để công khai)
- [ ] Sửa entity thì đã tạo migration
- [ ] Thêm, bỏ hoặc đổi nghĩa bảng, cụm, khái niệm nghiệp vụ thì đã cập nhật `docs/database/overview.md` (chỉ đổi cột thì không cần)
- [ ] Cấu hình mới đã thêm vào `appsettings.Example.json`
- [ ] Không có mật khẩu, khóa hay dữ liệu thật trong code