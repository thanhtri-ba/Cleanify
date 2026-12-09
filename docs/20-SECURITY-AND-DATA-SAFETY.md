# 20 — Bảo mật và an toàn dữ liệu

## Mục đích và phạm vi

Phân tích rủi ro từ quyền thư viện ảnh, lưu cục bộ và thao tác xóa. Đây là checklist kỹ thuật cho sản phẩm, chưa phải chính sách quyền riêng tư pháp lý hoặc báo cáo kiểm toán.

## Tài sản và ranh giới tin cậy

Ảnh gốc nằm ở thư viện hệ điều hành. Ứng dụng giữ asset ID, embedding, feature print, album, phiên quét và log/dump có thể nhạy cảm. Embedding không nên được xem là dữ liệu vô hại chỉ vì không phải ảnh đầy đủ. Các ranh giới gồm người dùng → UI xác nhận → dịch vụ xóa → API hệ điều hành; Dart → native bridge; file cục bộ → bộ đọc dữ liệu.

| Rủi ro | Kiểm soát hiện có / cần xác minh |
| --- | --- |
| Người dùng cấp selected photos | Có cờ limited; cần test số liệu và thông điệp theo tập được cấp |
| Xóa nhầm ảnh yêu thích | Có lọc ở service, phụ thuộc tùy chọn; thử cả bật/tắt |
| Bỏ qua bảo vệ thủ công | Cần kiểm toàn bộ caller và enforce tại tầng xóa nếu được duyệt sửa |
| Snapshot cũ trỏ ảnh mất quyền | Cần revalidate trước hành động; không dùng snapshot như quyền truy cập hiện tại |
| Lộ dữ liệu qua dump/log | Có công cụ xuất đặc trưng và chẩn đoán; chỉ dùng ảnh thử, duyệt nội dung trước chia sẻ |
| Ký release Android không đúng | Cấu hình hiện dùng debug key; cần signing riêng trước phát hành |
| File cache/JSON hỏng | Có fallback một số nơi; cần test giới hạn dữ liệu và phục hồi |

## Authentication và authorization

Chưa có tài khoản/server để đặc tả JWT, session server hoặc RBAC. Quyền thực tế là quyền truy cập thư viện do hệ điều hành cấp và lựa chọn/xác nhận trong ứng dụng. Không thêm vai trò Admin/User giả định chỉ để đủ bộ tài liệu.

Android manifest có quyền ảnh theo phiên bản, gồm `READ_MEDIA_VISUAL_USER_SELECTED`. iOS cần đối chiếu mô tả quyền trong `Info.plist` và thử trên thiết bị. Từ chối hoặc thu hồi quyền phải dẫn đến hướng dẫn rõ, không tự mở rộng phạm vi ảnh.

## Xóa và phục hồi

Chỉ gửi ID người dùng đã đồng ý xóa sau khi áp dụng bảo vệ. Hủy xác nhận không được gọi API xóa; kết quả API rỗng không được thông báo đã dọn thành công. Số byte ước lượng không bảo đảm dung lượng hệ thống tăng ngay vì thư mục ảnh đã xóa gần đây hoặc cơ chế lưu trữ của hệ điều hành.

Ứng dụng chưa cung cấp backup ảnh gốc. Cache, album và snapshot không phục hồi ảnh bị xóa. Khi xử lý sự cố: dừng dọn tiếp, lưu thông tin không nhạy cảm về phiên bản/OS/thao tác, hướng dẫn kiểm tra nơi phục hồi ảnh của hệ điều hành theo thiết bị cụ thể. Không hứa thời hạn giữ ảnh hoặc chắc chắn phục hồi.

## Trước phát hành — đề xuất

Kiểm kê kết nối mạng và dữ liệu SDK thực tế trước khi công bố cam kết offline; kiểm quyền, signing, nội dung xuất/chia sẻ và dữ liệu còn lại sau xóa cache/gỡ app. Chưa thấy cơ chế mã hóa riêng cho file ứng dụng trong phần code đọc; không tuyên bố đã có mã hóa cấp ứng dụng.

Liên quan: [thiết kế dữ liệu](13-DATA-DESIGN.md), [chất lượng](29-QUALITY-AND-ACCEPTANCE.md), [phát hành](32-DEVELOPMENT-AND-RELEASE.md).
