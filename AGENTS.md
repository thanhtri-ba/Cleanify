# Hướng dẫn dành cho Coding Agent

## Phạm vi

Áp dụng cho toàn bộ repository Cleanify. Đọc [README](README.md), [mục lục tài liệu](docs/00-DOCUMENTATION-INDEX.md), [trạng thái](docs/42-PROJECT-STATUS.md) và các tài liệu liên quan trước khi làm việc. Tài liệu mô tả hiện trạng không đồng nghĩa người dùng đã phê duyệt roadmap.

## Quy trình

1. Kiểm tra `git status`, đọc code thật và giữ nguyên thay đổi có sẵn của người dùng.
2. Nêu mục tiêu, phạm vi, file ảnh hưởng và kế hoạch ngắn. Task lớn phải có ID trong kế hoạch.
3. Ở giai đoạn hiện tại chỉ bổ sung phân tích/tài liệu; chỉ sửa code ứng dụng khi người dùng cho phép triển khai.
4. Với thay đổi đã được giao, thực hiện từng phần nhỏ; không tự thêm backend, đăng nhập, SDK phân tích hoặc thay kiến trúc.
5. Kiểm tra phù hợp: tài liệu cần kiểm liên kết và diff; code cần analyze/test/build theo phạm vi. Không tuyên bố test pass nếu chưa chạy.
6. Cập nhật trạng thái, issue và decision log khi liên quan; phân biệt hoàn thành tài liệu với hoàn thành tính năng.

## Quy ước kỹ thuật

- Nguồn chính là file đang được import; `.bak` không quyết định hành vi.
- Flutter UI nằm trong `lib/features/`, thuật toán và điều phối trong `lib/core/`, native bridge trong host Android/iOS.
- Giữ UI tiếng Việt. Dùng SOLID, DRY, KISS, YAGNI ở mức phù hợp; không tạo abstraction nếu chưa có nhu cầu.
- Không điều chỉnh ngưỡng chỉ để khớp một tập ảnh; cần tập đánh giá độc lập và số đo trước/sau.
- Không coi cosine là xác suất hoặc bằng chứng trùng từng byte. Không dùng comment PDQ/MobileNet làm đặc tả của pipeline DINOv2.
- Khi thay model, tiền xử lý hoặc định dạng đặc trưng, đánh giá invalidation cache và tương thích phiên quét.
- Giữ xử lý quyền hạn chế, hủy/tạm dừng và giải phóng model khi chỉnh pipeline.
- Không thực hiện xóa ảnh thật để thử nghiệm nếu người dùng chưa cho phép trên bộ ảnh thử cụ thể.
- Không ghi khóa ký, API key, ảnh cá nhân hoặc dump riêng tư vào source.

## Báo cáo cuối phiên

Nêu file thay đổi, hành vi/tài liệu được bổ sung, kiểm tra thực sự đã chạy, hạn chế và công việc tiếp theo. Hướng dẫn đóng góp chi tiết tại [CONTRIBUTING](CONTRIBUTING.md).
