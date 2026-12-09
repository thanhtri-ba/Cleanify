# 18 — Quy tắc gom ảnh và dọn ảnh

## Mục đích và phạm vi

Ghi luật từ mã đang dùng, tách cấu hình thư viện, cấu hình dịch vụ và nhãn UI. Chưa xác nhận độ chính xác của thuật toán bằng một lần chạy mới.

## Thuật ngữ

- **Trùng hoàn toàn:** đề xuất chỉ dùng cho ảnh có nội dung file giống từng byte, được xác minh bằng content hash thích hợp.
- **Gần trùng / tương tự:** có bằng chứng hình ảnh hoặc thời gian; không đồng nghĩa được phép xóa tự động.
- **Cosine:** độ tương đồng vector, không phải xác suất hai ảnh là bản sao.
- **dHash:** perceptual hash trong `PhotoFeatures`; không đồng nhất với PDQ được nhắc trong một số comment cũ.

## Đường chạy đã truy vết

`ScanService.quet()` xin quyền, chặn khi số ảnh vượt 2.000, nạp `DinoEmbedder(useDinoV2: true)`, tái sử dụng cache, lấy thumbnail và Vision trên iOS, rồi tính đặc trưng ảnh chưa có cache. `_gomLai()` chạy `groupPhotosWithReport` trong isolate và dựng `DuplicateGroup` từ kết quả. Ảnh lỗi có thể bị bỏ theo lô; đọc kết quả cần xét số ảnh không đọc được.

Không thấy bước tính content SHA-256 trong `ScanService.quet()` đã đọc. Test `grouping_test.dart` có thể cung cấp `contentHash` trực tiếp, nên test hash của lõi không chứng minh ứng dụng đã tính hash trong luồng thực tế.

## Giá trị cấu hình hiện tại

| Tín hiệu | Mặc định `GroupingConfig` | Khác biệt / chú ý |
| --- | --- | --- |
| Nối ảnh camera liền thời gian | Gap 15 giây, cosine 0,65 | `ScanService.cauHinh` còn áp dụng `nguongMoi` theo mức đang chọn |
| Ảnh màn hình liền thời gian | Gap 30 giây, sàn cosine 0,50 | Không diễn giải là chỉ xét thời gian |
| Phanh trung bình | `meanGuard = 0,55` | Ngăn nối lan giữa cụm |
| Sàn thành viên | `memberFloor = 0,65` | Cắt theo tâm nhóm; ảnh màn hình có ngoại lệ trong `_prune` |
| So cặp ngoài loạt | `anyTimeCosine = 0,94`, cửa sổ 1 giờ | Nền iOS khởi tạo mức 0,90 trước điều chỉnh mức người dùng |
| So cặp rất mạnh | `anyTimeStrongCosine = 0,99` | Có nhánh không giới hạn thời gian; vẫn đọc các gate tại code |
| Giới hạn độ dài loạt | `maxSpan = 10 phút` | Áp dụng tùy nhánh join |
| dHash ảnh màn hình | Khoảng cách 20 bit | Còn có các điều kiện trong screenshotPass |
| Vision | Bật, giới hạn 1,10 | Không chặn theo tín hiệu này khi thiếu vector theo logic hiện tại |
| Số ảnh xét toàn cặp | `exhaustiveLimit = 2000` | Cùng mức chặn hiện tại của dịch vụ |

`SimilarLevel` khai báo Chặt 0,90, Vừa 0,80, Rộng 0,65; `kDefaultSimilarTol = 0,80`. Đây là ngưỡng/nhãn và đầu vào điều chỉnh, không thay thế toàn bộ cấu hình gom. `datNguong()` có thể gọi gom lại trên đặc trưng đã có, khác với chỉ lọc hiển thị như một số comment mô tả.

## Ảnh xoay

`thuXoayAnhLe = true`, `nguongXoay = 0,85`. Có bước thử góc xoay cho ảnh lẻ và có thể thêm ảnh trực tiếp vào nhóm khớp sau khi gom lại. Đây là ngoại lệ quan trọng đối với phanh nhóm; cần đánh giá hồi quy bằng ảnh xoay và ảnh khác cảnh, không khẳng định mọi thành viên luôn thỏa cùng luật join.

## An toàn xóa

`ScanService.xoa()` mặc định bỏ ảnh yêu thích khi `baoVeYeuThich` bật, gọi `PhotoManager.editor.deleteWithIds`, rồi cập nhật theo danh sách trả về. Hàm này chưa trực tiếp lọc `anhBaoVe` trong đoạn đã đọc; cần kiểm mọi caller/UI bảo đảm danh sách bảo vệ không bị gửi xuống. Không coi comment “không bao giờ bị xóa” là bằng chứng kiểm thử.

Các tiêu chí trước khi triển khai thay ngưỡng: tập nhãn tách biệt, số đo trước/sau theo nền tảng, tập ảnh màn hình/camera/xoay/chỉnh sửa và kiểm tra xóa độc lập. Xem [chất lượng](29-QUALITY-AND-ACCEPTANCE.md) và [issues](44-KNOWN-ISSUES.md).
