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
