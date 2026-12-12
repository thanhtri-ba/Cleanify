# Bộ sơ đồ Chương 3 — Cleanify

Ảnh nền trắng, PNG 300 DPI và SVG; không gắn số hình, tiêu đề hoặc ghi chú đầu/cuối bên trong ảnh. Đặt chú thích bằng Word ở ngoài ảnh. Bộ hình diễn giải tài liệu dự án, không chứng nhận các chức năng đã vượt kiểm thử.

| Ảnh | Vị trí đề xuất | Chú thích bên dưới ảnh |
| --- | --- | --- |
| hinh-3-1-use-case | 3.3.1 | Hình 3.1. Biểu đồ ca sử dụng tổng thể của Cleanify. |
| hinh-3-2-quy-trinh-quet | 3.3.2 | Hình 3.2. Sơ đồ tổng quan luồng phân tích ảnh. |
| hinh-3-3-sequence | 3.3.3 | Hình 3.3. Biểu đồ tuần tự luồng phân tích chính. |
| hinh-3-4-kien-truc | 3.4.1 | Hình 3.4. Kiến trúc tổng thể ứng dụng Cleanify. |
| hinh-3-5-class | 3.3.4 | Hình 3.5. Các lớp chính và quan hệ được giản lược. |
| hinh-3-6-du-lieu | 3.5.5 | Hình 3.6. Quan hệ tham chiếu giữa dữ liệu cục bộ và ảnh nguồn. |
| hinh-3-7-xoa-anh | 3.2.8 | Hình 3.7. Quy trình thiết kế xác nhận và cập nhật sau xóa ảnh. |

Số hình chỉ là gợi ý; đánh lại theo thứ tự xuất hiện thực tế trong báo cáo.

Nguồn chú thích đề xuất: Nhóm thực hiện xây dựng từ tài liệu và mã nguồn Cleanify.

## Phạm vi diễn giải

- Hình 3.1 là tập ca sử dụng ở mức tổng thể; các đường kết nối thể hiện sự tham gia của tác nhân.
- Hình 3.2 giản lược luồng chính, chưa biểu diễn toàn bộ vòng lặp, pause/resume/hủy và nhánh ảnh lỗi. Đọc cùng đặc tả 3.2; không dùng như biểu đồ hoạt động đầy đủ.
- Hình 3.3 thể hiện lời gọi ở mức trách nhiệm; tiền xử lý được ghép cùng suy luận để gọn. Tập ảnh thiếu cache mới đi qua nhánh đọc và suy luận; không biểu diễn tất cả lời gọi và vòng lặp.
- Hình 3.4 là kiến trúc khái quát theo trách nhiệm, không phải đồ thị import hoặc luồng dữ liệu đầy đủ. ScanService phối hợp dữ liệu cục bộ và tích hợp nền tảng; kho album/thiết lập có đường nạp riêng.
- Hình 3.5 là lớp rút gọn, chỉ chọn một số thuộc tính và phương thức. Bội số tối thiểu hai thành viên là ràng buộc nhóm kết quả hợp lệ, không phải giới hạn của constructor. Dấu hỏi biểu diễn trường có thể thiếu.
- Hình 3.6 biểu diễn quan hệ ID và hai hệ quả vòng đời. Các hộp dưới là tình huống/đặc tính, không phải bảng cơ sở dữ liệu hoặc bước tự động được thực hiện.
- Hình 3.7 mô tả hợp đồng thiết kế cần đáp ứng. Việc lọc bảo vệ và đồng bộ thành công một phần còn có vấn đề đã ghi ở docs/44-KNOWN-ISSUES.md; ảnh không khẳng định code hiện tại thực hiện đầy đủ hợp đồng.

Đối chiếu: docs/04-REQUIREMENTS.md, docs/10-SYSTEM-ARCHITECTURE.md, docs/13-DATA-DESIGN.md, docs/18-GROUPING-RULES.md, docs/21-UI-UX.md và các thành phần lib/core/scanner/scan_service.dart, lib/core/grouping.dart, lib/core/feature_cache.dart.
