# Lịch sử thay đổi

Ghi thay đổi có thể đối chiếu trong repository. Phiên bản ứng dụng hiện tại trong `pubspec.yaml` là `0.1.0+1`; chưa xác nhận đây là bản đã phát hành.

## Unreleased — 11/12/2026

### Ứng dụng — an toàn luồng dọn (Đợt 1)

- `ScanService.xoa()` lọc ảnh được bảo vệ ngay trước khi gọi hệ điều hành và
  trả về `KetQuaDon` thay vì số đếm. Trước đây chỉ lọc ảnh yêu thích, nên màn
  chi tiết nhóm và màn Nhóm ảnh gửi cả ảnh người dùng đã đánh dấu bảo vệ
  (ISS-03).
- Thêm `ScanService.biChanXoa()` làm bộ lọc dùng chung cho nhãn nút, số liệu
  dung lượng và danh sách gửi đi; `anhXoaDuoc`, `byteXoaDuoc`,
  `byteTrungTuyetDoi` không còn tính ảnh được bảo vệ.
- `xoa()` xóa phần tử theo id thay vì theo chỉ số song song giữa `_anh` và
  `_dacTrung`: phiên khôi phục từ đĩa có `_dacTrung` rỗng nên đường cũ ném
  RangeError ngay sau khi hệ điều hành đã xóa thật (ISS-16). Phiên khôi phục
  cũng không còn mất sạch nhóm sau lần dọn đầu tiên.
- Giao diện chỉ loại khỏi danh sách những id hệ điều hành xác nhận đã xóa; hủy,
  trả về rỗng, xóa một phần và lỗi API có thông báo riêng và giữ nguyên các mục
  chưa xóa (ISS-15). Hộp xác nhận hiện số mục đủ điều kiện, dung lượng ước tính
  và số mục bị loại vì đang được bảo vệ.
- Nút dọn bị vô hiệu trong lúc đang xử lý ở cả bốn đường dọn, và `xoa()` bỏ qua
  yêu cầu trùng, nên nhấn nhiều lần không gửi lặp.
- Màn chi tiết nhóm: bảo vệ / bỏ bảo vệ từng ảnh, nhãn bảo vệ trên dải ảnh nhỏ,
  giữ nguyên lựa chọn "ảnh giữ lại" sau khi dọn.
- Sau khi khôi phục phiên, `doiChieuPhien()` đọc lại quyền hiện tại và thư viện
  thật: mất quyền thì bỏ phiên đã lưu, ảnh đã bị xóa từ bên ngoài thì bỏ khỏi
  nhóm, và asset dựng-từ-dữ-liệu-lưu được thay bằng asset thật (bản dựng không
  có cờ yêu thích nên "không xóa ảnh yêu thích" trước đây không chặn được gì
  sau khi mở lại app) — ISS-06.
- `Albums.themAnh` không còn mất id cũ: cascade gọi `clear()` trước khi dựng
  tập hợp nên thêm ảnh vào album biến thành thay toàn bộ album (ISS-04).
- Thanh dock chừa vùng điều hướng của hệ thống, và `PaperPage` luôn chừa đủ chỗ
  cho dock nên nút ở cuối trang không bị che (trang Kết quả đặt 40 trong khi
  dock chiếm khoảng 100).
- Gộp hai bản `xacNhanDon` / `dungLuong` / `GroupTile` trùng nhau ở
  `nhom_page.dart` và `nhom_chung.dart` về một chỗ; nhãn mức giống và
  `cosineBand` lấy ngưỡng từ `SimilarLevel` thay vì số chép tay (0,73 cũ).
- `dungNhom` không còn loại ảnh đại diện khỏi điều kiện `exact`, nên `allExact`
  có thể đúng khi đường hash được bật (ISS-14). Lõi vẫn chưa tính `contentHash`
  (ISS-09): tab "Trùng tuyệt đối" nói rõ bản quét chưa đối chiếu từng byte thay
  vì để người dùng hiểu là thư viện không có ảnh trùng.

### Ứng dụng — hộp thoại thông báo và hai nhánh còn thiếu

- Thêm `lib/features/shell/hop_thoai.dart`: hộp thoại dùng chung cho các mẫu
  TB. Không bắt buộc truyền `BuildContext` — lấy context của navigator gốc khi
  thiếu, nên gọi được cả từ listener vòng đời của app.
- Kết quả dọn (đã dọn / xóa một phần / không gửi yêu cầu / đã hủy) chuyển từ
  thông báo nhanh sang hộp thoại, theo mẫu TB09–TB11. Nội dung vẫn chỉ nói theo
  những gì hệ điều hành xác nhận.
- TB08: thư viện vượt giới hạn giờ được quét PHẦN ĐƯỢC HỖ TRỢ rồi báo còn bao
  nhiêu ảnh chưa quét, thay vì từ chối quét và trả về một dòng lỗi. Thêm
  `anhChuaQuet` trong `ScanService`.
- TB14: hủy quét giữa chừng giờ có thông báo, kèm câu nói rõ phần hiển thị chỉ
  gồm những ảnh đã xử lý xong trước khi dừng. Thêm `daHuyLanQuet`.
- TB06: quyền bị thu hồi chuyển sang hộp thoại có nút Mở Cài đặt.
- TB13: xuất CSV khi chưa có dữ liệu chuyển sang hộp thoại.
- `CleanifyApp` theo dõi pha quét ở một chỗ để báo kết quả phiên quét, thay vì
  sửa từng chỗ gọi `quet()` (có nhiều chỗ, và chúng không chờ kết quả).

### Kiểm tra — thông báo

- Thêm `test/thong_bao_test.dart`: chứng minh `AppToast` thực sự hiện ra trong
  overlay, tự tắt sau 3,2 giây, toast sau thay toast trước, và thoát im lặng
  khi không có navigator. `AppToast` là code chưa từng được chạy lần nào trước
  11/12/2026 nên không có gì bảo đảm nó hoạt động — test này để trả lời đúng
  câu "app không hiện thông báo".

### Ứng dụng — khối quyền chuyển vào trang Cài đặt

- Trang Cài đặt có mục "Quyền truy cập": một dòng nói app đang đọc được tới đâu
  (toàn bộ thư viện / chỉ ảnh đã chọn / chưa hỏi / chưa được cấp), kèm thẻ cấp
  quyền hoặc ghi chú phạm vi giới hạn khi cần.
- Trang chủ (iOS và Android) không còn khối quyền. Thiếu quyền mà bấm quét thì
  vẫn có câu báo, và câu đó chỉ thẳng sang tab Cài đặt.
- Thư viện giữ nguyên thẻ quyền: ở đó nó giải thích vì sao danh sách trống, là
  việc khác với chỗ xem và sửa quyền cố định.

### Ứng dụng — "Mở Cài đặt" dẫn tới nơi có thứ để bật

- Tách `chuaHoi` (notDetermined) khỏi `chuaCap` (đã từ chối). Hai cái cần hai
  đường khác nhau: khi app CHƯA từng hỏi quyền ảnh, iOS chưa tạo mục "Ảnh"
  trong trang cài đặt của app, nên đẩy người dùng sang Cài đặt lúc đó là đẩy họ
  tới một trang không có gì để bật.
- Thẻ quyền đổi nút theo trạng thái: chưa hỏi thì chỉ có "Cấp quyền"; đã từ
  chối thì "Mở Cài đặt" làm nút chính, kèm "Thử cấp quyền lại" cho Android (nơi
  hệ thống còn hỏi lại được). Câu hướng dẫn cũng theo trạng thái, nên chỗ gọi
  chỉ truyền lý do cần quyền.
- `moCaiDatQuyen()` trả về false thay vì ném lỗi ra ngoài, và giao diện nói
  đường đi thủ công khi không mở được: Cài đặt > Cleanify > Ảnh.
- Hai màn công cụ đồng bộ trạng thái quyền sang `ScanService` sau mỗi lần đọc:
  `MediaStore` tự hỏi hệ điều hành nên trước đó thẻ quyền ở hai màn này đọc
  trạng thái cũ và hiện sai nút.
- Chỉ gọi là "quyền bị thu hồi" khi trước đó thực sự có quyền.

### Ứng dụng — thông báo kết quả thao tác

- App đã có `AppToast` (thông báo ở ĐẦU màn hình, chú thích của nó ghi "thay cho
  SnackBar trong toàn app") nhưng KHÔNG chỗ nào dùng. Bốn chỗ còn gọi SnackBar,
  mà SnackBar nổi ở đáy — đúng chỗ thanh dock nằm — nên bị dock che. Đã chuyển
  cả bốn sang `AppToast`, gồm cả thông báo của luồng xóa.
- Xin quyền giờ nói kết quả cho CẢ BA nhánh: đã cấp, chỉ cấp một phần, và từ
  chối. Trước đó nhánh từ chối không làm gì cả — và từ lần từ chối thứ hai trên
  iOS thì hệ thống không hiện hộp thoại nữa mà trả về ngay, nên bấm "Cấp quyền"
  hoàn toàn vô hình.
- Nút quản lý phạm vi ảnh nói rõ khi máy không mở được bảng chọn, trước khi chỉ
  sang Cài đặt.
- Quay lại app sau khi đổi quyền trong Cài đặt thì có thông báo, kể cả khi quyền
  bị THU HỒI — lúc đó kết quả quét cũ không còn đúng nữa. Không thông báo ở lần
  đọc đầu tiên, vì lúc đó chưa có trạng thái trước để so.
- Xuất CSV khi chưa có dữ liệu giờ nói "chưa có dữ liệu để xuất": trước đây nút
  chỉ trỏ vào một hàm rỗng nên bấm vào không thấy gì xảy ra. Lỗi tạo tệp cũng
  được báo thay vì ném ra ngoài.
- `_nhan` trong luồng xóa không cần `BuildContext` nữa, nên thông báo không còn
  rơi mất khi màn đã bị đóng sau await.

### Ứng dụng — giao diện quyền truy cập (spec mục 3.1, 3.2)

- Trước lần sửa này phần ảnh KHÔNG có giao diện quyền nào: thiếu quyền chỉ hiện
  một dòng chữ lỗi ở trang chủ, `ScanService.quyenHanChe` được tính nhưng không
  màn nào đọc, và `moCaiDatQuyen()` không chỗ nào gọi — nên khi bảng chọn ảnh
  của hệ thống không mở được thì bấm "+ Thêm ảnh" không thấy gì xảy ra, đúng
  điều chú thích của chính hàm đó cảnh báo.
- Thêm `TrangThaiQuyen` và `ScanService.kiemQuyen()` / `xinQuyen()`: một chỗ duy
  nhất quy đổi `PermissionState` sang trạng thái của app, nên `quyenHanChe` và
  `trangThaiQuyen` không lệch nhau được. `kiemQuyen()` chỉ ĐỌC, không bật hộp
  thoại. `quet()` ghi trạng thái trước khi ném lỗi thiếu quyền.
- Thêm `lib/features/shell/the_quyen.dart`: thẻ "Chưa có quyền truy cập" (Cấp
  quyền / Mở Cài đặt / Để sau) và ghi chú "Quyền truy cập giới hạn" kèm đường
  quản lý phạm vi, có bản gọn cho chỗ đã nằm trong thẻ khác. Nút quản lý phạm
  vi rơi về Cài đặt khi `presentLimited` không mở được.
- Gắn vào Trang chủ (iOS và Android), Thư viện và hai màn công cụ. Thư viện
  thiếu quyền thì hiện thẳng thẻ xin quyền, không để danh sách rỗng bị hiểu là
  thư viện không có ảnh.
- `CleanifyApp` kiểm lại quyền mỗi lần quay về app (`WidgetsBindingObserver`),
  nên không màn nào còn tin trạng thái quyền ghi từ lần trước.

### Ứng dụng — Video lớn và Ảnh màn hình (Đợt 2, mục 1–2)

- Hai công cụ không còn là trang trống. Trang cũ in sẵn câu "Thư viện đã quét
  hiện không có video" mà chưa từng đọc thư viện — đúng thứ spec cấm: không
  dùng thông báo trống cố định thay cho kết quả đọc dữ liệu.
- Thêm `lib/core/media/media_store.dart`: đọc danh sách theo loại asset trong
  phạm vi quyền đã cấp, đọc dung lượng từng mục qua kênh `fileSizes` đã có sẵn
  ở host Android và iOS, sắp theo dung lượng giảm dần (mục chưa đọc được dung
  lượng xuống cuối), và các trạng thái: đang tải, có dữ liệu, rỗng sau khi đã
  đọc, chưa cấp quyền, lỗi kèm nút thử lại.
- Thêm `lib/features/congcu/cong_cu_media.dart`: `VideoLonPage` và
  `AnhManHinhPage` dựng trên cùng một thân chung — chọn, bỏ chọn, bỏ chọn toàn
  bộ, bảo vệ và bỏ bảo vệ từng mục, số mục đã chọn kèm dung lượng ước tính, xem
  trước video bằng `video_player` và xem ảnh lớn phóng to được.
- Xóa ở hai màn này đi qua đúng `xacNhanDon` → `ScanService.xoa()` như mọi
  đường dọn khác, nên dùng chung một chốt bảo vệ và cùng cách đọc kết quả của hệ
  điều hành; danh sách chỉ bỏ những mục hệ điều hành xác nhận đã xóa.
- `ScanService.xoa()` không gom nhóm lại khi mục vừa xóa không thuộc phiên quét
  (ví dụ video): trước đó mọi lần xóa đều kéo theo một bước gom O(n²).
- Nhận diện ảnh màn hình dùng `coPhaiAnhManHinh` (cờ suy từ MediaStore ở phía
  Kotlin) và rơi về `isScreenshotAsset` khi kênh không trả gì — ISS-13.
- Màn Ảnh màn hình nói rõ trên đầu trang: có mặt trong danh sách không có nghĩa
  là ảnh nên bị xóa.
- Quay lại app thì hai màn kiểm tra lại quyền và đọc lại dữ liệu, không xin
  quyền lần nữa.
- Sửa thêm: trên Android không có đường nào mở lớp công cụ, vì `toolsOpen` chỉ
  được bật bởi nút FAB mà FAB chỉ hiện khi không phải Android — nghĩa là Video
  lớn, Ảnh màn hình và Chẩn đoán đều không với tới được. Thêm nút công cụ ở đầu
  trang chủ Android, và cho lưới công cụ nằm đúng trên thanh dock thay vì đặt
  cứng 100px.

### Kiểm tra

- Thêm `test/anh_man_hinh_test.dart`: nhánh dự phòng của nhận diện ảnh màn hình
  (bit subtype của PhotoKit và đường dẫn Screenshots). Nhánh cờ MediaStore của
  Android phải kiểm trên thiết bị.
- Thêm `test/don_bao_ve_test.dart`: quy tắc bảo vệ, số liệu đủ điều kiện dọn và
  thông báo cho các nhánh hủy / một phần / lỗi.
- CHƯA chạy `flutter analyze`, `flutter test` hay build trong phiên sửa này:
  phiên làm việc không có Flutter SDK. Phải chạy lại trên máy có SDK trước khi
  coi các mục trên là hoàn thành, và luồng xóa còn cần bằng chứng trên thiết bị
  với bộ ảnh thử theo docs/29.

## Unreleased — 09/12/2026

### Tài liệu

- Thay README mẫu Flutter bằng tổng quan Cleanify, hướng dẫn chạy và bảng đối chiếu master prompt.
- Bổ sung hướng dẫn agent, đóng góp và bộ tài liệu sản phẩm, kiến trúc, dữ liệu, thuật toán, UX, an toàn dữ liệu, chất lượng và phát hành.
- Bổ sung kế hoạch có dependency, trạng thái task, decision log và danh sách vấn đề cần xác minh.

- Viết sâu 10 tài liệu với đặc tả luồng, ví dụ dữ liệu, thuật toán từng nhánh, test cases và work package; ghi thêm phát hiện ISS-14–19 từ đọc code.

- Thiết kế lại đầu README thành trang giới thiệu sản phẩm: logo sáng/tối, icon CF, poster AI, badge local, bộ UI preview, theme, board tín hiệu AI và brand kit. Giữ phần đối chiếu kỹ thuật trong details.

- Chỉnh logo README sang CF nét tròn lồng nhau theo poster; thêm nền tương ứng cho wordmark sáng/tối để tránh chữ ngà trên trang trắng.

- Đồng bộ lại toàn bộ logo README theo mẫu CF góc cạnh người dùng chọn mới nhất, gồm poster và file ảnh có version để tránh cache; thay thế lựa chọn nét tròn trước đó.

- Bổ sung tab README / Contributing cho preview local, có công cụ render lại từ Markdown nguồn.

- Mở rộng preview thành 8 tab; thêm CODE_OF_CONDUCT.md, SECURITY.md và liên kết từ README.

- Biên soạn Cleanify Project Rulebook 1.0: 16 chương, 48 quy tắc, 5 phụ lục, bản Word và Markdown; tham khảo cách trình bày của papers.docx theo xác nhận người dùng.

- Viết lại Rulebook 1.1 theo văn xuôi: mở rộng lý do, cách áp dụng và hệ quả của cả 48 quy tắc; giảm cấu trúc nhãn checklist trong phần chính, giữ bản 1.0 để đối chiếu.

### Giới hạn

Chỉ cập nhật tài liệu. Chưa có thay đổi code ứng dụng, số đo hiệu năng mới hoặc kết quả test thiết bị trong phiên này. Xem [trạng thái dự án](docs/42-PROJECT-STATUS.md).
