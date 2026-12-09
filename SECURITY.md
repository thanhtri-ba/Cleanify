# Security — Báo cáo vấn đề an toàn

## Phạm vi

Cleanify truy cập thư viện và có chức năng xóa ảnh thật trên mobile. Các vấn đề ưu tiên gồm bỏ qua bảo vệ ảnh, xóa ngoài lựa chọn đã xác nhận, sử dụng quyền không đúng phạm vi, lộ ảnh/đặc trưng qua báo cáo và lỗi phục hồi dẫn đến thao tác sai dữ liệu.

Phiên bản khai báo hiện tại là `0.1.0+1`, đang thử nghiệm. Chưa có cam kết thời hạn hỗ trợ, phản hồi sự cố hoặc danh sách bản production được hỗ trợ.

## Cách báo cáo

Dự án chưa công bố email an toàn hoặc một kênh nhận lỗ hổng riêng đã được xác nhận. Nếu vấn đề chứa dữ liệu riêng tư hoặc cách khai thác, chỉ gửi thông báo công khai tối thiểu để đề nghị người quản lý bố trí kênh riêng; chưa đăng ảnh, dump, khóa hoặc hướng khai thác chi tiết vào issue công khai.

Với lỗi có thể mô tả an toàn, báo cáo nên gồm:

1. Phiên bản/commit, nền tảng, OS, loại thiết bị và build mode.
2. Đường thao tác: thư viện, chi tiết nhóm, mở lại phiên hay tác vụ khác.
3. Quyền ảnh full/limited, lựa chọn bảo vệ/favorite và ảnh được chọn giữ.
4. Bước tái hiện bằng dữ liệu giả, kết quả mong đợi và thực tế.
5. Phạm vi ảnh hưởng: sai giao diện, dữ liệu không lưu, ảnh thực sự bị xóa hay nghi ngờ lộ dữ liệu.
6. Log đã khử thông tin cá nhân, nếu cần; phân biệt đọc code, mock test và thử thiết bị thật.

## Nếu nghi ngờ xóa nhầm

Dừng dọn thêm; kiểm thư viện và khả năng phục hồi trên thiết bị. Không coi cache hoặc snapshot Cleanify là backup ảnh. Không thử lại lỗi trên ảnh cá nhân để thu bằng chứng; ưu tiên bộ ảnh tổng hợp hoặc fake API. Khả năng khôi phục phụ thuộc tình trạng ảnh và hệ điều hành, chưa có cơ chế phục hồi ảnh gốc riêng trong app.

## Nguyên tắc xử lý

Người quản lý cần phân loại tác động, tái hiện an toàn, đánh giá các đường gọi cùng chức năng và ghi test hồi quy trước khi đóng vấn đề. Không đánh dấu xử lý xong chỉ vì thay thông báo UI. Chưa có chương trình bug bounty hoặc mức thưởng được công bố.

Chi tiết ranh giới dữ liệu và runbook: [Security & Data Safety](docs/20-SECURITY-AND-DATA-SAFETY.md). Vấn đề đã biết: [Known Issues](docs/44-KNOWN-ISSUES.md). Quy trình phát hành: [Development & Release](docs/32-DEVELOPMENT-AND-RELEASE.md).
