# 42 — Trạng thái dự án

## Mục đích và phạm vi

Nguồn tiến độ chính của các task trong [kế hoạch](37-IMPLEMENTATION-PLAN.md). Cập nhật ngày 09/12/2026, múi giờ Asia/Ho_Chi_Minh. Chỉ phản ánh bằng chứng của các phiên tài liệu trong chat này; chưa tái dựng toàn bộ lịch sử phát triển ứng dụng.

## Hiện trạng tổng thể

Có source Flutter Android/iOS và website riêng. Bản khai báo là `0.1.0+1`; chưa xác nhận phát hành hoặc production-ready. Bộ tài liệu nền tảng đã được soạn, nhưng MVP, ngưỡng chất lượng/hiệu năng và nền tảng ưu tiên chưa được người phụ trách chốt. Chưa triển khai thay đổi code ứng dụng trong các phiên tài liệu này.

## Bảng task

| ID | Trạng thái | Bằng chứng / bước tiếp theo |
| --- | --- | --- |
| DOC-01 | COMPLETED | README, 3 file quản trị và 14 file docs; kiểm tra liên kết, heading và diff theo nhật ký dưới |
| RES-01 | TODO | Chưa đọc/đánh giá Immich; cần nghiên cứu riêng và ghi nguồn |
| PROD-01 | TODO | Chờ chốt câu hỏi trong overview và yêu cầu; chưa có phê duyệt MVP |
| ARCH-01 | TODO | Đã có bản mô tả ban đầu; còn cần caller/implementation/test matrix và xác minh hash/native |
| QA-01 | TODO | Chưa chạy baseline hoặc đánh giá độc lập trên thiết bị |
| SAFE-01 | TODO | Kiểm caller xóa và bảo vệ thủ công; cần yêu cầu triển khai trước sửa code |
| DATA-01 | TODO | Xác nhận hành vi thêm album, tái hiện và sửa khi được giao |
| DATA-02 | TODO | Kiểm snapshot cũ/cache invalidation và dữ liệu hỏng |
| UX-01 | TODO | Chốt phạm vi màn và trạng thái lỗi/partial trước triển khai |
| PERF-01 | TODO | Phụ thuộc baseline và mục tiêu hiệu năng |
| REL-01 | TODO | Cần xử lý signing Android, CI và release gate |
| OPS-01 | TODO | Lập quy trình theo phạm vi phát hành được chốt |

Trạng thái hợp lệ: `TODO`, `IN_PROGRESS`, `IN_REVIEW`, `BLOCKED`, `COMPLETED`. Chưa dùng BLOCKED cho các task chỉ đang chờ đến lượt hoặc chưa được giao triển khai.

## Nhật ký phiên 09/12/2026

### Hoàn thành

- Đối chiếu master prompt với repository; thay README mẫu bằng tài liệu riêng của Cleanify.
- Soạn hướng dẫn agent, đóng góp, changelog và các tài liệu được liệt kê trong [index](00-DOCUMENTATION-INDEX.md).
- Truy vết cấu hình gom mặc định và override iOS, dữ liệu cục bộ, snapshot và một số native method.
- Ghi các vấn đề cần kiểm: hash trong scanner, bảo vệ ở service xóa, thêm album, cache/snapshot, native handler và debug signing.
- Đồng bộ README để không còn mô tả bộ docs vừa tạo là chưa tồn tại.

### File thay đổi

`README.md`, `AGENTS.md`, `CONTRIBUTING.md`, `CHANGELOG.md` và toàn bộ 14 file `.md` trong `docs/` được index. Không thay code ứng dụng hoặc cấu hình build.

### Kiểm tra

- Script Python kiểm đích liên kết tương đối của bộ Markdown quản trị/docs: không có đích file bị thiếu.
- Kiểm tiêu đề, cặp code fence và anchor nội bộ README bằng script: đạt.
- `git diff --check`: đạt cho thay đổi được Git theo dõi; script kiểm trailing whitespace cho các file tài liệu mới: đạt.
- Chưa chạy `flutter analyze`, `flutter test`, build, evaluator hoặc kiểm thiết bị vì phiên này chỉ thay đổi tài liệu. Không có kết quả ứng dụng pass mới.

### Công việc tiếp theo

Ưu tiên PROD-01 và RES-01 để chốt phạm vi, sau đó ARCH-01 và QA-01. Các task sửa code chỉ bắt đầu khi người dùng giao triển khai. Các phát hiện P0/P1 trong [known issues](44-KNOWN-ISSUES.md) cần được xác minh trước phát hành; không có issue nào được đóng chỉ nhờ đã viết tài liệu.

### Quyết định mới

ADR-001 và ADR-004 áp dụng cho cách tổ chức/diễn giải tài liệu; ADR-002 ghi nhận code đã tồn tại; ADR-003 vẫn là đề xuất kiến trúc. Xem [Decision Log](43-DECISION-LOG.md).
