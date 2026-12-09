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

## Test cases có dữ liệu và kết quả cụ thể

Các case dưới đây là đặc tả test cần triển khai/chạy, không phải test đã pass.

### TC-DELETE-01 — Bảo vệ không phụ thuộc caller

- Given: nhóm A/B/C, A giữ lại, B được bảo vệ thủ công, C không bảo vệ; favorite policy tắt để cô lập biến.
- When: đường chi tiết gửi B/C vào tác vụ dọn và người dùng xác nhận.
- Then theo hợp đồng đề xuất: API xóa chỉ nhận C; B vẫn tồn tại trong service, UI và thư viện hệ thống.
- Kiểm thêm: gọi ranh giới xóa trực tiếp với B phải có cùng chính sách; hủy dialog thì số lần gọi API là 0.
- Chẩn đoán hiện trạng: `_don()` ở màn chi tiết không lọc `duocBaoVe`; `xoa()` chưa lọc danh sách đó. Case này ưu tiên trước test ảnh thật.

### TC-DELETE-02 — Hệ thống xóa một phần

Given A giữ lại, B/C được chọn, mock API nhận B/C nhưng trả `[B]`. Then chỉ B được loại; C vẫn xem được và trạng thái phản ánh 1/2 ảnh. Chạy lại với API trả `[]`: không ảnh nào biến mất khỏi state. Kiểm cả state service và `_anh` riêng của màn chi tiết.

Hiện `xacNhanDon()` trả true sau API kể cả 0; `_don()` dựng `daXoa` từ toàn bộ ds. Vì vậy kiểm UI không thể chỉ assert snackbar “Đã dọn 1 ảnh”; phải kiểm C vẫn hiện.

### TC-RESTORE-01 — Dọn sau khi mở lại

Given JSON snapshot 3 ảnh giả và nhóm 3 item; dịch vụ được khôi phục nhưng feature list chưa nạp. When API giả xác nhận xóa một ID. Then không RangeError, giữ index/metadata nhất quán, không xóa nhầm asset khác. Test này ưu tiên fake API vì đường hiện tại có thể lỗi sau khi hệ thống đã xóa thật.

### TC-EXACT-01 — Từ hash tới nút dọn an toàn

Given feature A/B có contentHash bằng nhau. Chạy lõi → `dungNhom` → `allExact` → `nhomTrungTuyetDoi` → danh sách dọn an toàn. Mục tiêu là kiểm hợp đồng xuyên lớp: item đại diện có exact=false có làm mọi nhóm bị loại không. Test lõi đơn lẻ không đủ để nhận đạt chức năng này.

### TC-ALBUM-01 — Thêm tích lũy

Given album `[A,B]`. Add `[B,C]` → `[A,B,C]`; lưu/mở lại vẫn giống. Add `[]` không làm mất A/B. Thử cùng danh sách `a.ids` làm input nếu API cho phép để phát hiện clear trước khi đọc nguồn. Chốt nghiệp vụ tích lũy trước khi sửa.

### TC-GROUP-01 — Biên cấu hình screenshot

Test hiện có tạo hai screenshot cách 5 giây, vector vuông góc cosine 0 và mong cùng nhóm. Config hiện có screenshotSessionCosine 0,50; dHash rỗng, fallback screenshotCosine 0,88 nên cả hai nhánh đều không qua. Đây là mâu thuẫn có thể nhận thấy từ code/test, cần chạy để xác nhận và quyết định cập nhật test hay luật; không chỉnh expectation chỉ để xanh mà không chốt yêu cầu.

## Quy trình đánh giá end-to-end thuật toán

1. Chuẩn bị ảnh tổng hợp và ảnh thực tế được phép dùng, gắn ID ổn định; người gán nhãn ghi nhóm đúng mà không nhìn gợi ý model trước nếu có thể.
2. Tách theo cảnh/loạt chụp giữa tuning và evaluation để tránh các bản gần giống rơi hai phía.
3. Ghi hash/manifest dữ liệu thử, commit, config service thực tế, platform, model và cache version.
4. Chạy cold scan và lưu số ảnh đọc được/bỏ qua; xác định ảnh thiếu là lỗi pipeline chứ không âm thầm loại khỏi mẫu đánh giá tổng thể.
5. Đánh giá phân hoạch cuối của ứng dụng sau bước ảnh xoay; dùng evaluator riêng để phân tích luật nhưng báo rõ phạm vi khác nhau.
6. Đếm TP/FP/FN; kiểm thủ công nhóm sai lớn nhất và mọi nhóm dự kiến tự chọn dọn.
7. Lặp warm scan, ảnh chỉnh sửa, thay quyền và nhập thêm ảnh; so kết quả để tìm lỗi cache/lifecycle.

**Ví dụ phép tính minh họa:** TP=90, FP=10, FN=30 cho precision=0,90 và recall=0,75. Đây không phải kết quả Cleanify. Trong sản phẩm dọn ảnh, precision cao theo cặp vẫn có thể che một nhóm lan sai lớn; cần báo thêm số ảnh/nhóm bị gợi ý sai và kiểm thao tác dọn.

## Thiết kế benchmark tái lập

| Biến | Cách giữ/ghi |
| --- | --- |
| Thiết bị | Model máy, OS, RAM, trạng thái nguồn và nhiệt khi thu được |
| Dữ liệu | Cùng tập ảnh, số ảnh, phân bố camera/screenshot, ảnh cloud/local |
| Cold cache | Ghi rõ xóa feature cache hay cả bản model chép ra đĩa; hai điều kiện khác nhau |
| Warm cache | Cùng ID, cùng nội dung; đo cache hit và ảnh cần tính lại |
| Build | Debug/profile/release; so cùng chế độ khi kết luận tối ưu |
| Cấu hình | Ngưỡng service, Vision, ảnh xoay, batch size và giới hạn ảnh |
| Đầu ra | Tổng thời gian, từng pha, n đọc được, n lỗi, peak RAM và disk |

Đề xuất mỗi cấu hình có ít nhất 5 lần đo cho baseline ban đầu; ghi toàn bộ mẫu và min/median/max. Với 5 mẫu, p95 rất thô; không công bố như một percentile ổn định. Muốn dùng p95 làm gate cần quy định số lần đo và cách tính rõ.

## Ghi nhận kết quả review/test

Mỗi kết quả cần có task/test ID, commit hoặc trạng thái working tree, lệnh chính xác, môi trường, actual result và artifact không chứa ảnh riêng tư. Kết quả static reasoning phải gắn nhãn “đọc code”; mock test không thay thiết bị; thiết bị debug không thay release.
