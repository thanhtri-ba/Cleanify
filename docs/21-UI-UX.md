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
