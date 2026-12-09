# 44 — Known issues và risk register

## Mục đích và phạm vi

Ghi phát hiện khi đọc code, tách lỗi đã quan sát bằng thực nghiệm với nguy cơ cần xác minh. Chưa sửa code hoặc tái hiện trên thiết bị trong phiên này.

| ID | Phát hiện / bằng chứng | Mức ưu tiên đề xuất | Trạng thái và hướng xử lý |
| --- | --- | --- | --- |
| ISS-01 | Scanner chặn trên 2.000 ảnh trong `ScanService.quet()` | P1 nếu MVP cần thư viện lớn | Giới hạn đã có trong code; chốt scope trước tối ưu/tăng giới hạn |
| ISS-02 | Comment MobileNet/PDQ/SHA không khớp đường quét DINOv2 | P1 | ARCH-01 truy vết và đồng bộ đặc tả/comment khi được duyệt sửa |
| ISS-03 | `xoa()` lọc favorite nhưng chưa trực tiếp lọc `anhBaoVe` | P0 cần xác minh trước phát hành | Chưa kết luận UI đang xóa nhầm; kiểm mọi caller và AC-06/07; SAFE-01 |
| ISS-04 | `Albums.themAnh` gọi clear trước khi tạo set gồm `a.ids` | P1 | Nguy cơ mất ID cũ nếu nghiệp vụ là thêm; xác nhận và DATA-01 |
| ISS-05 | Android release ký debug, app ID còn mẫu | P0 trước phát hành | Cấu hình đã xác nhận; REL-01 chốt định danh và signing |
| ISS-06 | Khôi phục snapshot dựng AssetEntity theo dữ liệu lưu | P1 | Chưa chứng minh revalidate quyền/asset hiện tại; DATA-02 |
| ISS-07 | Feature cache theo ID chưa thấy khóa theo thời điểm sửa ảnh | P1 | Thử sửa ảnh giữ ID rồi quét warm cache; DATA-02 |
| ISS-08 | Dart khai báo `cleanify/file_share`, chưa thấy handler trong host đã đọc | P2 | ARCH-01 kiểm caller và native; chỉ đưa vào scope nếu chức năng cần |
| ISS-09 | Chưa thấy bước tính SHA-256 trong `ScanService.quet()` | P1 | Không quảng bá scanner xác nhận byte-identical trước khi chứng minh đường hash |
| ISS-10 | Video lớn / Ảnh màn hình là `_TrangTrong` trong main | P2 | Giới hạn UI hiện tại; chốt MVP hoặc mô tả rõ chưa hỗ trợ |
| ISS-11 | Comment “chỉ RAM”/bảo vệ theo phiên khác đường lưu snapshot | P2 | Chuẩn hóa mô tả vòng đời và kiểm dữ liệu sau mở lại |
| ISS-12 | Chưa có báo cáo analyze/test/build/thiết bị mới | P1 trước nghiệm thu | QA-01 tạo baseline; không đánh dấu test pass theo việc có file test |
| ISS-13 | Hàm native screenshotFlags có ở Android nhưng scanner còn dùng `isScreenshotAsset` | P1 | Kiểm caller thực tế trước khẳng định phân loại dùng heuristic native |

P0/P1/P2 là mức ưu tiên đề xuất cho triage, không phải thang severity đã được phê duyệt. Với ISS-03, điều kiện nguy cơ là có caller gửi ID được bảo vệ trực tiếp xuống service; cần tái hiện bằng ảnh thử trước kết luận có mất dữ liệu.

## Rủi ro sản phẩm

- Ghép sai có thể dẫn tới lựa chọn dọn sai: tách “tương tự” và “trùng hoàn toàn”, yêu cầu người dùng kiểm tra, đánh giá tập độc lập.
- Chọn ngưỡng trên cùng bộ ảnh đo làm kết quả lạc quan: tách tuning/evaluation, ghi cấu hình và dữ liệu.
- Lỗi lô/ảnh dẫn tới kết quả thiếu nhưng UI báo đủ: theo dõi số ảnh bỏ qua, kiểm AC-04.
- Log/dump tiết lộ ID/tên ảnh/đặc trưng: ưu tiên dữ liệu tổng hợp và duyệt trước chia sẻ.
- Nhầm bản website minh họa với mobile: giữ hướng dẫn riêng và kiểm riêng từng đường chạy.

Khi đóng issue phải ghi commit hoặc bằng chứng, lệnh/thiết bị kiểm tra và tiêu chí đạt. Xem [status](42-PROJECT-STATUS.md), [chất lượng](29-QUALITY-AND-ACCEPTANCE.md).
