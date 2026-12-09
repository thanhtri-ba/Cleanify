# 04 — Yêu cầu, user stories và luồng sử dụng

## Mục đích và cách đọc

Tập hợp yêu cầu chức năng và phi chức năng để chốt MVP. “Có code” là quan sát hiện trạng; “Đề xuất” cần được duyệt và kiểm thử, không phải chứng nhận tính năng đạt yêu cầu.

## Yêu cầu chức năng

| ID | User story / yêu cầu | Hiện trạng | Acceptance criteria đề xuất |
| --- | --- | --- | --- |
| FR-01 | Tôi chọn phạm vi ảnh ứng dụng được truy cập | Có xin quyền và cờ limited | Từ chối quyền không crash; limited chỉ hiển thị số liệu tập được cấp |
| FR-02 | Tôi quét ảnh để xem nhóm gợi ý | Có DINOv2 và giới hạn 2.000 | 0 ảnh, 1 ảnh, 2.000 và 2.001 ảnh có kết quả/trạng thái rõ; không tuyên bố đã quét đủ khi bỏ ảnh |
| FR-03 | Tôi tạm dừng hoặc hủy khi cần | Có trạng thái điều khiển quét | UI phản hồi; tài nguyên được giải phóng; hủy không dẫn đến xóa ảnh |
| FR-04 | Tôi so sánh ảnh và điều chỉnh độ nhạy | Có nhóm và điều chỉnh ngưỡng | Không gọi cosine là xác suất; đổi mức không làm mất ảnh đã bảo vệ |
| FR-05 | Tôi giữ lại ảnh quan trọng | Có bảo vệ thủ công và ảnh yêu thích | Mọi đường dọn đều giữ ảnh được bảo vệ theo chính sách đã chốt |
| FR-06 | Tôi xác nhận trước khi xóa | Có UI gọi dịch vụ xóa | Hủy xác nhận không gọi API xóa; chỉ cập nhật các ID hệ thống trả về đã xóa |
| FR-07 | Tôi mở lại để xem lần quét trước | Có `lan_quet.json` | Ảnh mất quyền/đã xóa ngoài app được xử lý rõ, không dùng snapshot như dữ liệu mới |
| FR-08 | Tôi tổ chức ảnh vào album ứng dụng | Có `albums.json` | Thêm ảnh lần hai không làm mất danh sách cũ nếu nghiệp vụ là thêm tích lũy |
| FR-09 | Tôi đổi giao diện sáng/tối và khung cảnh | Có kho thiết lập | Thiết lập được nạp khi mở lại, fallback khi file hỏng |

## Use cases chính

**UC-01 — Quét:** người dùng mở app → xin quyền → chọn tập được phép → kiểm số ảnh → đọc cache/thumbnail → trích đặc trưng → gom → xem kết quả. Ngoại lệ: từ chối quyền, không có ảnh, vượt giới hạn, lỗi model, ảnh không đọc được, hủy. Kết quả một phần phải phân biệt với quét đủ.

**UC-02 — Dọn:** mở nhóm → so sánh → bảo vệ/chọn ảnh → xem xác nhận → xác nhận hệ thống nếu có → nhận danh sách ID thực sự đã xóa → cập nhật nhóm. Mọi ID không được hệ thống xác nhận vẫn giữ trong kết quả; khả năng khôi phục do hệ điều hành quản lý.

```mermaid
flowchart TD
    A[Mở ứng dụng] --> B{Có quyền ảnh?}
    B -->|Không| C[Giải thích và mở cài đặt]
    B -->|Có hoặc limited| D[Kiểm tra phạm vi và giới hạn]
    D --> E[Quét và gom nhóm]
    E --> F[Xem và bảo vệ ảnh]
    F --> G{Xác nhận dọn?}
    G -->|Hủy| F
    G -->|Đồng ý| H[Gửi yêu cầu xóa hệ thống]
    H --> I[Cập nhật ID được xác nhận đã xóa]
```

## Yêu cầu phi chức năng đề xuất

| ID | Yêu cầu | Cách kiểm chứng |
| --- | --- | --- |
| NFR-01 | Không xóa ảnh ngoài tập được xác nhận | Ghi nhận ID trước/sau; thử hủy và lỗi một phần |
| NFR-02 | Hiệu năng phù hợp thiết bị mục tiêu | Đo cold/warm scan, p50/p95, peak RAM, dung lượng cache trên cùng dữ liệu |
| NFR-03 | Dữ liệu và quyền riêng tư rõ ràng | Kiểm kê file, log, dump và kết nối mạng; duyệt nội dung chia sẻ |
| NFR-04 | Khả năng phục hồi | Thử file hỏng, thiếu model, mất quyền và thư viện thay đổi khi app đóng |
| NFR-05 | UI dễ đọc và điều hướng ổn định | Sáng/tối, màn nhỏ, cỡ chữ lớn và nút xác nhận/hủy truy cập được |

Các ngưỡng hiệu năng và chất lượng số học chờ chốt tại task PROD-01; không dùng thời gian ước lượng UI làm SLA. Liên quan: [chất lượng](29-QUALITY-AND-ACCEPTANCE.md), [an toàn dữ liệu](20-SECURITY-AND-DATA-SAFETY.md).
