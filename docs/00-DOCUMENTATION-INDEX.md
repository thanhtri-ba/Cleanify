# 00 — Mục lục tài liệu Cleanify

## Mục đích và phạm vi

Điểm bắt đầu để đọc bộ tài liệu đối chiếu mã nguồn ngày 09/12/2026. Các mục được gộp từ master prompt theo bảng giải thích trong [README](../README.md#đối-chiếu-bộ-tài-liệu), phù hợp ứng dụng xử lý ảnh trên thiết bị.

## Thứ tự đọc

Người phụ trách sản phẩm: overview → requirements → UI/UX → quality → implementation plan. Người phát triển: README → AGENTS → status → architecture → data/grouping/security → development. Phiên tiếp theo đọc status và known issues trước khi chọn task.

| Tài liệu | Nội dung / nhóm prompt |
| --- | --- |
| [README](../README.md) | Giới thiệu sản phẩm, hình UI, mô hình, chạy dự án, bảng đối chiếu |
| [Visual assets](assets/readme/README.md) | Logo, icon, poster, screenshot và nguồn thiết kế README |
| [Project Rulebook](45-PROJECT-RULEBOOK.md) | 16 chương và 48 quy tắc được diễn giải bằng văn xuôi, có bản Word 1.1 và phụ lục thực hành |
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

## Minh chứng giao diện cho báo cáo Chương 5

- [Word có khung chữ nhật, đường dẫn và ghi chú](report/LTTTBMB-Chuong-1-5-minh-chung-thiet-ke-lai.docx): 29 ảnh thật tại mục 5.9, kèm bốn mẫu thông báo đề xuất có nhãn minh họa.
- [Bộ ảnh thiết kế lại và ảnh gốc](report/Cleanify-29-anh-khung-vuong-va-ghi-chu.zip).
- [Nguồn văn bản minh chứng](report/source/CHUONG-5-MINH-CHUNG.md). Các ca chưa đủ bằng chứng không được xem là đã đạt.

Bản cập nhật theo phản hồi về cỡ chữ: [Word chữ lớn và thông báo trong khung app](report/LTTTBMB-Chuong-1-5-minh-chung-chu-lon.docx), [bộ ảnh cập nhật](report/Cleanify-anh-chu-lon-va-thong-bao-trong-app.zip). Giữ các bản trước để đối chiếu.

Bộ 40 ảnh thực tế mới: [Word hướng dẫn sử dụng và test case](report/LTTTBMB-Chuong-1-5-test-case-huong-dan-40-anh.docx), [ZIP 40 ảnh gốc và ảnh có khung](report/Cleanify-40-anh-box-test-case-huong-dan.zip), [nguồn nội dung](report/source/CHUONG-5-40-ANH.md) và [18 ca đối chiếu](report/source/CHUONG-5-40-ANH-CASES.json). Mục 5.9 phân biệt ảnh giao diện trước, ảnh mới về quyền giới hạn và ảnh lặp; không coi ảnh chụp là kết quả thực thi toàn bộ test case.

Bản viết lại Chương 5 theo từng ca: [Word chi tiết có hình tại chỗ](report/LTTTBMB-Chuong-1-5-chi-tiet-test-case-co-hinh.docx), [ZIP 50 ca và 59 hình](report/Cleanify-Chuong-5-50-test-case-59-hinh.zip), [nội dung nguồn](report/source/CHUONG-5-CHI-TIET-CO-HINH.md), [dữ liệu 50 ca](report/source/CHUONG-5-CHI-TIET-CO-HINH-CASES.json) và [quy cách hình](assets/chapter-5/test-cases-v2/README.txt). Bản này tổ chức lại toàn Chương 5: khái niệm, chuẩn bị, hướng dẫn sử dụng, bảng thao tác/điểm kiểm, hình trong từng ca và đánh giá bằng chứng. Sơ đồ ca nội bộ ghi rõ chưa thực thi; không xem 50 đặc tả là 50 ca đã đạt.

Bản thiết kế lại cả sơ đồ và ảnh giao diện: [Word cập nhật](report/LTTTBMB-Chuong-1-5-so-do-giao-dien-thiet-ke-lai.docx), [bộ PNG/SVG](report/Cleanify-so-do-va-giao-dien-thiet-ke-lai.zip), [nguồn Chương 5](report/source/CHUONG-5-THIET-KE-LAI.md), [50 ca và ánh xạ hình](report/source/CHUONG-5-THIET-KE-LAI-CASES.json), [quy cách hình v3](assets/chapter-5/test-cases-v3/README.txt). Thay 33 sơ đồ ba ô bằng tình huống cụ thể; 26 hình giao diện giữ nguyên màn hình trong khung thiết bị, ghi chú ngoài ảnh. Không thay kết quả kiểm thử hoặc mã ứng dụng.

Bản có đường dẫn và công dụng/cơ chế ngoài ảnh: [Word](report/LTTTBMB-Chuong-1-5-chu-thich-cong-dung-co-che.docx), [PNG/SVG và dữ liệu chú thích](report/Cleanify-anh-chu-thich-cong-dung-co-che.zip), [nội dung Chương 5](report/source/CHUONG-5-CONG-DUNG-CO-CHE.md), [quy cách](assets/chapter-5/callouts-v4/README.txt). Giữ 50 ca/59 caption; 26 hình giao diện trình bày thành 39 phần có thẻ công dụng và cơ chế.

Bản M1 bổ sung phụ lục: [Word Phụ lục A–H](report/LTTTBMB-M1-bo-sung-phu-luc-A-H.docx). Tám phụ lục được đặt sau tài liệu tham khảo; giữ nội dung/hình/bảng gốc và cập nhật mục lục.

Bản M1 dùng ảnh cho mã nguồn: [Word](report/LTTTBMB-M1-phu-luc-code-dang-anh.docx), [10 ảnh mã và lệnh](assets/appendix-code/). Nội dung mã và phần giải thích giữ nguyên; cập nhật mục lục theo phân trang mới.
