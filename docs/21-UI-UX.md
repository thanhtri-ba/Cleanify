# 21 — UI/UX, màn hình và state

## Mục đích và phạm vi

Mô tả UI đang có và tiêu chí thiết kế cần kiểm. Không suy ra một màn đạt yêu cầu chỉ từ tên file.

## Danh sách màn hình

| Khu vực | Source | Vai trò |
| --- | --- | --- |
| Onboarding | `features/onboarding/gioi_thieu.dart` | Chào và giới thiệu; có trạng thái đã xem |
| Trang chủ | `features/home/` | Cổng nền tảng, bắt đầu quét và lần quét gần nhất |
| Thư viện | `features/thuvien/thu_vien_page.dart` | Xem dữ liệu ảnh của dịch vụ |
| Nhóm và chi tiết | `features/nhom/` | So sánh, chọn, bảo vệ và dọn |
| Kết quả | `features/ketqua/ket_qua_page.dart` | Kết quả quét và lựa chọn liên quan |
| Album | `features/album/` | Album nội bộ theo ID ảnh |
| Bộ nhớ | `features/bonho/bo_nho_page.dart` | Hiển thị thông tin dung lượng |
| Cài đặt/cá nhân hóa | `features/caidat/` | Theme, khung cảnh và các tùy chọn |
| Chẩn đoán | `features/chandoan/man_chan_doan.dart` | Hỗ trợ kiểm tra pipeline |
| Video lớn / Ảnh màn hình | `_TrangTrong` trong `main.dart` | Đích điều hướng hiện còn trống |

## Điều hướng và component

`AppDock` gắn navigator key, observer và các page factory trong `main.dart`. `HomeGate` là home của MaterialApp. Onboarding mở sau khi navigator sẵn sàng, có giới hạn thử lại. Khi thay điều hướng cần test back, mở lại tab và vòng đời ScanService dùng chung.

Nguồn thiết kế hiện tại nằm trong `lib/theme/`: `Pal`, `PaperPage`, theme sáng/tối, icon, motion, scan ring và route transition. Thành phần shell nằm trong `features/shell/`. Ưu tiên tái sử dụng các thành phần này; chưa có tài liệu chứng minh token đã đồng bộ với Figma hay một component library bên ngoài.

## State và phản hồi

`PhaQuet` có `chuaQuet`, `dangQuet`, `xong`, `loi`; tạm dừng là cờ riêng. Cần biểu diễn rõ đang đọc thư viện, tính đặc trưng, gom nhóm, quyền limited và số ảnh lỗi. Dữ liệu khôi phục từ lần trước cần có thời điểm để tránh nhầm kết quả mới.

Đề xuất thông điệp theo tác vụ: “Chỉ quét những ảnh bạn đã cho phép”; “Có ảnh không đọc được”; “Chưa có nhóm phù hợp”. Không hiển thị “không có ảnh trùng” khi thực tế quét lỗi hoặc chưa hoàn tất.

## Nguyên tắc tương tác đề xuất

- Hiển thị ảnh đại diện, phạm vi ảnh được chọn và trạng thái bảo vệ trước xác nhận dọn.
- Nút hủy rõ và truy cập được; tránh dùng màu đơn lẻ để phân biệt bảo vệ/xóa.
- Độ giống vector không được diễn đạt như phần trăm chắc chắn có thể xóa.
- Test sáng/tối, cỡ chữ hệ thống lớn, màn nhỏ và nhãn dài; ưu tiên giảm chuyển động theo khả năng nền tảng khi thiết kế thêm.
- Màn còn trống phải có trạng thái trung thực; chưa quảng bá là chức năng video hoàn chỉnh.

Liên quan: [yêu cầu](04-REQUIREMENTS.md), [kiểm thử UI](29-QUALITY-AND-ACCEPTANCE.md), [kiến trúc](10-SYSTEM-ARCHITECTURE.md).

## Đặc tả trạng thái từng màn quan trọng

### Trang chủ và màn quét

| Trạng thái | Nội dung cần hiển thị | Hành động | Điều kiện thoát |
| --- | --- | --- | --- |
| Chưa quét | Mục đích và phạm vi quét, không dùng số liệu giả | Quét ảnh, xem quyền | Người dùng bắt đầu |
| Không có quyền | Giải thích thiếu quyền, không hiển thị “0 ảnh trùng” | Mở cài đặt/thử lại | Quyền thay đổi |
| Limited | Nhãn tập ảnh đã chọn, số ảnh trong phạm vi | Chọn thêm ảnh | Đọc lại trạng thái và quét phù hợp |
| Đang quét | Ảnh vừa đọc, đã duyệt/tổng, trạng thái pause, ước lượng khi đủ mẫu | Pause/resume/hủy | Hoàn tất/hủy/lỗi |
| Kết quả một phần | Số ảnh thành công và chưa đọc được | Xem nhóm, thử lại | Không biến thành đủ nếu chỉ đổi tab |
| Kết quả cũ | Thời điểm phiên, chú thích thư viện có thể thay đổi | Xem, quét lại | Phiên mới hoàn tất |
| Vượt giới hạn | Nêu rõ số ảnh và giới hạn 2.000 | Điều chỉnh quyền hoặc quay lại | Tập hợp lệ, không tự cắt âm thầm |

`conLai` hiện chỉ ước lượng sau ít nhất 12 ảnh và dựa thời gian trôi/daQuet. Chưa có cơ chế loại thời gian pause trong getter này; không khẳng định ETA phản ánh chính xác thời gian tính toán còn lại.

### Màn chi tiết nhóm

Hiển thị vị trí ảnh đang xem, ảnh chọn giữ và trạng thái bảo vệ. Đại diện kỹ thuật là đề xuất ban đầu; cần phân biệt “được đề xuất giữ” với “đã được người dùng bảo vệ”. Nhãn cosine phải có lời giải thích, đặc biệt khi nhân 100 để hiển thị.

Ví dụ nhóm A/B/C, người dùng chọn giữ C: UI cần cập nhật dấu giữ trước khi mở dialog. Nếu B được bảo vệ, xác nhận phải tính số ảnh thực sự đủ điều kiện thay vì vẫn ghi dọn A/B. Sau API trả chỉ A, C và B phải còn trên màn hoặc được đồng bộ lại từ service.

Hiện màn chi tiết có state `_anh` và `_giu` riêng; service cũng có nhóm riêng. Đây là hai nguồn state cần đồng bộ sau xóa một phần, thay ngưỡng hoặc quyền ảnh đổi. Không chỉ kiểm dịch vụ notifyListeners rồi mặc định màn chi tiết tự đúng.

### Hộp xác nhận dọn

Nội dung đề xuất gồm số ảnh đủ điều kiện, số ảnh bị giữ do bảo vệ, ảnh/nhóm bị tác động và hành động quay lại. Không hứa “được chuyển vào mục đã xóa” như một bảo đảm đa nền tảng khi chưa xác nhận hành vi OS. Sau thao tác, phân biệt đã xóa, chưa xóa và hủy hệ thống.

Ví dụ copy đề xuất: “Bạn đang chọn dọn 3 ảnh. 2 ảnh được bảo vệ sẽ được giữ lại. Kiểm tra lựa chọn trước khi tiếp tục.” Con số phải tính từ cùng policy dùng khi gửi API, không tính một lần ở UI rồi bỏ kiểm tại service.

## Checklist tương tác và khả năng truy cập

- Nhãn giữ/bảo vệ có text hoặc semantics, không chỉ icon/màu.
- Khi tăng cỡ chữ, dialog vẫn cuộn/đọc và nút hủy không ra ngoài màn.
- Screen reader đọc được số ảnh, trạng thái chọn và tiến trình theo mức cập nhật hợp lý.
- Khi lỗi hoặc hủy, focus quay về hành động phù hợp; không tự mở lại dialog xóa.
- Thử quay lại từ chi tiết trong khi service có kết quả mới; không giữ một nhóm stale rồi dọn bằng chỉ số cũ.

Các mục này là tiêu chí thiết kế/kiểm thử, chưa có bằng chứng accessibility audit đạt.
