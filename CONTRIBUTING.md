# Quy trình đóng góp

## Mục đích và phạm vi

Hướng dẫn thay đổi Flutter, native host và tài liệu Cleanify. Đọc [README](README.md) và [kiến trúc](docs/10-SYSTEM-ARCHITECTURE.md) trước khi sửa.

## Chuẩn bị thay đổi

- Đối chiếu task trong [kế hoạch](docs/37-IMPLEMENTATION-PLAN.md); ghi rõ mục tiêu và acceptance criteria.
- Nhánh mới dùng tiền tố `codex/` khi không có yêu cầu khác. Không commit file build hoặc thay đổi không thuộc task.
- Với yêu cầu chưa chốt, ghi đề xuất và ảnh hưởng trong tài liệu thay vì tự đưa vào ứng dụng.

## Coding standards và lỗi

Dùng định dạng Dart chuẩn, tên và cách chia module nhất quán với khu vực đang sửa. Widget tập trung hiển thị và tương tác; luật gom nhóm phải có khả năng kiểm thử bằng dữ liệu thuần. Native bridge phải kiểm tra kiểu đầu vào và trả kết quả/lỗi có ý nghĩa.

Phân biệt lỗi ngăn toàn bộ quét (quyền, model không tải được) với lỗi từng ảnh/lô. Lỗi cache có thể phục hồi bằng quét lại; không diễn giải kết quả một phần thành đã quét đủ. Khi xử lý lỗi xóa, chỉ loại khỏi giao diện ID mà hệ thống xác nhận đã xóa. Không thêm `catch` rỗng cho lỗi nghiệp vụ; các fallback hiện có cần được đánh giá theo từng task.

## Kiểm tra và review

```bash
flutter analyze
flutter test
```

Thay thuật toán: thêm trường hợp hồi quy và đo ghép sai/bỏ sót trên tập độc lập. Thay native hoặc quyền: thử thiết bị thật trên nền tảng bị ảnh hưởng. Thay UI: kiểm tra sáng/tối, cỡ chữ và điều hướng. Thay tài liệu: kiểm liên kết tương đối và `git diff --check`; không cần chạy toàn bộ test ứng dụng nếu code không đổi.

PR mô tả vấn đề, kết quả thay đổi, bằng chứng kiểm tra và rủi ro còn lại. Không ghi “pass” cho lệnh chưa chạy; mặc định tạo draft PR nếu được yêu cầu mở PR. Cập nhật [changelog](CHANGELOG.md), [trạng thái](docs/42-PROJECT-STATUS.md) và [decision log](docs/43-DECISION-LOG.md) theo nội dung thay đổi.

## Definition of Done

Phạm vi được đáp ứng, acceptance criteria có bằng chứng, không có thay đổi ngoài ý muốn, tài liệu khớp code và các kiểm tra chưa thể chạy được ghi rõ. Việc merge, ký hoặc phát hành thực hiện theo yêu cầu cụ thể của người phụ trách.
