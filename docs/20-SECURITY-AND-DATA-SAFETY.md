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

## Mô hình đe dọa theo luồng cụ thể

### Luồng xóa là ranh giới ưu tiên cao nhất

Tác nhân rủi ro không chỉ là kẻ tấn công: UI stale, caller quên lọc, quyền thay đổi và partial success đều có thể làm mất dữ liệu hoặc báo cáo sai. Ranh giới xóa đề xuất phải tự kiểm policy ngay trước khi gọi hệ thống, không dựa vào việc một màn khác từng kiểm.

Ba điều kiện độc lập cần có: người dùng đã xác nhận đúng tập; ảnh không thuộc tập phải giữ; OS thực sự trả ID đã xóa. Một dialog trả `true` chỉ chứng minh bước xác nhận ứng dụng, không thay điều kiện thứ ba. Mọi đường dọn cần dùng cùng chính sách, gồm thư viện, chi tiết và tác vụ hàng loạt nếu có.

**Kịch bản sự cố:** người dùng bảo vệ B ở thư viện, mở nhóm và bấm giữ A/dọn phần còn lại. Nếu chi tiết gửi B vào service không kiểm bảo vệ, ý định giữ B bị bỏ qua. Phòng ngừa đề xuất là kiểm policy tại ranh giới xóa; hồi quy cần gọi cả UI lẫn service bằng ảnh giả.

### Luồng chẩn đoán/xuất file

`xuatDump()` ghi `dump.json` vào external app directory trên Android khi lấy được, fallback Documents; iOS dùng Documents. Nội dung gồm tên file nếu có, thời gian, cờ screenshot, embedding, visual và gợi ý nhóm. Không đặt `reference` bằng gợi ý model để giả làm ground truth.

Tên file có thể trùng: exporter dùng `asset.title ?? id` làm khóa. Hai ảnh cùng tên từ nguồn khác nhau có nguy cơ trùng ID trong dump dùng để đánh giá; cần kiểm trước khi gán nhãn. Tên file và thời điểm còn có thể tiết lộ thông tin cá nhân, dù không xuất pixels.

Biện pháp đề xuất: dùng ID giả duy nhất khi chia sẻ dữ liệu, manifest ánh xạ được giữ riêng nếu cần, cảnh báo phạm vi dữ liệu xuất và có cách xóa báo cáo. Chưa triển khai tự động ẩn danh hoặc cơ chế retention trong phiên này.

### Luồng đọc file nội bộ

File JSON/cache có thể dang dở, sai version hoặc dữ liệu bất thường do upgrade/lỗi ghi. Chấp nhận dữ liệu theo kiểu runtime cast không thay validation schema. Đề xuất giới hạn count/dimension/độ dài trước cấp phát lớn; giữ bản dữ liệu người dùng khi migration thất bại; cache có thể tính lại nhưng album không thể tự tái tạo từ model.

## Runbook xử lý nghi ngờ xóa nhầm

1. Dừng thao tác dọn tiếp để không mở rộng ảnh hưởng.
2. Xác định phiên bản, OS, đường thao tác, lựa chọn giữ/bảo vệ và số ảnh OS xác nhận; không yêu cầu người dùng upload ảnh riêng tư để chứng minh sự cố.
3. Hướng dẫn kiểm tra thư viện và khu vực phục hồi phù hợp thiết bị cụ thể; không bảo đảm khả năng lấy lại.
4. Tái hiện bằng bộ ảnh tổng hợp và cùng đường UI; ưu tiên mock nếu lỗi có thể xảy ra sau thao tác xóa.
5. Ghi issue có mức ảnh hưởng, điều kiện phát sinh, cách tránh tạm thời và bằng chứng đã khử dữ liệu riêng tư.
6. Chỉ đóng sau khi test hồi quy xuyên UI/service/OS phù hợp đạt; rollback app không tự hoàn tác ảnh đã xóa.

Runbook là đề xuất vận hành; chưa có dịch vụ hỗ trợ, telemetry hay quy trình tự thu thập sự cố được triển khai.
