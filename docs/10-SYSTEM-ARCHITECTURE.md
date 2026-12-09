# 10 — Kiến trúc hệ thống và hợp đồng nền tảng

## Mục đích và phạm vi

Mô tả cấu trúc đang có và hướng phát triển đề xuất. Không xác nhận khả năng chạy production hoặc tương đương chức năng giữa Android và iOS.

## Các lớp thực tế

- `lib/main.dart`: nạp Appearance, Sceneries, Onboarding, LanQuet, Albums; tạo `ScanService`, khôi phục snapshot và gắn điều hướng.
- `lib/features/`: UI theo tính năng, một số kho dữ liệu nằm ngay trong feature.
- `lib/core/scanner/scan_service.dart`: trạng thái quét, đọc ảnh/cache, suy luận, gom lại, kích thước và xóa.
- `lib/core/grouping.dart`: thao tác trên `PhotoFeatures`, trả nhóm theo chỉ số; gom trong isolate từ dịch vụ.
- `lib/core/dino_engine.dart`: tiền xử lý, model ONNX và embedding.
- Host Swift/Kotlin: thông tin dung lượng, kích thước tệp và khả năng riêng nền tảng.

```mermaid
sequenceDiagram
    participant U as Flutter UI
    participant S as ScanService
    participant P as photo_manager
    participant C as FeatureCache
    participant M as DINOv2
    participant G as Grouping isolate
    U->>S: quet()
    S->>P: Xin quyền và đọc tập ảnh
    S->>C: Đọc đặc trưng theo asset ID
    S->>P: Đọc thumbnail ảnh chưa có cache
    S->>M: Tiền xử lý và suy luận
    M-->>S: Embedding
    S->>G: Đặc trưng và cấu hình
    G-->>S: Nhóm theo chỉ số và báo cáo
    S-->>U: notifyListeners()
```

Dữ liệu iOS có thể có thêm feature print Vision; Android không có tín hiệu này. Không dùng chung kết luận chất lượng khi chưa đo riêng nền tảng.

## Tech stack và state

Flutter/Dart, `photo_manager`, `flutter_onnxruntime`, `image`, `path_provider`, `flutter_svg`, `video_player`; phiên bản khai báo và lockfile là nguồn chính. `ScanService` dùng `ChangeNotifier`; Appearance, Albums, LanQuet và các kho tương tự dùng `ValueNotifier`. Chưa có dependency injection framework hoặc database server được xác định trong phạm vi đọc.

## Native bridge hiện tại

Kênh `cleanify_new/vision`:

| Method | Đầu vào / đầu ra | Host đã thấy |
| --- | --- | --- |
| `storage` | Không đối số; map `total`, `free` theo byte | Swift và Kotlin |
| `fileSizes` | List asset ID; map ID → byte | Swift và Kotlin |
| `featurePrints` | List asset ID; map ID → dữ liệu float dạng bytes | Swift; dịch vụ gọi khi iOS |
| `screenshotFlags` | List asset ID; map ID → bool | Kotlin; cần truy vết caller thực tế trước khi khẳng định được dùng trong quét |

Dart còn khai báo `cleanify/file_share` với `shareFile({path})`; chưa thấy handler tương ứng trong hai host đã đọc. Đây là hợp đồng cần xác minh, không phải tính năng đã đạt. Sai kiểu, thiếu plugin và thiếu dữ liệu cần được kiểm thử riêng.

## Đánh giá phương án kiến trúc

| Phương án | Mức phù hợp hiện tại | Đánh đổi |
| --- | --- | --- |
| Ứng dụng đơn, module theo feature | Cao | Ít chi phí vận hành; cần giảm sự tập trung trách nhiệm ở ScanService |
| Modular Monolith có backend | Chưa có nhu cầu server | Chỉ xét nếu thêm nghiệp vụ tập trung; tăng vận hành và bề mặt dữ liệu |
| Microservices | Thấp | Thêm deployment, mạng và quan sát hệ thống khi chưa có bài toán server |
| Clean Architecture | Áp dụng từng ranh giới khi cần | Dễ fake/test nhưng tránh nhân lớp chỉ để đúng mô hình |
| DDD | Chưa cần đầy đủ | Giữ thuật ngữ nhóm/ảnh/bảo vệ nhất quán trước khi thêm domain framework |
| Event-Driven Architecture | Chưa có nhu cầu phân tán | Listener nội bộ hiện tại chưa đồng nghĩa event-driven backend |

**Đề xuất:** giữ xử lý trên thiết bị; khi được giao sửa code, tách truy cập ảnh/model/cache khỏi điều phối theo nhu cầu kiểm thử. Chưa thay kiến trúc trong phiên tài liệu này. Xem [decision log](43-DECISION-LOG.md), [dữ liệu](13-DATA-DESIGN.md) và [quy tắc gom](18-GROUPING-RULES.md).

## Bản đồ trách nhiệm và dependency chi tiết

| Điểm vào | Chịu trách nhiệm | Không nên tự suy ra |
| --- | --- | --- |
| `main()` | Nạp dữ liệu hiển thị trước runApp | Mọi file đọc được hoặc snapshot còn hợp lệ |
| `_CleanifyAppState.initState` | Tạo service dùng chung, phục hồi và page factory | Mỗi tab có phiên scanner độc lập |
| `ScanService.quet` | Quản lý pipeline, nhóm và số liệu | Toàn bộ nghiệp vụ nằm trong hàm thuần dễ unit-test |
| `DinoEmbedder.load/embed/close` | Vòng đời ONNX session/tensor | Chuỗi backend “Core ML” là phép đo toàn bộ operator chạy accelerator |
| `groupPhotosWithReport` | Nhóm và báo cáo trên feature đã cung cấp | Đã kiểm permission, thumbnail hoặc content hash |
| `dungNhom` | Gắn index feature vào AssetEntity và metadata UI | `GroupKind.duplicate` chứng minh byte-identical |
| `LanQuet.save/load` | Snapshot và số liệu | Bản backup ảnh hoặc trạng thái đầy đủ của model |
| `xacNhanDon` | Dialog và gọi service | `true` đồng nghĩa tất cả ảnh đã xóa |

### State machine dịch vụ đang có

```mermaid
stateDiagram-v2
    [*] --> chuaQuet
    chuaQuet --> dangQuet: quet
    xong --> dangQuet: quet lai
    loi --> dangQuet: thu lai
    dangQuet --> xong: hoan tat hoac cuu duoc nhom
    dangQuet --> loi: loi khong cuu duoc ket qua
    dangQuet --> chuaQuet: huy sau vong lap
```

Pause là cờ trực giao với `dangQuet`, không có enum riêng. `buoc` 0/1/2 phục vụ hiển thị tiến trình; điều kiện `daQuet > assets.length * 0.86` có thể đặt `buoc = 2` trước khi toàn bộ ảnh được đọc. Không dùng nhãn pha UI làm bằng chứng bước tính đã hoàn tất.

### Ranh giới bất đồng bộ

- Thumbnail một lô được lấy qua Future.wait; một thao tác lỗi có thể làm lô đi vào catch.
- Tiền xử lý/model và native print có vòng đời riêng, chịu ảnh hưởng khi app ra nền.
- Gom nhận bản sao feature/asset từ service; isolate chỉ trả phân hoạch. Cần giữ snapshot index nhất quán khi áp kết quả.
- `datNguong()` dùng cờ `_dangGom` để tránh gom đồng thời qua đường này; khi sửa điều phối phải đánh giá tương tác quét đang chạy, thay ngưỡng và xóa.
- `finally` đóng model và dọn file cache photo_manager trên Android. Cần kiểm lỗi close/cleanup không che lỗi gốc khi xây test vòng đời.

### Chi tiết tiền xử lý/model

Nguồn hiện tại `dino_engine.dart` cắt vùng vuông giữa ảnh trước resize, khác comment cũ nói co méo ảnh. Tensor NCHW có shape `[batch,3,168,168]`; mỗi kênh chuẩn hóa `(pixel/255 - mean)/std` với mean `[0.485,0.456,0.406]`, std `[0.229,0.224,0.225]`. DINOv2 lấy class token 384 chiều và L2-normalize.

Một tensor 4 ảnh float32 đầu vào có `4*3*168*168*4 = 1.354.752` byte, khoảng 1,29 MiB. Đây chỉ là tensor đầu vào; không phải peak RAM ứng dụng vì còn weights, activations, thumbnail và dữ liệu Dart/native.

iOS thử providers Core ML rồi CPU. Android thử chép model ra file và tạo session từ đường dẫn để tránh một lần cấp phát asset lớn qua Java; lỗi sẽ fallback tạo từ asset. Báo cáo hiệu năng phải ghi đường load thực tế và cold/warm copy, không chỉ tên nền tảng.

## Thiết kế ranh giới đề xuất khi được phép refactor

Không tạo thêm framework ngay. Khi có task sửa cụ thể, có thể tách các hợp đồng tối thiểu:

| Hợp đồng đề xuất | Đầu vào | Đầu ra | Lý do kiểm thử |
| --- | --- | --- | --- |
| Photo access | Quyền, phạm vi, ID | Asset/thumbnail hoặc lỗi phân loại | Fake từ chối quyền, ảnh mất và lỗi từng ảnh |
| Feature extraction | Bytes + metadata | Feature hoặc lỗi | Tách kiểm model khỏi UI |
| Feature repository | ID + fingerprint phiên bản/nội dung | Feature cache hit/miss | Thử ảnh sửa giữ ID và cache hỏng |
| Grouping engine | Feature + config | Phân hoạch + chẩn đoán | Test determinism/biên mà không cần plugin |
| Deletion boundary | ID đã xác nhận + policy | ID xóa được/bị giữ/thất bại | Bảo vệ thống nhất và partial success |

Đây là phác thảo hợp đồng, chưa có các interface tương ứng được tạo. Chỉ chọn tách phần giúp giải quyết SAFE-01/DATA-02 hoặc một nhu cầu đo/test cụ thể, không chia nhiều lớp chỉ để giống kiến trúc tham chiếu.
