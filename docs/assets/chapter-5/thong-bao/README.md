# Thiết kế thông báo bổ sung TB05–TB14

Tiếp nối TB01–TB04 ở mục 5.9.11. Cùng khung màn hình Cleanify, cùng khổ
1560 × 1900, nhưng **trắng đen**.

Lý do bỏ màu: luận văn in ra thường không có màu, mà bản teal `#35746E` in đen
trắng thì nút chính và nền thẻ xám rơi vào cùng một mức xám, nhìn không ra đâu
là nút. Bảng trắng đen giữ đủ khoảng cách sáng tối giữa các lớp: nút chính gần
đen, thẻ trắng, nền ngoài và dải ảnh ở hai mức xám khác nhau.

Bản teal cũ vẫn dựng lại được: thêm tham số `mau` khi chạy script.

## Nguyên tắc giữ nguyên từ bộ cũ

Không đưa số đo giả vào mẫu. Chỗ cần con số thì để `N`, `M` và nói rõ trong
chính câu thông báo rằng số đó lấy từ phản hồi của hệ điều hành, không phải từ
số mục đã gửi đi. Mẫu không thay thế hộp thoại xác nhận của hệ điều hành.

## Khác với bộ cũ: có ghi trạng thái triển khai

TB01–TB04 được dán nhãn chung "chưa triển khai trên app". Bộ này ghi trạng thái
dưới **từng** mẫu, vì phần lớn đã chạy thật sau các thay đổi ngày 11/12/2026 —
nhưng chạy dưới dạng **thông báo nhanh** (`AppToast`, hiện ở đầu màn hình) hoặc
**trạng thái trong màn hình**, không phải hộp thoại. Tờ thiết kế không được nói
ngược với app.

| Mã | Khi nào hiện | Trạng thái trong app |
| --- | --- | --- |
| TB05 | Quyền ảnh ở chế độ giới hạn | Đã có — thẻ trong màn Thư viện và Cài đặt |
| TB06 | Quay lại app và quyền đã bị thu hồi | Đã có — thông báo nhanh |
| TB07 | Quét xong mà không nhóm nào đạt mức gom hiện tại | Đã có — dòng chữ trong màn Nhóm ảnh, chưa có nút |
| TB08 | Thư viện vượt giới hạn một lần quét | **Đề xuất** — hiện mới chỉ là một dòng chữ lỗi |
| TB09 | Hệ điều hành xác nhận đã xóa | Đã có — thông báo nhanh |
| TB10 | Hệ điều hành chỉ xóa được một phần | Đã có — thông báo nhanh |
| TB11 | Mọi mục đang chọn đều được bảo vệ | Đã có — thông báo nhanh |
| TB12 | Một lần đọc dữ liệu không hoàn tất | Đã có — màn Video lớn và Ảnh màn hình |
| TB13 | Bấm xuất CSV khi phiên quét chưa có dữ liệu | Đã có — thông báo nhanh |
| TB14 | Người dùng dừng phiên quét giữa chừng | **Đề xuất** — hủy quét hiện không báo gì |

Hai mẫu còn là đề xuất (TB08, TB14) là hai khoảng trống thật trong app, không
phải minh họa cho vui.

## Chọn hộp thoại hay thông báo nhanh

Mẫu nào cũng vẽ dạng thẻ cho dễ đọc trên giấy, nhưng dạng dùng thật thì khác
nhau và ghi ở dòng dưới mỗi mẫu:

- **Hộp thoại** cho việc người dùng phải *chọn* — dừng thao tác lại là đúng.
- **Thông báo nhanh** cho việc chỉ *báo kết quả* — chặn màn hình để báo một
  việc đã xong là làm phiền.

Vì vậy TB09, TB10, TB11, TB13 chạy bằng `AppToast` chứ không phải hộp thoại,
dù hình vẽ chúng dưới dạng thẻ.

## Tệp

- `thong-bao-3.png` … `thong-bao-7.png` — mỗi tờ hai mẫu, nối tiếp
  `thong-bao-1.png` (TB01–02) và `thong-bao-2.png` (TB03–04) của bộ cũ.
- `thong-bao-3.html` … `thong-bao-7.html` — bản dựng, mở bằng trình duyệt là
  sửa được chữ rồi chụp lại.
- `thong-bao-chu-thich.json` — mã, loại, điều kiện hiện, tiêu đề, thân và
  trạng thái của từng mẫu.
- `../../../tool/dung_mockup_thong_bao.py` — dựng lại toàn bộ PNG. Cần
  `playwright` kèm Chromium; không có thì mở thẳng tệp HTML và chụp màn hình.

```
python3 tool/dung_mockup_thong_bao.py docs/assets/chapter-5/thong-bao       # trắng đen
python3 tool/dung_mockup_thong_bao.py docs/assets/chapter-5/thong-bao mau   # bản teal
```

Vì bản in không có màu, trạng thái "đề xuất" được đánh dấu bằng **khung viền**
quanh chữ chứ không bằng màu đỏ.
