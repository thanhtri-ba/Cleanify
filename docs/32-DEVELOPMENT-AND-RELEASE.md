# 32 — Môi trường phát triển và phát hành

## Mục đích và phạm vi

Hướng dẫn thao tác local dựa trên cấu hình repository. Các lệnh dưới đây là hướng dẫn, chưa được thực thi trong phiên tài liệu này. Chưa xác minh yêu cầu phát hành hiện hành của các kho ứng dụng.

## Setup

Dart trong `pubspec.yaml` yêu cầu `>=3.12.0 <4.0.0`; dùng Flutter tương thích và kiểm `flutter doctor`. Android cấu hình Java/Kotlin target 17, minSdk là mức lớn hơn giữa Flutter và API 24. iOS project đặt deployment target 16.0.

```bash
flutter doctor
flutter pub get
flutter devices
flutter run -d <device-id>
flutter analyze
flutter test
```

Không xóa hoặc thay model trong `assets/models/` để giảm lỗi setup. Kiểm assets scenes, branding và intro có đủ như pubspec. Chưa có biến môi trường bắt buộc được tìm thấy; chưa cần `.env.example` rỗng.

## Build kiểm tra

```bash
flutter build apk --release
flutter build ios --release --no-codesign
```

Build iOS cần macOS/Xcode và môi trường plugin phù hợp. Bản `--no-codesign` chưa cài đặt/phát hành như một ứng dụng đã ký. `tool/dong_goi_ipa.sh` đóng `Runner.app` vào IPA chưa ký; không thay quy trình ký và phân phối chính thức.

**Android hiện chưa sẵn sàng phát hành:** `applicationId` còn `com.example.cleanify_new`, release dùng `signingConfigs.getByName("debug")`. Cần chốt ID, ký riêng, quản lý khóa ngoài repository và thử build release sau cấu hình. Giữ rules ONNX trong `proguard-rules.pro` khi thay build/R8; kiểm quét trên bản release thật.

## Website riêng

```bash
python3 -m http.server 4173 --directory sites/cleanify-web/dist
```

Đây là server local cho website, không phục vụ backend mobile. Xem [README website](../sites/cleanify-web/README.md). Chưa có nhu cầu Docker cho luồng mobile; không bổ sung container chỉ để đủ danh sách prompt.

## CI đề xuất

Chưa thấy workflow CI trong danh sách file cấu hình đã kiểm. Đề xuất job Flutter analyze/test và kiểm tài liệu trên pull request; build Android trên runner phù hợp; build iOS trên macOS sau khi chốt môi trường. Signing/phát hành dùng secret store, không in khóa hoặc chứng chỉ vào log. Chốt phiên bản Flutter dùng trong CI và môi trường dev, lưu artifact cùng commit/version khi triển khai CI.

## Checklist phát hành

1. Chốt phạm vi và hỗ trợ OS/thiết bị; hoàn thành [release gate](29-QUALITY-AND-ACCEPTANCE.md).
2. Chốt app ID, bundle ID, version/build number và tài nguyên nhận diện.
3. Duyệt quyền truy cập, dữ liệu thu thập/chia sẻ và nội dung thông báo người dùng.
4. Build có signing phù hợp, thử quyền/model/xóa trên bản release với ảnh thử.
5. Lưu artifact, commit, kết quả test và người duyệt; chỉ phát hành theo yêu cầu cụ thể.
6. Chuẩn bị kênh tiếp nhận lỗi và hướng khắc phục. Rollback binary không tự khôi phục ảnh đã xóa hoặc dữ liệu đã migration.

Liên quan: [an toàn dữ liệu](20-SECURITY-AND-DATA-SAFETY.md), [trạng thái](42-PROJECT-STATUS.md).

## Chẩn đoán theo triệu chứng

| Triệu chứng | Kiểm tra có căn cứ | Bằng chứng cần ghi |
| --- | --- | --- |
| Dart SDK không thỏa pubspec | Đọc `flutter --version`, SDK constraint; chọn Flutter tương thích thay vì hạ constraint tùy tiện | Phiên bản Flutter/Dart, lỗi solver |
| Bấm quét rồi lỗi model | Kiểm model asset, đường load file/asset, log ONNX và RAM | Platform, build mode, backend, lỗi đầy đủ đã khử riêng tư |
| Android debug chạy, release lỗi | Kiểm rules R8/ONNX và artifact release thực tế | Cấu hình rules và stack trace release |
| Chọn thêm ảnh không mở bảng | Kiểm quyền hiện tại, manifest và fallback cài đặt | OS/API, permission state trước/sau |
| Quét xong nhưng thiếu nhóm | Kiểm n đọc được, config thực tế, cache, screenshot và ảnh xoay | Dump bằng ảnh thử, không chỉ ảnh chụp màn hình |
| Mở lại thấy nhóm nhưng dọn lỗi | Kiểm snapshot và feature list trước thao tác | TC-RESTORE-01 bằng mock, tránh ảnh thật |
| Website trông khác mobile | Xác định đang chạy HTML trong sites hay Flutter | URL, entrypoint và README tương ứng |

## Quy trình candidate release đề xuất

1. Đóng băng commit candidate và ghi version/build từ pubspec, app/bundle ID, SDK và dependency lockfile.
2. Chạy analyze/test trên candidate; lưu lệnh, exit status và mọi case bị bỏ qua.
3. Build release theo từng nền tảng; kiểm signing thực tế, không suy từ tên file `release`.
4. Cài lên thiết bị mục tiêu; chạy quyền full/limited/denied, cold/warm scan, pause/hủy và xóa bộ ảnh thử.
5. Đối chiếu release gate với requirements; mọi ngoại lệ có người phụ trách chấp thuận và ghi decision log.
6. Tạo bản ghi phát hành gồm commit, artifact, checksum theo quy trình đội ngũ, kết quả kiểm, known issues và cách xử lý sự cố.
7. Chỉ phân phối khi có chỉ dẫn phát hành cụ thể. File IPA chưa ký không được gọi là bản App Store đã sẵn sàng.

Nếu candidate lỗi, giữ kết quả để tái hiện và tạo candidate mới sau sửa; không ghi đè bằng chứng cũ rồi gọi toàn bộ phiên bản “đã test”. Khi đổi schema, rollback phải xem tương thích dữ liệu, không chỉ đưa binary cũ trở lại.
