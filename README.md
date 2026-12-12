<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/readme/cleanify-wordmark-dark-v3.svg">
  <img src="docs/assets/readme/cleanify-wordmark-light-v3.svg" alt="Cleanify — logo CF" width="340">
</picture>

### Giữ kỷ niệm. Nhẹ thư viện.

Ứng dụng xem lại và dọn thư viện ảnh, với AI xử lý trên thiết bị và giao diện tiếng Việt.

<p>
  <img src="docs/assets/readme/badge-version.svg" alt="Phiên bản 0.1.0+1">
  <img src="docs/assets/readme/badge-flutter.svg" alt="Được xây dựng bằng Flutter">
  <img src="docs/assets/readme/badge-platforms.svg" alt="iOS và Android">
  <img src="docs/assets/readme/badge-ai.svg" alt="DINOv2 trên thiết bị">
  <img src="docs/assets/readme/badge-status.svg" alt="Bản thử nghiệm">
</p>

[Tính năng](#trải-nghiệm-cleanify) · [Giao diện](#giao-diện) · [AI & mô hình](#ai-và-các-tín-hiệu-gom-ảnh) · [Chạy thử](#chạy-thử) · [Tài liệu](#khám-phá-tài-liệu) · [Đóng góp](CONTRIBUTING.md) · [Security](SECURITY.md) · [Ứng xử](CODE_OF_CONDUCT.md)

</div>

![Poster Cleanify — Giữ kỷ niệm. Nhẹ thư viện.](docs/assets/readme/cleanify-poster-v3.png)

> **Đang phát triển · `0.1.0+1`** — Mobile hiện giới hạn tối đa **2.000 ảnh** trong tập được cấp quyền. Hình UI bên dưới được chụp từ bản web trong repository; poster là thiết kế minh họa thương hiệu. Chưa có bản phát hành chính thức được xác nhận.

## Trải nghiệm Cleanify

Những khung hình cùng cảnh, những bản sao và những lần chụp liên tiếp có thể khiến thư viện khó xem lại. Cleanify gợi ý các nhóm ảnh để bạn so sánh, chọn ảnh giữ và quyết định ảnh muốn dọn.

<table>
<tr>
<td width="33%" valign="top">

### Quét và xem nhóm

Trích đặc trưng bằng DINOv2, kết hợp thông tin hình ảnh và thời gian chụp để gợi ý các nhóm cần xem lại.

</td>
<td width="33%" valign="top">

### Chọn điều muốn giữ

Xem ảnh trong nhóm, chọn bản giữ, đánh dấu bảo vệ và kiểm tra lựa chọn trước khi xác nhận dọn.

</td>
<td width="33%" valign="top">

### Một không gian của bạn

Giao diện tiếng Việt, chất giấy ấm, khung cảnh minh họa, chế độ sáng/tối và album lưu cục bộ.

</td>
</tr>
</table>

### Tính năng và mức hỗ trợ

**Có code** nghĩa là tìm thấy triển khai trong repository; vẫn cần kiểm thử trên thiết bị để nghiệm thu. Bản web có đường xử lý riêng, không được dùng thay bằng chứng tính năng native.

| Khả năng | Mobile Flutter | Web trong repository |
| --- | --- | --- |
| Giao diện tiếng Việt | Có code | Có UI |
| Trang chủ, thư viện, bộ nhớ, cài đặt | Có code | Có UI |
| DINOv2 qua ONNX Runtime | Có code | Không dùng pipeline Flutter này |
| Apple Vision feature print | Nhánh iOS | Không áp dụng |
| Quyền thư viện đầy đủ / hạn chế | Có code theo nền tảng | Dùng lựa chọn tệp của trình duyệt |
| Pause / hủy quét | Có code | Có luồng minh họa riêng |
| So sánh và xem nhóm ảnh | Có code | Có UI / luồng riêng |
| Đánh dấu bảo vệ | Có code; cần kiểm mọi đường dọn | Có UI / luồng riêng |
| Xóa ảnh gốc qua API hệ điều hành | Có code, cần nghiệm thu an toàn | Không xóa tệp gốc trên máy |
| Theme sáng/tối và khung cảnh | Có code | Có UI |
| Album và dữ liệu cục bộ | File trong ứng dụng | Có lưu album trên trình duyệt |
| Video lớn / trang công cụ ảnh màn hình | Đích điều hướng còn trống | Không dùng làm bằng chứng mobile đã hoàn thiện |
| Backend, tài khoản, cloud sync | Chưa xác định triển khai | Không phải backend mobile |

## Giao diện

### Bốn góc nhìn, cùng một Cleanify

![Bộ UI Cleanify: Trang chủ, Thư viện, Bộ nhớ và Cài đặt](docs/assets/readme/cleanify-ui-showcase.png)

Bộ hình được dựng từ các màn của `sites/cleanify-web/dist/index.html`. Nội dung trống hoặc số liệu xuất hiện trong hình là trạng thái của bản preview khi chụp, không phải kết quả benchmark hay thư viện thật của người dùng.

### Sáng, tối và những khung cảnh riêng

![Cleanify sáng và tối, chất giấy ấm và khung cảnh minh họa](docs/assets/readme/cleanify-themes.png)

<table>
<tr>
<td align="center" width="33%"><strong>Thư viện</strong><br><br><img src="docs/assets/readme/screens/thuvien-light.png" width="230" alt="UI preview màn thư viện Cleanify"></td>
<td align="center" width="33%"><strong>Cá nhân hóa</strong><br><br><img src="docs/assets/readme/screens/canhanhoa-light.png" width="230" alt="UI preview màn cá nhân hóa Cleanify"></td>
<td align="center" width="33%"><strong>Bộ nhớ</strong><br><br><img src="docs/assets/readme/screens/bonho-light.png" width="230" alt="UI preview màn bộ nhớ Cleanify"></td>
</tr>
</table>

Chi tiết màn hình, trạng thái và tương tác: [UI/UX](docs/21-UI-UX.md).

## AI và các tín hiệu gom ảnh

![DINOv2, Apple Vision, dHash và thời gian trong Cleanify](docs/assets/readme/cleanify-models.png)

Cleanify có một model embedding DINOv2 trong đường quét hiện tại, kết hợp API thị giác và các luật so khớp. dHash và SHA-256 là thuật toán hash, không phải các model AI bổ sung.

| Thành phần | Vai trò | Phạm vi hiện tại |
| --- | --- | --- |
| **DINOv2 Small** | Biểu diễn nội dung ảnh bằng vector 384 chiều để so cosine | Model `dinov2-small.onnx`, chạy qua ONNX Runtime; đầu vào hiện là 168 × 168 |
| **Apple Vision** | Bổ sung feature print để đối chiếu hình ảnh | Nhánh iOS; gate chỉ có ý nghĩa khi có dữ liệu phù hợp |
| **dHash** | Dấu vân tay điểm ảnh cho một số nhánh screenshot | Có trong `PhotoFeatures` và luật gom; không đồng nhất với PDQ |
| **Thời gian chụp** | Cung cấp ngữ cảnh cho các loạt ảnh liên tiếp | Kết hợp gap, cosine, phanh cụm và giới hạn span tùy nhánh |
| **SHA-256 / content hash** | Kiểm chứng trùng nội dung file khi có hash hợp lệ | Lõi có nhận contentHash; chưa thấy bước tính trong đường quét hiện tại |

```mermaid
flowchart LR
    A[Ảnh được cấp quyền] --> B[Cache / Thumbnail]
    B --> C[DINOv2]
    B --> D[dHash]
    A --> E[Vision trên iOS]
    C --> F[Luật gom nhóm]
    D --> F
    E --> F
    F --> G[Xem và chọn ảnh giữ]
    G --> H[Xác nhận trước khi dọn]
```

**Độ giống không phải xác suất trùng ảnh.** Nhóm gợi ý cũng không tự chứng minh mọi thành viên là bản sao có thể xóa. Xem [quy tắc gom chi tiết](docs/18-GROUPING-RULES.md) và [các vấn đề đang mở](docs/44-KNOWN-ISSUES.md).

## Logo, icon và poster

![Bộ nhận diện Cleanify — biểu tượng CF, wordmark và bảng màu](docs/assets/readme/cleanify-brand-kit-v3.png)

Nhận diện README dùng monogram **CF góc cạnh**, theo mẫu biểu tượng trong ảnh người dùng chọn: đen than, giấy ngà và các điểm nhấn dịu. Logo nền sáng dùng chữ đen than; logo nền tối dùng chữ ngà trên nền tối riêng để luôn rõ. Logo và icon ở đây là tài nguyên giới thiệu repository; lần cập nhật này chưa thay launcher icon hoặc giao diện ứng dụng.

| Tài nguyên | File |
| --- | --- |
| Logo cho nền sáng | [Wordmark SVG](docs/assets/readme/cleanify-wordmark-light-v3.svg) |
| Logo cho nền tối | [Wordmark SVG](docs/assets/readme/cleanify-wordmark-dark-v3.svg) |
| App icon CF | [Icon SVG](docs/assets/readme/cleanify-app-icon-v3.svg) |
| Logo sau chỉnh màu | [So sánh sáng/tối](docs/assets/readme/cleanify-logo-preview-v3.png) |
| Poster giới thiệu | [Poster PNG](docs/assets/readme/cleanify-poster-v3.png) |
| Bộ UI | [UI showcase PNG](docs/assets/readme/cleanify-ui-showcase.png) |
| Quy cách và nguồn hình | [Visual assets](docs/assets/readme/README.md) |

## Chạy thử

### Mobile · iOS / Android

Cần Flutter có Dart `>=3.12.0 <4.0.0`, Android SDK hoặc môi trường Xcode phù hợp. iOS project hiện đặt target 16.0; Android minSdk lấy mức lớn hơn giữa Flutter và API 24.

```bash
flutter doctor
flutter pub get
flutter devices
flutter run -d <device-id>
```

Thay `<device-id>` bằng ID trong danh sách thiết bị. Dùng bộ ảnh thử khi kiểm chức năng dọn. Chưa có link tải App Store/Google Play hoặc tài khoản demo để công bố.

### Web preview · chạy local

```bash
python3 -m http.server 4173 --directory sites/cleanify-web/dist
```

Mở **http://localhost:4173**. Đây là bản web riêng để xem giao diện và thử các luồng của trình duyệt, không phải build Flutter Web. Không xóa tệp gốc trên thiết bị. Xem [README web](sites/cleanify-web/README.md).

## Khám phá tài liệu

| Bạn muốn… | Bắt đầu tại |
| --- | --- |
| Tra quy tắc phát triển và vận hành dự án | [Rulebook](docs/45-PROJECT-RULEBOOK.md) · [Bản Word](docs/rulebook/Cleanify-Project-Rulebook-v1.1.docx) |
| Hiểu mục tiêu và phạm vi sản phẩm | [Tổng quan](docs/01-PROJECT-OVERVIEW.md) · [Yêu cầu nghiệp vụ](docs/04-REQUIREMENTS.md) |
| Hiểu cách ứng dụng hoạt động | [Kiến trúc](docs/10-SYSTEM-ARCHITECTURE.md) · [Dữ liệu](docs/13-DATA-DESIGN.md) |
| Tìm hiểu AI và cách gom ảnh | [Quy tắc gom nhóm](docs/18-GROUPING-RULES.md) |
| Đọc thiết kế màn hình và state | [UI/UX](docs/21-UI-UX.md) |
| Đánh giá an toàn và độ chính xác | [An toàn dữ liệu](docs/20-SECURITY-AND-DATA-SAFETY.md) · [Kiểm thử](docs/29-QUALITY-AND-ACCEPTANCE.md) |
| Build, đóng gói hoặc chuẩn bị phát hành | [Development & Release](docs/32-DEVELOPMENT-AND-RELEASE.md) |
| Biết việc đang làm và việc còn thiếu | [Tiến độ](docs/42-PROJECT-STATUS.md) · [Known issues](docs/44-KNOWN-ISSUES.md) |
| Tiếp tục bằng Coding Agent | [AGENTS](AGENTS.md) · [Kế hoạch triển khai](docs/37-IMPLEMENTATION-PLAN.md) |

Toàn bộ tài liệu: [Documentation Index](docs/00-DOCUMENTATION-INDEX.md).

## Lộ trình

- [x] Có source Flutter Android/iOS và các màn hình chính.
- [x] Có đường quét DINOv2 và luật gom nhóm trong source.
- [x] Có bộ tài liệu nghiệp vụ/kỹ thuật và bộ hình giới thiệu README.
- [ ] Chốt MVP, thiết bị mục tiêu và tiêu chí chất lượng.
- [ ] Xác minh và xử lý các vấn đề bảo vệ ảnh, xóa một phần và phục hồi phiên.
- [ ] Chuẩn hóa khái niệm exact/hash và kiểm thử xuyên UI → service → hệ điều hành.
- [ ] Đo chất lượng trên tập ảnh độc lập, benchmark cold/warm trên thiết bị.
- [ ] Hoàn thiện signing, CI và kiểm tra bản release trước phát hành.

Checkbox “có source” không thay nghiệm thu tính năng. Task và dependency chi tiết ở [Implementation Plan](docs/37-IMPLEMENTATION-PLAN.md).

## Đóng góp và theo dõi

Xem [CONTRIBUTING](CONTRIBUTING.md), [Code of Conduct](CODE_OF_CONDUCT.md), [Security](SECURITY.md), [CHANGELOG](CHANGELOG.md) và [quy tắc dành cho agent](AGENTS.md). Khi báo lỗi, ghi nền tảng, phiên bản, thao tác tái hiện và kết quả mong đợi; dùng ảnh thử khi cần cung cấp dữ liệu.

[Repository trên GitHub](https://github.com/thanhtri-ba/Cleanify) · [Issues](https://github.com/thanhtri-ba/Cleanify/issues) · [Lịch sử thay đổi](CHANGELOG.md)

## Giấy phép

Chưa tìm thấy file `LICENSE` của Cleanify trong repository khi cập nhật README. Chủ dự án cần chọn giấy phép trước khi công bố quyền sử dụng/phân phối. Ví dụ AGPLv3 và Discord trong README Immich là tham khảo bố cục, không phải giấy phép hay kênh cộng đồng của Cleanify.

---

<details>
<summary><strong>Chi tiết đối chiếu dự án, setup và bộ tài liệu</strong></summary>

## Phạm vi và tính năng

Đối tượng sử dụng dự kiến là người muốn xem xét các ảnh tương tự trước khi dọn thư viện cá nhân. Chân dung người dùng, mô hình kinh doanh và phạm vi MVP chính thức cần được xác nhận.

| Hạng mục | Hiện trạng trong repository |
| --- | --- |
| Mobile | Có cấu hình Android và iOS; iOS deployment target hiện là 16.0 |
| Quét ảnh | Xin quyền qua `photo_manager`, đọc ảnh, trích đặc trưng và gom nhóm |
| Quyền hạn chế | Có nhận biết trường hợp người dùng chỉ cấp quyền cho tập ảnh đã chọn |
| Gom nhóm | Có DINOv2, dấu vân tay ảnh, thông tin thời gian và nhánh Apple Vision trên iOS |
| Dọn ảnh | Có gọi API xóa ảnh thật; mặc định bảo vệ ảnh yêu thích, có thể thay đổi thiết lập |
| Lưu cục bộ | Có cache đặc trưng, phiên quét, album và các thiết lập giao diện |
| UI | Có onboarding, trang chủ, thư viện, nhóm ảnh, bộ nhớ, cài đặt và chẩn đoán |
| Video lớn / Ảnh màn hình | Hai đích điều hướng trong `lib/main.dart` còn là trang trống; không đồng nghĩa pipeline chưa xử lý phân loại ảnh màn hình |
| Web | Có website riêng tại `sites/cleanify-web`, README riêng mô tả dữ liệu minh họa |
| Backend / tài khoản | Chưa thấy dịch vụ backend, API server hoặc luồng đăng nhập trong mã nguồn đã đối chiếu |

### Giới hạn cần biết

- `ScanService.gioiHanAnh` hiện là **2.000 ảnh**. Khi tập ảnh được cấp quyền vượt giới hạn, luồng quét báo lỗi; không tự quét toàn bộ thư viện lớn.
- Khi quyền ảnh bị hạn chế, kết quả chỉ phản ánh tập ảnh được phép truy cập.
- Có code xử lý riêng cho từng nền tảng; cần kiểm chứng trên thiết bị thật trước khi công bố mức hỗ trợ hoặc hiệu năng.
- Kết quả gom tương tự là gợi ý để người dùng kiểm tra. Chưa có báo cáo chất lượng độc lập hay cam kết thời gian quét trong README này.
- Xóa ảnh trong bản mobile tác động đến thư viện thật. Kiểm tra luồng xóa bằng bộ ảnh thử; khả năng phục hồi phụ thuộc hệ điều hành và ứng dụng quản lý ảnh.

## Chạy dự án

### Yêu cầu

- Flutter có Dart thỏa `>=3.12.0 <4.0.0` theo [pubspec.yaml](pubspec.yaml).
- Android SDK và thiết bị/emulator cho Android.
- macOS, Xcode và môi trường iOS do `flutter doctor` kiểm tra nếu chạy iOS.
- Ưu tiên thiết bị thật có ảnh thử để đánh giá quyền truy cập, model và thao tác xóa.

Từ thư mục gốc repository:

```bash
flutter doctor
flutter pub get
flutter devices
flutter run -d <device-id>
```

`<device-id>` được thay bằng ID từ `flutter devices`. Giữ model `assets/models/dinov2-small.onnx` và các thư mục assets được khai báo trong `pubspec.yaml` để Flutter đóng gói tài nguyên.

Chưa thấy cấu hình biến môi trường bắt buộc cho luồng mobile hiện tại. Không cần tạo API key để làm theo hướng dẫn này.

### Website riêng

```bash
cd sites/cleanify-web
python3 -m http.server 4173 --directory dist
```

Mở `http://localhost:4173`. Xem [README website](sites/cleanify-web/README.md) để biết phạm vi mô phỏng; website này không phải bản build Flutter Web của ứng dụng mobile.

### Sử dụng mobile

1. Mở ứng dụng, hoàn tất màn giới thiệu và cấp quyền truy cập ảnh.
2. Bắt đầu quét tập ảnh thử nằm trong giới hạn hiện tại.
3. Xem các nhóm và kiểm tra từng ảnh trước khi chọn dọn.
4. Xác nhận thao tác xóa; kiểm tra kết quả trong ứng dụng và thư viện hệ thống.

## Kiến trúc và dữ liệu

Hiện tại là ứng dụng mobile với mã Dart tổ chức theo tính năng, dùng native bridge cho các khả năng riêng của hệ điều hành. `ScanService` kế thừa `ChangeNotifier`; các kho dữ liệu và thiết lập còn sử dụng `ValueNotifier`. Chưa có căn cứ để gọi đây là triển khai Clean Architecture hoặc hệ microservices.

```mermaid
flowchart TD
    UI[Flutter UI theo tính năng] --> SCAN[ScanService / ScanSession]
    SCAN --> PM[photo_manager]
    PM --> LIB[Thư viện ảnh được cấp quyền]
    SCAN --> CACHE[FeatureCache cục bộ]
    SCAN --> MODEL[DINOv2 / ONNX Runtime]
    SCAN --> NATIVE[Native bridge Android / iOS]
    SCAN --> GROUP[Luật gom nhóm]
    GROUP --> UI
    UI --> STORE[Album / phiên quét / thiết lập cục bộ]
```

| Thành phần | Công nghệ / nơi đối chiếu |
| --- | --- |
| Giao diện | Flutter, `lib/features/`, `lib/theme/` |
| Điều phối quét | `lib/core/scanner/scan_service.dart`, `scan_session.dart` |
| Suy luận model | `flutter_onnxruntime`, `lib/core/dino_engine.dart` |
| Gom nhóm | `lib/core/grouping.dart`, các bộ hỗ trợ trong `lib/core/scanner/` |
| Truy cập thư viện | `photo_manager` |
| Lưu dữ liệu | `path_provider`, file JSON và cache nhị phân |
| Native | Swift tại `ios/Runner/`, Kotlin tại `android/app/src/main/kotlin/` |

Album ứng dụng lưu danh sách ID ảnh trong `albums.json`; cache đặc trưng dùng `dac_trung_v1.bin` trong thư mục hỗ trợ ứng dụng. Đây không phải bản sao lưu ảnh gốc. Chưa có schema database server hoặc ERD quan hệ để mô tả.

**Đề xuất kiến trúc:** tiếp tục mô hình ứng dụng xử lý trên thiết bị, làm rõ ranh giới UI → điều phối → thuật toán → truy cập nền tảng trước khi cân nhắc backend. Microservices và Event-Driven Architecture chưa có nhu cầu được xác nhận; DDD hoặc Clean Architecture chỉ nên áp dụng ở mức giúp kiểm thử và bảo trì thực tế. Quyết định chính thức cần ghi trong Decision Log sau khi thống nhất yêu cầu.

## Cấu trúc repository

```text
lib/
  main.dart               Điểm khởi động và điều hướng chung
  core/                   Model, cache, thuật toán và tích hợp nền tảng
    scanner/              Điều phối, phiên quét, tiến độ, chẩn đoán
    platform/             Native bridge và thông tin thiết bị
  features/               Các màn hình và dữ liệu theo tính năng
  theme/                  Theme, thành phần hiển thị và chuyển động
android/                  Android host và Kotlin
ios/                      iOS host và Swift
assets/                   Model, branding, khung cảnh và video giới thiệu
test/                     Unit test và widget test
test-data/                Bộ ảnh thử, hướng dẫn, kết quả mong đợi
tool/                     Đánh giá gom nhóm và script đóng gói iOS
sites/cleanify-web/        Website riêng, có README riêng
```

Các file `.bak` là bản sao lưu nằm trong repository; không dùng chúng làm nguồn xác định hành vi hiện tại.

## Kiểm tra và đánh giá

Các lệnh kiểm tra dành cho thay đổi code:

```bash
flutter analyze
flutter test
```

Các test hiện có bao phủ luật gom nhóm (`test/grouping_test.dart`) và một số hành vi bố cục/điều hướng (`test/ui_layout_test.dart`, `test/navigation_test.dart`). Chúng chưa thay thế kiểm tra tích hợp quyền ảnh, native bridge, hiệu năng model và xóa ảnh trên thiết bị thật.

Đánh giá thuật toán bằng đặc trưng đã trích:

```bash
dart run tool/eval_grouping.dart dump.json
```

Xem [hướng dẫn công cụ đánh giá](tool/README.md) về định dạng dump và cách đo cặp đúng, bỏ sót, ghép sai. Chọn ngưỡng và đánh giá cuối cùng cần dùng các tập dữ liệu tách biệt.

[test-data/cleanify-scan/HUONG-DAN.txt](test-data/cleanify-scan/HUONG-DAN.txt) mô tả bộ 24 ảnh tổng hợp và kết quả SHA-256 mong đợi. Hướng dẫn đó có bước thao tác qua localhost; cần đối chiếu riêng khi dùng bộ ảnh để thử mobile. Kết quả mong đợi của dữ liệu thử chưa phải bằng chứng ứng dụng đã đạt kết quả đó.

**Các phiên bổ sung tài liệu:** chỉ đối chiếu mã nguồn và tài liệu; đã kiểm liên kết Markdown và diff, chưa chạy `flutter analyze`, `flutter test`, build hoặc thử thiết bị. Không thay đổi code ứng dụng.

## Đối chiếu bộ tài liệu

Prompt đề xuất 45 tài liệu trong `docs/` cùng các file quản trị ở thư mục gốc. Khi bắt đầu đối chiếu, README còn là mẫu Flutter và chưa có bộ tài liệu quản trị. Hiện đã bổ sung `AGENTS.md`, `CONTRIBUTING.md`, `CHANGELOG.md` cùng 14 tài liệu trong `docs/`. Xem [mục lục tài liệu](docs/00-DOCUMENTATION-INDEX.md) và [trạng thái dự án](docs/42-PROJECT-STATUS.md). Chưa tạo `.env.example` vì chưa xác định biến môi trường bắt buộc.

Bảng dưới giữ số thứ tự của prompt để truy vết cách gộp. Các tài liệu được nêu đã được tạo theo cấu trúc này; nội dung yêu cầu và kế hoạch trong đó vẫn cần được duyệt trước khi triển khai code.

| Nhóm trong prompt | Đề xuất tài liệu | Lý do / nội dung cần bổ sung |
| --- | --- | --- |
| 00 | `docs/00-DOCUMENTATION-INDEX.md` | Cần khi có nhiều tài liệu; chỉ liên kết tài liệu thực sự tồn tại |
| 01–03 | Gộp thành `docs/01-PROJECT-OVERVIEW.md` | Tầm nhìn, người dùng, mục tiêu và nghiệp vụ liên quan chặt chẽ; cần xác nhận trước |
| 04–09 | Gộp thành `docs/04-REQUIREMENTS.md` | Phạm vi MVP, tính năng, user stories, use cases, user flow và yêu cầu phi chức năng có tiêu chí đo được |
| 10–12, 19 | Gộp thành `docs/10-SYSTEM-ARCHITECTURE.md` | Kiến trúc, tech stack, cấu trúc và luồng dữ liệu; đối chiếu cả native bridge |
| 13–14 | Gộp thành `docs/13-DATA-DESIGN.md` | Mô tả file/cache, ID ảnh, vòng đời và migration; chưa cần ERD quan hệ riêng |
| 15–17 | Gộp vào tài liệu kiến trúc và bảo mật | Ghi hợp đồng native bridge và quyền hệ điều hành; API server, đăng nhập, RBAC chờ nhu cầu xác nhận |
| 18 | `docs/18-GROUPING-RULES.md` | Cần riêng vì thuật toán, ngưỡng, bảo vệ ảnh và tính đúng đắn khi xóa là nghiệp vụ cốt lõi |
| 20, 36 | Gộp thành `docs/20-SECURITY-AND-DATA-SAFETY.md` | Quyền ảnh, dữ liệu chẩn đoán, lưu trữ, xóa và phục hồi; phân biệt cache với backup ảnh |
| 21–26 | Gộp thành `docs/21-UI-UX.md` | Danh sách màn hình, điều hướng, theme, component và state; ghi rõ các màn còn trống |
| 27–28 | `CONTRIBUTING.md` | Quy ước code, xử lý lỗi và quy trình review; tránh lặp quy tắc ở nhiều nơi |
| 29–31, 40 | Gộp thành `docs/29-QUALITY-AND-ACCEPTANCE.md` | Test, chất lượng gom nhóm, hiệu năng, logging và acceptance criteria cần chung bằng chứng |
| 32–35 | Gộp thành `docs/32-DEVELOPMENT-AND-RELEASE.md` | Setup, build, ký ứng dụng, CI và phát hành mobile; Docker chưa cần cho luồng hiện tại |
| 37–39 | Gộp thành `docs/37-IMPLEMENTATION-PLAN.md` | Roadmap, dependency và task nhỏ có deliverables/Definition of Done |
| 41, 44 | Gộp thành `docs/44-KNOWN-ISSUES.md` | Theo dõi hạn chế, rủi ro, mức ảnh hưởng và hướng xử lý |
| 42 | Giữ `docs/42-PROJECT-STATUS.md` riêng | Nguồn tiến độ chính sau khi được tạo; không suy ra hoàn thành chỉ từ việc có code |
| 43 | Giữ `docs/43-DECISION-LOG.md` riêng | Ghi quyết định kiến trúc và ngoại lệ khi dự án đã có code trước bộ tài liệu |
| File gốc | Bổ sung `AGENTS.md`, `CONTRIBUTING.md`, `CHANGELOG.md` | Tách hướng dẫn agent, quy trình đóng góp và lịch sử thay đổi |
| `.env.example` | Chưa cần ở luồng hiện tại | Chỉ tạo khi có biến cấu hình thực tế; không tạo file rỗng để đủ danh sách |

### Điểm cần làm rõ trước khi chốt yêu cầu

- MVP ưu tiên iOS, Android hay cả hai; thiết bị và phiên bản OS nào phải hỗ trợ?
- “Trùng hoàn toàn”, “gần trùng” và “cùng cảnh” có tiêu chí nghiệp vụ nào; mức ghép sai và bỏ sót chấp nhận được là bao nhiêu?
- Giới hạn ảnh, thời gian quét, RAM và dung lượng cache mục tiêu là bao nhiêu?
- Có cần tài khoản, đồng bộ, backend, thanh toán hoặc telemetry không?
- Website tiếp tục là bản minh họa hay sẽ xử lý thư viện ảnh thật?

Có điểm lệch cần xác minh: comment của `scan_mode.dart` nhắc MobileNetV3/PDQ/SHA-256, trong khi luồng `ScanService.quet()` hiện khởi tạo `DinoEmbedder(useDinoV2: true)`. Không dùng riêng comment để khẳng định pipeline đang chạy; cần truy vết và đo trên từng nền tảng trước khi viết đặc tả thuật toán chính thức.

Prompt yêu cầu chưa viết code trước khi thống nhất kế hoạch, nhưng repository đã có ứng dụng. Lần cập nhật này chỉ bổ sung tài liệu. Hiện trạng này đã được ghi nhận trong [Decision Log](docs/43-DECISION-LOG.md), không mô tả dự án như đang bắt đầu từ đầu.

### Tham chiếu để nghiên cứu tiếp

Prompt nêu [Immich repository](https://github.com/immich-app/immich) và [Immich documentation](https://docs.immich.app/). Đây là đầu vào cho bước nghiên cứu tiếp theo; lần bổ sung README này chưa thực hiện đánh giá các nguồn đó. Chỉ nên áp dụng cách tổ chức tài liệu và kiến trúc phù hợp sau khi đối chiếu với ứng dụng xử lý trên thiết bị hiện tại.

## Roadmap đề xuất

Các bước sau thích nghi Phase 0–13 trong prompt với repository đã có code. Bảng này không phải bằng chứng hoàn thành phase; riêng task soạn bộ tài liệu DOC-01 được theo dõi trong file trạng thái.

| Thứ tự / Phase | Công việc và đầu ra | Điều kiện chuyển bước |
| --- | --- | --- |
| 1 / 0–1 | Xác nhận người dùng, MVP, định nghĩa nhóm ảnh và yêu cầu phi chức năng; tạo overview và requirements | Phạm vi, giả định và acceptance criteria được người phụ trách thống nhất |
| 2 / 2–3 | Truy vết pipeline Dart/native, dữ liệu và UX; tạo architecture, data design, grouping rules, UI/UX, decision log | Tài liệu khớp code; mọi lệch hoặc tính năng chưa làm được ghi rõ |
| 3 / 4 | Chuẩn hóa setup, hướng dẫn đóng góp, trạng thái dự án và quy trình kiểm tra | Môi trường mới chạy được hướng dẫn; ghi lại kết quả kiểm tra thực tế |
| 4 / 5–9 | Lập task cho phần còn thiếu theo MVP đã duyệt; backend/auth chỉ đưa vào khi có nhu cầu | Mỗi task có ID, dependency, file ảnh hưởng, test và Definition of Done; kế hoạch được phê duyệt trước khi sửa code |
| 5 / 10–11 | Đánh giá thuật toán trên tập độc lập, thử quyền ảnh/xóa/hủy quét, đo hiệu năng thiết bị | Có bằng chứng đạt các ngưỡng đã thống nhất và xử lý lỗi quan trọng |
| 6 / 12–13 | Tài liệu ký/phát hành, CI, quyền riêng tư, recovery và bảo trì | Kiểm tra release trên nền tảng mục tiêu; có người chịu trách nhiệm và quy trình xử lý sự cố |

Trong [docs/42-PROJECT-STATUS.md](docs/42-PROJECT-STATUS.md), mỗi task dùng ID duy nhất và trạng thái `TODO`, `IN_PROGRESS`, `IN_REVIEW`, `BLOCKED` hoặc `COMPLETED`. Mỗi phiên ghi công việc, file thay đổi, lệnh kiểm tra và kết quả thật, vấn đề còn mở, quyết định mới và bước tiếp theo.

## Quy tắc làm việc tiếp theo

- Đọc README, `AGENTS.md` nếu đã có và tài liệu liên quan trước khi thay đổi.
- Xác định phạm vi, file ảnh hưởng và kế hoạch; phân biệt yêu cầu đã xác nhận với đề xuất.
- Không tự đổi kiến trúc hoặc thêm tính năng ngoài phạm vi được giao.
- Không đưa khóa, mật khẩu hoặc dữ liệu ảnh cá nhân vào source và dump chẩn đoán dùng để chia sẻ.
- Khi sửa code, kiểm tra phù hợp với thay đổi; ghi rõ lệnh chưa chạy hoặc bị chặn.
- Chỉ đánh dấu task hoàn thành khi có bằng chứng đạt acceptance criteria; cập nhật tài liệu tiến độ và quyết định tương ứng.


</details>

<div align="center">

**Cleanify — Giữ kỷ niệm. Nhẹ thư viện.**

Xây dựng bằng Flutter · Giao diện tiếng Việt · Xử lý ảnh trên thiết bị

</div>
