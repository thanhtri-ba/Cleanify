# 01 — Tổng quan và tầm nhìn sản phẩm

## Mục đích và phạm vi

Đặt bối cảnh cho Cleanify, giới hạn ở ứng dụng dọn ảnh đã có trong repository. Đây là bản phân tích ban đầu; các quyết định sản phẩm chưa được người dùng chốt được đánh dấu đề xuất.

## Hiện trạng xác nhận qua code

Tên hiển thị Cleanify, package `cleanify_new`, phiên bản `0.1.0+1`. Có Flutter host Android/iOS, UI tiếng Việt, quét DINOv2 trên thiết bị, nhóm ảnh, xóa qua thư viện hệ thống, album cục bộ và thiết lập giao diện. Website riêng trong `sites/cleanify-web` có README mô tả bản minh họa. Chưa thấy backend, tài khoản, đồng bộ hoặc thanh toán.

## Vấn đề và giá trị đề xuất

Người dùng có nhiều ảnh chụp liên tiếp và bản sao, khó xem lại từng ảnh. Cleanify đề xuất nhóm để người dùng so sánh và chủ động chọn ảnh dọn. Giá trị cần kiểm chứng là giảm thời gian xem lại mà vẫn bảo toàn những ảnh người dùng muốn giữ. Số lượng ảnh đề xuất dọn không tự chứng minh sản phẩm tốt.

Đối tượng ban đầu đề xuất: cá nhân sử dụng điện thoại, thư viện nhỏ nằm trong giới hạn 2.000 ảnh hiện tại. Chưa đủ căn cứ mở rộng tuyên bố cho thư viện hàng chục nghìn ảnh.

## Phạm vi phiên bản

| Mốc đề xuất | Phạm vi | Điều kiện |
| --- | --- | --- |
| MVP | Quyền ảnh rõ ràng, quét, xem nhóm, bảo vệ, xác nhận xóa, trạng thái lỗi và dữ liệu cục bộ | Chốt định nghĩa nhóm và kiểm thử an toàn xóa |
| Sau MVP | Hoàn thiện màn còn trống, cải thiện khả năng truy cập, độ chính xác và thư viện lớn | Có nhu cầu và số đo làm căn cứ |
| Chưa cam kết | Backend, cloud sync, tài khoản, trả phí, video | Cần yêu cầu và phân tích dữ liệu/chi phí riêng |

## Tiêu chí thành công cần thống nhất

Đo tỷ lệ ghép sai và bỏ sót theo cặp ảnh, thời gian hoàn thành một lần dọn, tỷ lệ hủy thao tác xóa, lỗi quét và tài nguyên thiết bị. Chưa đặt con số mục tiêu vì chưa có thiết bị chuẩn, tập đánh giá và ưu tiên nghiệp vụ được duyệt.

## Câu hỏi quyết định

1. Nền tảng ưu tiên và thiết bị tối thiểu?
2. Người dùng muốn dọn bản sao byte-identical hay cả ảnh cùng cảnh?
3. Giới hạn thư viện và mức sai số chấp nhận được?
4. Website có thuộc sản phẩm chính hay chỉ giới thiệu?

Liên quan: [yêu cầu](04-REQUIREMENTS.md), [kế hoạch](37-IMPLEMENTATION-PLAN.md), [trạng thái](42-PROJECT-STATUS.md).

## Kịch bản sản phẩm dùng để chốt phạm vi

### Kịch bản A — Nhiều ảnh cùng cảnh

Người dùng chụp 8 ảnh một người ở cùng chỗ. Các khung khác nét mặt và độ nét nhưng embedding có thể gần nhau. Mục tiêu là đưa về một nhóm để so sánh, không tự nhận 7 ảnh là bản sao bỏ được. Cần chọn rõ liệu MVP chỉ giúp xem lại hay tự chọn ảnh dọn; lựa chọn thứ hai đòi hỏi tiêu chí chất lượng giữ ảnh chưa có trong heuristic số pixel/thời gian.

### Kịch bản B — Hai file nhìn giống nhưng khác nội dung

Một ảnh gốc và bản crop/chỉnh sáng có thể rất giống về embedding. Chúng không trùng từng byte; bản chỉnh có thể là ảnh người dùng muốn giữ. Sản phẩm phải phân biệt nhãn gợi ý hình ảnh với bằng chứng hash, và không dùng từ “trùng hoàn toàn” chỉ do cosine cao.

### Kịch bản C — Người dùng chỉ cấp 50 ảnh

Sản phẩm vẫn hữu ích trong phạm vi đó, nhưng số ảnh/dung lượng không đại diện toàn máy. Có đường chọn thêm và thông tin giới hạn; không yêu cầu cấp đầy đủ như điều kiện để xem kết quả của tập đã cấp nếu nền tảng cho phép quét.

### Kịch bản D — Dọn sau khi mở lại

Người dùng xem nhóm hôm qua rồi mở lại hôm nay. Ảnh có thể đã sửa, bị xóa hoặc mất quyền. Trải nghiệm “mở lại nhanh” có giá trị, nhưng không được đánh đổi bằng thao tác dựa snapshot stale. Đây là lý do dữ liệu cũ và kiểm quyền lúc hành động thuộc MVP an toàn, không chỉ tối ưu phụ.

## Ranh giới và thứ tự ưu tiên đề xuất

1. An toàn ảnh và trung thực về phạm vi/kết quả.
2. Độ chính xác nhóm trên nền tảng mục tiêu.
3. Khả năng xem/chọn và hiểu thao tác dọn.
4. Tốc độ và tài nguyên sau khi có baseline.
5. Mở rộng thư viện hoặc thêm nền tảng/tính năng khi đã chứng minh nhu cầu.

Thứ tự này là khuyến nghị cho quyết định trade-off. Ví dụ giảm 10 giây quét không đủ lý do hạ ngưỡng làm tăng ghép sai nếu chưa có dữ liệu và phê duyệt. Chưa có nghiên cứu người dùng, số liệu thị trường hoặc mô hình doanh thu để kết luận tiềm năng thương mại.
