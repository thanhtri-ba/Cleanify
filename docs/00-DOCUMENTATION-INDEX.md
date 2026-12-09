# 00 — Mục lục tài liệu Cleanify

## Mục đích và phạm vi

Điểm bắt đầu để đọc bộ tài liệu đối chiếu mã nguồn ngày 09/12/2026. Các mục được gộp từ master prompt theo bảng giải thích trong [README](../README.md#đối-chiếu-bộ-tài-liệu), phù hợp ứng dụng xử lý ảnh trên thiết bị.

## Thứ tự đọc

Người phụ trách sản phẩm: overview → requirements → UI/UX → quality → implementation plan. Người phát triển: README → AGENTS → status → architecture → data/grouping/security → development. Phiên tiếp theo đọc status và known issues trước khi chọn task.

| Tài liệu | Nội dung / nhóm prompt |
| --- | --- |
| [README](../README.md) | Giới thiệu sản phẩm, hình UI, mô hình, chạy dự án, bảng đối chiếu |
| [Visual assets](assets/readme/README.md) | Logo, icon, poster, screenshot và nguồn thiết kế README |
| [AGENTS](../AGENTS.md) | Hướng dẫn agent và giới hạn phạm vi |
| [CONTRIBUTING](../CONTRIBUTING.md) | Đóng góp, coding standards, lỗi và review; 27–28 |
| [Code of Conduct](../CODE_OF_CONDUCT.md) | Quy tắc trao đổi và cách xử lý vi phạm |
| [Security](../SECURITY.md) | Hướng dẫn báo cáo vấn đề an toàn và bảo vệ dữ liệu |
| [CHANGELOG](../CHANGELOG.md) | Lịch sử thay đổi có thể đối chiếu |
| [01 — Tổng quan](01-PROJECT-OVERVIEW.md) | Tầm nhìn, nghiệp vụ, MVP; 01–03 |
| [04 — Yêu cầu](04-REQUIREMENTS.md) | Chức năng, phi chức năng, user stories/use cases/flow; 04–09 |
| [10 — Kiến trúc](10-SYSTEM-ARCHITECTURE.md) | Tech stack, module, data flow và native contract; 10–12, 15, 19 |
| [13 — Dữ liệu](13-DATA-DESIGN.md) | File, cache, snapshot và quan hệ ID; 13–14 |
| [18 — Gom nhóm](18-GROUPING-RULES.md) | Cấu hình, đường quét, ngoại lệ và an toàn xóa; 18 |
| [20 — An toàn dữ liệu](20-SECURITY-AND-DATA-SAFETY.md) | Quyền OS, dữ liệu nhạy cảm, xóa và phục hồi; 16–17, 20, 36 |
| [21 — UI/UX](21-UI-UX.md) | Screen list, điều hướng, component và state; 21–26 |
| [29 — Chất lượng](29-QUALITY-AND-ACCEPTANCE.md) | Test, performance, logging, nghiệm thu; 29–31, 40 |
| [32 — Phát triển/phát hành](32-DEVELOPMENT-AND-RELEASE.md) | Setup, build, Docker, CI, signing và release; 32–35 |
| [37 — Kế hoạch](37-IMPLEMENTATION-PLAN.md) | Roadmap, dependency và task breakdown; 37–39 |
| [42 — Trạng thái](42-PROJECT-STATUS.md) | Nguồn tiến độ chính; 42 |
| [43 — Quyết định](43-DECISION-LOG.md) | ADR, ngoại lệ và đề xuất; 43 |
| [44 — Vấn đề/rủi ro](44-KNOWN-ISSUES.md) | Phát hiện từ code và hướng xử lý; 41, 44 |

## Quy ước bằng chứng

“Hiện có” nghĩa là tìm thấy code hoặc cấu hình, chưa chứng minh chạy thành công. “Đề xuất” chưa được phê duyệt triển khai. “Chưa xác minh” cần truy vết hoặc chạy thử. Task `COMPLETED` chỉ áp dụng cho deliverable và acceptance criteria của task đó.

Không có tài liệu API server, RBAC server, Docker hay env example riêng vì chưa có nhu cầu/cấu hình thực tế được xác nhận. Hợp đồng native và quyền hệ điều hành được mô tả ở các tài liệu tương ứng. Bộ tài liệu hiện tại không thay thế nghiên cứu tham chiếu hoặc nghiệm thu thiết bị.

## Đọc phần đặc tả chi tiết

- Muốn biết thao tác phải xử lý thế nào: đọc “Đặc tả nghiệp vụ chi tiết” trong [Requirements](04-REQUIREMENTS.md).
- Muốn kiểm vì sao hai ảnh được gom: đọc G-01 đến G-09 trong [Grouping Rules](18-GROUPING-RULES.md), phân biệt default config và config service.
- Muốn triển khai/test phục hồi phiên: đọc data dictionary, snapshot JSON và ma trận vòng đời trong [Data Design](13-DATA-DESIGN.md).
- Muốn kiểm tính đúng đắn trước sửa: đọc các TC có dữ liệu cụ thể trong [Quality](29-QUALITY-AND-ACCEPTANCE.md).
- Muốn chọn việc tiếp theo: đọc work package ARCH-01/SAFE-01/DATA-01/DATA-02/QA-01 trong [Implementation Plan](37-IMPLEMENTATION-PLAN.md).
