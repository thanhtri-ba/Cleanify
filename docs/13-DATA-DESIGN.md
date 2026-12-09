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

## Data dictionary và hợp đồng đọc/ghi

### Album

| Trường | Kiểu JSON hiện có | Ý nghĩa / ràng buộc cần kiểm |
| --- | --- | --- |
| `id` | string | Được tạo từ microsecondsSinceEpoch; chưa phải ID server |
| `ten` | string | Tên hiển thị; chưa có chuẩn tên trống/trùng trong tài liệu yêu cầu |
| `tao` | string ISO-8601 | Ngày tạo album; parse lỗi làm bản ghi bị bỏ |
| `ids` | array string | Tham chiếu asset; không chứa ảnh gốc |

Ví dụ dữ liệu minh họa hợp dạng hiện tại:

```json
[{"id":"album-demo-1","ten":"Đi biển","tao":"2026-12-09T09:00:00+07:00","ids":["asset-A","asset-B"]}]
```

`Albums.load()` parse danh sách và bỏ album không đọc được qua `Album.fromJson`. Khi cả file không parse được, catch hiện không báo lỗi lên UI. Khi đánh giá an toàn dữ liệu cần phân biệt “app mở được” với “album cũ còn nguyên”.

### Phiên quét gần nhất

Envelope `LanQuetData` gồm `tong`, `trong`, `bytes`, `baoVe` là số nguyên, `thoiGian` là ISO-8601; `phien` tùy chọn để đọc dữ liệu cũ. `baoVe` ở envelope là **số lượng**, còn `phien.baoVe` là **danh sách ID**. Không dùng hai trường cùng tên thay thế nhau.

```json
{
  "tong": 2,
  "trong": 1,
  "bytes": 2048,
  "baoVe": 1,
  "thoiGian": "2026-12-09T09:00:00+07:00",
  "phien": {
    "tong": 2,
    "anh": [
      {"id":"asset-A","w":3000,"h":2000,"t":1},
      {"id":"asset-B","w":3000,"h":2000,"t":1}
    ],
    "nhom": [{"kind":"duplicate","items":[
      {"id":"asset-A","exact":false,"sim":100.0,"model":true,"goc":false,"cos":1.0,"ham":null},
      {"id":"asset-B","exact":false,"sim":98.0,"model":true,"goc":false,"cos":0.98,"ham":null}
    ]}],
    "kichThuoc":{"asset-A":2048,"asset-B":2048},
    "baoVe":["asset-A"]
  }
}
```

Đây là ví dụ schema với ID giả, không phải fixture đã chạy. `trong`/`bytes` là số tổng hợp theo getter hiện tại, chưa trừ toàn bộ chính sách bảo vệ; không được gọi là cam kết số ảnh/số byte chắc chắn được dọn.

### Dữ liệu bị thiếu khi khôi phục

`khoiPhuc()` dựng `_anh`, `_kichThuoc`, nhóm và `anhBaoVe`, nhưng không nạp `_dacTrung` từ snapshot. `_dacTrung` cần cho gom lại và cho xóa theo index. `xoa()` hiện remove cả `_anh[i]` và `_dacTrung[i]`; khi `_anh` được phục hồi còn `_dacTrung` rỗng, đường xóa có nguy cơ truy cập index không tồn tại sau khi hệ thống đã xóa ảnh. Đây là tình huống cần tái hiện bằng fixture/mocked API trước thử ảnh thật.

Hợp đồng đề xuất: snapshot phục vụ hiển thị; các thao tác cần feature chỉ chạy khi đã tái tạo dữ liệu cần thiết hoặc có cách cập nhật không phụ thuộc index feature. Không viết rằng mở lại đã khôi phục đầy đủ phiên tính toán.

## Định dạng cache theo byte

Các số trong ByteData không chỉ định endian dùng mặc định big-endian; riêng vector float được ghi/read little-endian. Bảng sau mô tả encoder hiện tại, không phải định dạng portable đã version hóa độc lập.

| Thành phần | Số byte |
| --- | --- |
| Header: magic/version/dinoSize/count | 4 trường uint32 = 16 |
| ID | uint16 độ dài + từng codeUnit ghi thành byte |
| Thời gian | int64 epoch milliseconds |
| Screenshot | uint8 |
| Embedding | uint32 số float + N × float32 little-endian |
| Vision | uint32 số float + V × float32 little-endian |
| dHash | uint16 độ dài + H byte |

Kích thước bản ghi xấp xỉ `25 + idByteLength + 4*N + 4*V + H`. Với N=384, V=2048, H=32, riêng nội dung bản ghi khoảng 9.785 byte cộng ID; 2.000 ảnh khoảng 19,6 MB hệ thập phân, chưa tính map/vector/object trong RAM và file model. V là độ dài tùy đầu ra Vision, không cam kết luôn 2048.

ID được ghi từ codeUnits, không qua UTF-8; giới hạn uint16 và Unicode cần đánh giá nếu thay nguồn ID. Không thay encoding mà giữ cùng version cache.

## Ma trận vòng đời dữ liệu

| Sự kiện | Ảnh gốc | Cache | Snapshot/album | Xử lý cần nghiệm thu |
| --- | --- | --- | --- | --- |
| Quét lại cùng thư viện | Không đổi | Tái dùng ID cũ | Phiên mới có thể thay phiên trước | Đo warm cache và kết quả không lệch |
| Sửa ảnh giữ ID | Thay nội dung | Nguy cơ feature cũ | ID vẫn tồn tại | Invalidate theo chính sách được chốt |
| Thu hẹp quyền | Không đổi | retain có thể bỏ ID ngoài tập hiện tại khi quét | Có thể còn tham chiếu cũ | Không báo mất ảnh gốc; revalidate |
| Xóa qua hệ thống ngoài app | Bị xóa/di chuyển theo OS | Chưa tự biết nếu chưa đối chiếu | Có thể stale | Không crash khi mở thumbnail/dọn |
| Xóa cache trong app | Không đổi | Các entry bị bỏ khi ghi thành công | Không đồng nghĩa xóa album/phiên | Lần quét sau tính lại; đo disk thực tế |
| Gỡ/cài lại app | Do OS/thư viện quản lý | Không cam kết còn | Không có sync đã xác định | Không hứa phục hồi album nội bộ |

## Kế hoạch migration đề xuất có thể review

1. Chụp fixture các schema đang hỗ trợ bằng ID giả.
2. Thêm schema version JSON trong task được duyệt; định nghĩa đường đọc dữ liệu chưa có version.
3. Parse vào cấu trúc tạm, validate kiểu/ràng buộc và ID tham chiếu trước thay state đang hoạt động.
4. Ghi ra file tạm cùng thư mục, hoàn tất ghi rồi thay file đích theo khả năng nền tảng; test lỗi giữa các bước.
5. Khi không đọc được, bảo toàn file lỗi để phục vụ khôi phục nội bộ theo chính sách dữ liệu; không tự upload.
6. Với cache không tương thích có thể bỏ và tính lại; với album do người dùng tạo cần ưu tiên giữ dữ liệu thay vì xử lý như cache tái tạo được.
