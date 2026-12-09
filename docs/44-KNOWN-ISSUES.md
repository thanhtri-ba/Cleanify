# 44 — Known issues và risk register

## Mục đích và phạm vi

Ghi phát hiện khi đọc code, tách lỗi đã quan sát bằng thực nghiệm với nguy cơ cần xác minh. Chưa sửa code hoặc tái hiện trên thiết bị trong phiên này.

| ID | Phát hiện / bằng chứng | Mức ưu tiên đề xuất | Trạng thái và hướng xử lý |
| --- | --- | --- | --- |
| ISS-01 | Scanner chặn trên 2.000 ảnh trong `ScanService.quet()` | P1 nếu MVP cần thư viện lớn | Giới hạn đã có trong code; chốt scope trước tối ưu/tăng giới hạn |
| ISS-02 | Comment MobileNet/PDQ/SHA không khớp đường quét DINOv2 | P1 | ARCH-01 truy vết và đồng bộ đặc tả/comment khi được duyệt sửa |
| ISS-03 | `xoa()` chưa lọc `anhBaoVe`; chi tiết `_don()` gửi mọi ảnh trừ keeper, còn thư viện có lọc | P0 cần xác minh trước phát hành | Có đường caller thiếu lọc theo đọc code; tái hiện TC-DELETE-01 bằng fake API trước ảnh thật; SAFE-01 |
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

P0/P1/P2 là mức ưu tiên đề xuất cho triage, không phải thang severity đã được phê duyệt. Với ISS-03, đã thấy màn chi tiết tạo danh sách không lọc bảo vệ; chưa chạy tái hiện hoặc xác nhận mất dữ liệu thực tế. Ưu tiên fake API và fixture trước khi thử ảnh thật.

## Rủi ro sản phẩm

- Ghép sai có thể dẫn tới lựa chọn dọn sai: tách “tương tự” và “trùng hoàn toàn”, yêu cầu người dùng kiểm tra, đánh giá tập độc lập.
- Chọn ngưỡng trên cùng bộ ảnh đo làm kết quả lạc quan: tách tuning/evaluation, ghi cấu hình và dữ liệu.
- Lỗi lô/ảnh dẫn tới kết quả thiếu nhưng UI báo đủ: theo dõi số ảnh bỏ qua, kiểm AC-04.
- Log/dump tiết lộ ID/tên ảnh/đặc trưng: ưu tiên dữ liệu tổng hợp và duyệt trước chia sẻ.
- Nhầm bản website minh họa với mobile: giữ hướng dẫn riêng và kiểm riêng từng đường chạy.

Khi đóng issue phải ghi commit hoặc bằng chứng, lệnh/thiết bị kiểm tra và tiêu chí đạt. Xem [status](42-PROJECT-STATUS.md), [chất lượng](29-QUALITY-AND-ACCEPTANCE.md).

## Phát hiện bổ sung khi truy vết sâu ngày 09/12/2026

| ID | Chuỗi bằng chứng từ code | Hệ quả / mức ưu tiên đề xuất | Hướng xác minh |
| --- | --- | --- | --- |
| ISS-14 | `dungNhom()` đặt exact=false cho representative; `allExact` kiểm mọi item | Nhóm đi qua mapper không đạt allExact; ảnh hưởng tập “Dọn an toàn”; P1 | TC-EXACT-01 kiểm xuyên group → mapping → getter → UI |
| ISS-15 | `xacNhanDon` trả true sau service, `_don` loại mọi ID yêu cầu từ state riêng | Hủy/partial ở OS có thể làm UI loại cả ảnh chưa xóa; P1 | TC-DELETE-02 với `[]` và `[B]` |
| ISS-16 | `khoiPhuc()` nạp `_anh` nhưng không nạp `_dacTrung`; `xoa` removeAt cả hai | Nguy cơ lỗi index sau khi OS đã xóa; P0 cần xác minh trước phát hành | TC-RESTORE-01 bằng mock, không thử ảnh cá nhân |
| ISS-17 | Test screenshot cosine=0 mong cùng nhóm; config hiện sàn 0,50, fallback 0,88 | Code/test có kỳ vọng mâu thuẫn; P1 | Chạy test khi làm baseline; chốt nghiệp vụ trước đổi assertion |
| ISS-18 | Export dump dùng `asset.title ?? id` làm khóa | Tên file trùng có thể làm khóa đánh giá không duy nhất; P2 | Tập có hai ảnh cùng title từ nguồn khác nhau |
| ISS-19 | `dungNhom` tạo mọi nhóm với GroupKind mặc định duplicate | Loại nhóm không thể tự dùng làm bằng chứng trùng byte; P1 | Kiểm phân loại UI với nhóm chỉ nối theo thời gian/cosine |

Các hệ quả trên là suy luận trực tiếp từ biểu thức và caller đã đọc, chưa phải kết quả chạy thiết bị. Chi tiết tại [quy tắc gom](18-GROUPING-RULES.md), [dữ liệu](13-DATA-DESIGN.md), [test cases](29-QUALITY-AND-ACCEPTANCE.md).
