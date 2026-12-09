# 29 — Chiến lược kiểm thử, hiệu năng và nghiệm thu

## Mục đích và phạm vi

Xác định bằng chứng cần có trước khi hoàn thành tính năng hoặc phát hành. Chưa có kết quả chạy mới của analyze/test/build trong phiên tài liệu này.

## Kiểm tra tự động hiện có

| Bộ kiểm tra | Source / lệnh | Giá trị và giới hạn |
| --- | --- | --- |
| Lint/phân tích | `flutter analyze` | Kiểm lỗi tĩnh; không chứng minh native chạy đúng |
| Gom nhóm | `test/grouping_test.dart` | Nối chuỗi, chống nối lan, screenshot, hash, Vision và báo cáo trên dữ liệu tạo sẵn |
| Widget/điều hướng | `test/ui_layout_test.dart`, `test/navigation_test.dart` | Một số tiêu đề, bố cục, theme; chưa bao phủ toàn luồng xóa |
| Đánh giá ngoài thiết bị | `dart run tool/eval_grouping.dart dump.json` | Đo luật trên đặc trưng trích sẵn; không đo lỗi thumbnail/model/permission |

Không chạy file `.bak` như test chính. Nội dung test với content hash có sẵn không chứng minh scanner đã tính hash.

## Ma trận nghiệm thu đề xuất

| AC | Tình huống | Kết quả bắt buộc | FR |
| --- | --- | --- | --- |
| AC-01 | Từ chối quyền, sau đó mở cài đặt | Không crash; hướng dẫn rõ; không quét ngoài quyền | FR-01 |
| AC-02 | Limited rồi thay đổi tập được cấp | Số liệu chỉ theo tập cho phép; kết quả cũ được xử lý | FR-01, FR-07 |
| AC-03 | 0, 1, 2.000, 2.001 ảnh | Không vòng lặp vô hạn; vượt giới hạn có thông báo; không nhận là quét đủ | FR-02 |
| AC-04 | Ảnh hỏng/không đọc được, thiếu model | Phân biệt lỗi từng ảnh với lỗi toàn phiên; không báo đủ sai | FR-02 |
| AC-05 | Pause/resume/hủy, ra nền rồi quay lại | Trạng thái nhất quán; giải phóng model; không xóa ảnh | FR-03 |
| AC-06 | Bảo vệ thủ công và ảnh favorite | Giữ đúng ảnh trên mọi đường dọn; kiểm tùy chọn favorite | FR-05 |
| AC-07 | Hủy xóa, hệ thống trả rỗng/một phần | Chỉ cập nhật ID xác nhận đã xóa; giữ các ID còn lại | FR-06 |
| AC-08 | Mở lại sau khi ảnh bị xóa ngoài app | Không crash; không coi snapshot là thư viện hiện tại | FR-07 |
| AC-09 | Thêm ảnh vào album hai lần | Kết quả theo nghiệp vụ thêm tích lũy sau khi chốt | FR-08 |
| AC-10 | Sáng/tối, màn nhỏ, chữ lớn | Đọc và bấm được nút chính, back và hủy | FR-09 |

## Chất lượng gom nhóm

Dùng tập ảnh tổng hợp cho tính đúng đắn và tập thực tế đã được phép sử dụng cho chất lượng. Tách tập chọn ngưỡng và tập đánh giá cuối. Ghi model, kích thước đầu vào, cache version, cấu hình, OS, thiết bị và commit khi đo.

Với nhãn nhóm tham chiếu: TP là cặp cùng nhóm thật và được gom; FP là cặp gom sai; FN là cặp cùng nhóm thật bị bỏ sót. Precision = TP/(TP+FP), recall = TP/(TP+FN); báo rõ mẫu số bằng 0 thay vì tự nhận 100%. Báo thêm nhóm lan sai, ảnh màn hình, ảnh xoay và khác biệt nền tảng. Chưa có ngưỡng pass chính thức; task PROD-01 phải chốt trước khi nghiệm thu.

Bộ 24 ảnh trong `test-data` có kỳ vọng 6 nhóm trùng byte, 12 bản sao thừa. Đây là ground truth của bộ thử, không bảo đảm nhánh quét hiện tại đạt được. Cần thử nhập ảnh qua hệ điều hành vì quá trình nhập có thể ảnh hưởng dữ liệu file.

## Hiệu năng và observability

Đo 100/500/2.000 ảnh trên thiết bị mục tiêu, mỗi trường hợp cold cache và warm cache. Ghi thời gian từng pha, tổng thời gian, peak RAM, dung lượng cache, số ảnh bỏ qua và trạng thái thermal nếu thu được. Không tăng giới hạn ảnh trước khi có dữ liệu về độ phức tạp và RAM.

Log debug hiện có thể chứa tên/ID ảnh và số đo. Khi thu báo cáo dùng dữ liệu thử, loại dữ liệu nhận dạng trước chia sẻ. Chưa có hệ thống crash reporting/monitoring production được xác định.

## Release gate

Nghiệm thu chỉ khi AC áp dụng đã có bằng chứng, không còn issue mất dữ liệu chưa xử lý, cấu hình signing đúng và các ngưỡng chất lượng/hiệu năng được duyệt đều đạt. Build thành công riêng lẻ chưa đủ. Liên quan: [kế hoạch](37-IMPLEMENTATION-PLAN.md), [issues](44-KNOWN-ISSUES.md), [phát hành](32-DEVELOPMENT-AND-RELEASE.md).
