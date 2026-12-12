# 43 — Decision log

## Mục đích và phạm vi

Ghi quyết định tài liệu, hiện trạng kiến trúc và đề xuất chưa được duyệt. Không gán phê duyệt sản phẩm cho quyết định do người viết tài liệu suy ra.

## ADR-001 — Bộ tài liệu gộp theo chủ đề

- Ngày: 09/12/2026. Trạng thái: đã áp dụng cho tài liệu.
- Bối cảnh: master prompt có 45 mục docs; ứng dụng hiện xử lý cục bộ, chưa có backend/auth server.
- Quyết định: dùng các tài liệu gộp đã nêu trong README; giữ index, status, decision log và known issues riêng. Chưa tạo env example/Docker/API server/RBAC rỗng.
- Hệ quả: ít nội dung trùng, vẫn truy được nhóm số trong prompt qua bảng README. Tách thêm khi nội dung hoặc nghiệp vụ thực tế cần.

## ADR-002 — Ghi nhận code có trước kế hoạch

- Ngày: 09/12/2026. Trạng thái: hiện trạng được ghi nhận.
- Bối cảnh: repository có Flutter mobile và website trước khi bổ sung tài liệu.
- Quyết định tài liệu: không mô tả dự án như chưa có code; task tương lai đối chiếu cả code và tài liệu. Phiên hiện tại chỉ viết tài liệu.
- Hệ quả: không đánh dấu Phase 4–9 hoàn thành từ sự tồn tại của source; cần nghiệm thu lại theo yêu cầu đã chốt.

## ADR-003 — Giữ kiến trúc xử lý trên thiết bị

- Ngày: 09/12/2026. Trạng thái: đề xuất, chưa phê duyệt thay đổi kiến trúc.
- Bối cảnh: chưa có nhu cầu backend, tài khoản hoặc đồng bộ được xác nhận.
- Đề xuất: duy trì ứng dụng theo feature, làm rõ ranh giới ảnh/model/cache/điều phối khi có task sửa phù hợp.
- Lựa chọn khác: modular backend hoặc microservices sẽ thêm vận hành và dữ liệu qua mạng; chưa có lợi ích chứng minh trong phạm vi hiện tại.
- Hệ quả nếu chấp thuận: ưu tiên độ đúng và test trên thiết bị trước mở rộng hạ tầng.

## ADR-004 — Không coi comment cũ là hợp đồng hành vi

- Ngày: 09/12/2026. Trạng thái: đã áp dụng khi soạn tài liệu.
- Căn cứ: có comment MobileNet/PDQ/SHA cùng đường quét DINOv2; comment bảo vệ “chỉ theo phiên” khác snapshot có `baoVe`.
- Quyết định: tài liệu ghi đường code và điểm cần kiểm chứng; không sửa code hoặc xóa comment trong phiên này.
- Hệ quả: ARCH-01 cần chốt nguồn dữ liệu exact/hash, native handler và mức bảo vệ trước phát hành.

Liên quan: [kiến trúc](10-SYSTEM-ARCHITECTURE.md), [kế hoạch](37-IMPLEMENTATION-PLAN.md), [issues](44-KNOWN-ISSUES.md).

## ADR-005 — Phân biệt ảnh minh chứng với kết quả kiểm thử

- Ngày: 11/12/2026. Trạng thái: áp dụng cho CH5-EVIDENCE-05.
- Quyết định: giữ nguyên 40 ảnh gốc, đánh dấu trên bản trình bày riêng; các ca TC-MC tách kết quả mong đợi khỏi điều ảnh thực sự cho thấy. Ghi rõ ảnh lặp, khác phiên và phạm vi quyền giới hạn.
- Hệ quả: không dùng ảnh nút xóa/CSV làm bằng chứng đã xóa/xuất; không dùng trạng thái 0 video trong phạm vi quyền để kết luận toàn thiết bị không có video. Nội dung này không phê duyệt roadmap hoặc triển khai mã ứng dụng.

## ADR-006 — Đặt hình trong từng ca kiểm thử của Chương 5

- Ngày: 11/12/2026. Trạng thái: áp dụng cho CH5-DETAIL-06 theo yêu cầu viết chi tiết hơn.
- Quyết định: thay cách tách ảnh thành bộ cuối chương bằng hình nằm trong nội dung từng ca; có bảng hành động và dấu hiệu kiểm tra. Ảnh thật được trích vùng và thêm khung đỏ; ca nội bộ thiếu ảnh thực thi dùng sơ đồ riêng ghi rõ chỉ là đặc tả.
- Hệ quả: giữ được bằng chứng đúng phạm vi, không bịa ảnh phản hồi xóa/cache/model; mỗi ca vẫn cần biên bản chạy để nghiệm thu. Tài liệu mới giải thích khái niệm và hướng dẫn sử dụng trước khi vào ca kỹ thuật, giữ Chương 1–4 và phiên bản báo cáo trước để đối chiếu.

## ADR-007 — Dùng tình huống trực quan và ảnh nguyên màn hình trong báo cáo

- Ngày: 11/12/2026. Trạng thái: áp dụng cho CH5-DIAGRAM-07 theo phản hồi thiết kế.
- Quyết định: sơ đồ thể hiện đối tượng/quan hệ thực sự cần kiểm thay ba ô văn bản lớn; ảnh app giữ đủ màn hình trong khung thiết bị thay cách ghép các vùng cắt. Giữ nội dung ảnh thật, đánh dấu tiết chế và đặt ghi chú ngoài ảnh.
- Hệ quả: ảnh giao diện chiếm nhiều chiều cao hơn nên cập nhật phân trang/mục lục. Sơ đồ xóa/quyền/cache mô phỏng điều kiện kiểm tra, không trở thành bằng chứng đã thực thi. Giữ các bản tài liệu trước và không sửa mã ứng dụng.

## ADR-008 — Chú thích ngoài ảnh có công dụng và cơ chế

- Ngày: 11/12/2026. Trạng thái: áp dụng cho CH5-CALLOUT-08 theo yêu cầu người dùng.
- Quyết định: nối từng khung UI ra thẻ có số, tên điều khiển, công dụng và cơ chế; giữ ảnh thật nguyên màn hình. Tách hình nhiều màn hình thành các phần để chú thích đọc được trong khổ Word.
- Hệ quả: tăng số trang, cập nhật mục lục/danh mục hình; giữ số caption và ca kiểm thử. Cơ chế đối chiếu code hoặc hộp thoại không đồng nghĩa đã thực thi thành công. Các bản trước được giữ lại.
