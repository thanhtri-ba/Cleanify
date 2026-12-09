# 13 — Thiết kế dữ liệu cục bộ

## Mục đích và phạm vi

Mô tả dữ liệu ứng dụng, khác với ảnh gốc thuộc thư viện hệ điều hành. Không có schema SQL hoặc ERD quan hệ server được xác định.

## File lưu trữ đã đối chiếu

Các file sau được lấy trong thư mục Application Support qua `path_provider`:

| File | Nội dung | Nguồn code |
| --- | --- | --- |
| `dac_trung_v1.bin` | Cache đặc trưng theo ID, thời gian, cờ screenshot, embedding, Vision và dHash | `lib/core/feature_cache.dart` |
| `albums.json` | Danh sách album: `id`, `ten`, `tao`, `ids` | `lib/features/album/album_store.dart` |
| `lan_quet.json` | Số liệu và snapshot phiên gần nhất | `lib/features/home/lan_quet.dart` |
| `appearance.txt` | Lựa chọn giao diện | `lib/theme/appearance.dart` |
| `scenery.txt` | Khung cảnh | `lib/theme/paper.dart` |
| `onboarding.txt` | Trạng thái đã xem giới thiệu | `lib/features/onboarding/gioi_thieu.dart` |

## Quan hệ logic

```mermaid
flowchart LR
    AL[Album] -->|Danh sách ID| AS[Asset trong thư viện hệ thống]
    CA[Cache đặc trưng] -->|Khóa ID| AS
    SN[Snapshot lần quét] -->|Ảnh và nhóm theo ID| AS
    SN --> PR[Danh sách ID bảo vệ]
```

ID là tham chiếu đến ảnh bên ngoài app. Album không sao chép ảnh gốc; snapshot không đảm bảo ảnh còn tồn tại hoặc còn quyền truy cập khi mở lại.

## Cache nhị phân

Header 16 byte gồm magic `CLFY`, version, kích thước đầu vào DINO và số bản ghi. `_version` hiện là 6; file mang tên `v1` không có nghĩa schema version 1. Bản ghi giữ ID, thời gian epoch ms, screenshot, các vector và perceptual hash. `contentHash` có trong `PhotoFeatures` nhưng không nằm trong encoder cache đã đọc.

Cache khác magic/version/kích thước model bị bỏ qua; khi không truy cập được ổ đĩa có thể chạy cache trong RAM. Cache được giữ theo asset ID, vì vậy sửa ảnh mà giữ nguyên ID là tình huống phải xác minh invalidation. Việc đọc hỏng giữa file và các giới hạn kích thước dữ liệu cần test thêm.

## Snapshot phiên quét

`ScanService.anhChup()` lưu `tong`, `anh`, `nhom`, `kichThuoc`, `baoVe`. Mỗi ảnh có ID, width, height, type; thành viên nhóm có exact, similarity, byModel, viaOriginal, cosine và Hamming. `LanQuetData` thêm thời điểm và các số tổng hợp.

`ScanSession` có dữ liệu trong RAM, nhưng kết quả từ dịch vụ có đường lưu riêng qua LanQuet. Không diễn giải comment “chỉ RAM” của ScanSession thành toàn ứng dụng không lưu phiên. Danh sách bảo vệ cũng xuất hiện trong snapshot dù comment tại dịch vụ nói sống theo phiên.

## Tính toàn vẹn và thay đổi schema — đề xuất

- Kiểm tra ID còn truy cập được khi dùng lại snapshot; đối chiếu quyền trước thao tác xóa.
- Khi đổi schema JSON: thêm version, quy tắc đọc bản cũ, fallback rõ ràng và test dữ liệu hỏng.
- Khi đổi model/tiền xử lý: đánh giá cache version; không so embedding từ các hệ quy chiếu khác nhau.
- Đánh giá ghi file tạm rồi thay thế để giảm snapshot dang dở; đây chưa phải bảo đảm đã có.
- Cần kiểm tra `Albums.themAnh`: hàm gọi `clear()` trước khi đọc lại `a.ids`, có nguy cơ mất ảnh cũ khi thêm đợt mới.

Xóa cache có thể yêu cầu tính lại đặc trưng; không khôi phục ảnh đã xóa. Xem [an toàn dữ liệu](20-SECURITY-AND-DATA-SAFETY.md), [known issues](44-KNOWN-ISSUES.md).
