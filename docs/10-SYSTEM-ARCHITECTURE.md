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
