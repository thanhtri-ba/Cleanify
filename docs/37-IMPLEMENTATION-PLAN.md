# 37 — Roadmap, implementation plan và task breakdown

## Mục đích và phạm vi

Chia việc tiếp theo theo dependency. Đây là kế hoạch đề xuất; phiên hiện tại chỉ được giao viết tài liệu. Các task sửa code bên dưới chưa được phép bắt đầu từ riêng kế hoạch này.

## Task và dependency

| Task ID | Công việc / đầu ra | Dependency | File/khu vực ảnh hưởng | Acceptance / Definition of Done |
| --- | --- | --- | --- | --- |
| DOC-01 | README và bộ tài liệu nền tảng, index, status, decision log | Không | README, AGENTS, CONTRIBUTING, CHANGELOG, docs | Liên kết hợp lệ, trạng thái không mâu thuẫn, giả định tách khỏi hiện trạng |
| RES-01 | Đánh giá cách tổ chức tài liệu Immich và chọn phần phù hợp | DOC-01 | Overview, architecture, decision log | Ghi nguồn/ngày đọc, ưu/nhược và lý do áp dụng hoặc bỏ qua |
| PROD-01 | Chốt MVP, OS, định nghĩa nhóm và ngưỡng nghiệm thu | DOC-01, tham khảo RES-01 | Overview, requirements, quality | Người phụ trách xác nhận phạm vi và các ngưỡng đo |
| ARCH-01 | Truy vết end-to-end, caller bridge và nguồn exact/hash | DOC-01 | Architecture, grouping rules, data design | Có bảng caller → implementation → test; xác định mọi comment lệch |
| QA-01 | Lập baseline thiết bị và tập ảnh độc lập | PROD-01, ARCH-01 | Quality, test-data, báo cáo đo | Có cấu hình và số đo tái lập; không dùng tập dò ngưỡng làm tập kết luận |
| SAFE-01 | Bảo vệ ảnh tại mọi đường xóa | PROD-01, ARCH-01; duyệt sửa code | ScanService, UI dọn, test phù hợp | AC-06/07 đạt; chặn ID bảo vệ theo chính sách tại ranh giới phù hợp |
| DATA-01 | Sửa hành vi thêm album sau khi xác nhận nghiệp vụ | PROD-01; duyệt sửa code | album_store, test phù hợp | AC-09 đạt, không mất ID cũ khi thêm tích lũy |
| DATA-02 | Xử lý snapshot cũ/cache invalidation | ARCH-01, QA-01; duyệt sửa code | FeatureCache, LanQuet, ScanService | Thử ảnh sửa giữ ID, mất quyền, file hỏng; migration/fallback rõ |
| UX-01 | Hoàn thiện trạng thái lỗi/partial và màn trong MVP | PROD-01, QA-01; duyệt sửa code | features, theme, widget tests | AC liên quan đạt, không nhầm “chưa làm” với “không có dữ liệu” |
| PERF-01 | Tối ưu phần có số đo nút thắt | QA-01, các sửa an toàn; duyệt sửa code | Scanner, model/cache theo kết quả đo | Đạt ngân sách đã chốt, chất lượng không thoái lui |
| REL-01 | Signing, build và CI theo nền tảng | SAFE-01, DATA-01/02, UX-01, PERF-01 theo MVP | Android/iOS config, CI, release docs | Release gate đạt và artifact truy vết được |
| OPS-01 | Tiếp nhận lỗi và bảo trì sau phát hành | REL-01 | Known issues, status, changelog | Có chủ sở hữu, quy trình và dữ liệu không nhạy cảm để tái hiện |

## Phase và điều kiện chuyển

| Phase prompt | Áp dụng thực tế | Điều kiện tiên quyết / đầu ra | Rủi ro và xử lý |
| --- | --- | --- | --- |
| 0 — Discovery | RES-01, kiểm kê code | DOC-01; báo cáo tham chiếu và khoảng trống | Kiến trúc tham chiếu quá lớn: chỉ chọn thực hành phù hợp |
| 1 — Requirements | PROD-01 | Có inventory; yêu cầu và tiêu chí được chốt | Giả định thành yêu cầu: ghi rõ đề xuất/chờ xác nhận |
| 2 — System Design | ARCH-01, thiết kế xử lý issues | Yêu cầu đủ rõ; bản đồ code và dữ liệu | Comment cũ: truy caller và kiểm thực nghiệm |
| 3 — UI/UX | Đặc tả trạng thái và flow MVP | PROD-01; UI/UX và AC có thể review | Xóa khó hiểu: xác nhận, bảo vệ và trạng thái lỗi rõ |
| 4 — Initialization | Chuẩn hóa môi trường/CI nền | Code đã tồn tại, không tạo lại app | Setup lệch: chốt SDK và chạy trên môi trường mới |
| 5 — Data/Backend | DATA-01/02; backend chưa trong scope | ARCH-01 và duyệt sửa; dữ liệu/migration | ID/snapshot cũ: revalidate và test hồi quy |
| 6 — Auth | Kiểm quyền OS; tài khoản/RBAC chưa xác nhận | PROD-01; ma trận quyền | Tự thêm server: chỉ lập task khi có nhu cầu |
| 7 — Core | SAFE-01 và luật được duyệt | QA baseline; code/test từng phần | Gom sai: tập độc lập và kiểm an toàn xóa |
| 8 — Frontend/Mobile | UX-01 | Flow và component hiện có | Scope lan rộng: chỉ màn thuộc MVP |
| 9 — Integration | Dart/native/model/storage | Hợp đồng bridge rõ; thiết bị kiểm thử | Thiếu handler: test kết quả/lỗi từng nền tảng |
| 10 — Testing/Security | Ma trận AC và review dữ liệu | Các phần MVP tích hợp | Unit test thiếu thực tế: bổ sung thiết bị thật |
| 11 — Performance | PERF-01 | Có baseline và ngưỡng | Tăng giới hạn sớm: đo RAM/CPU trước |
| 12 — Deployment | REL-01 | Release gate và duyệt phát hành | Debug signing: cấu hình signing và thử release |
| 13 — Maintenance | OPS-01 | Có artifact/commit và đầu mối | Không tái hiện được lỗi: ghi môi trường và dữ liệu thử |

Repository đã có code trước bộ tài liệu; các phase kỹ thuật không được coi đã hoàn thành chỉ vì có file tương ứng. Có thể thực hiện phần nghiên cứu/tài liệu độc lập trong cùng giai đoạn; chỉ chuyển gate khi có bằng chứng hoặc ngoại lệ được ghi trong [decision log](43-DECISION-LOG.md).

## Task execution template

Mỗi task triển khai khi được giao phải ghi: mục tiêu; phạm vi; prerequisite; subtask theo dependency; file dự kiến sửa; deliverable; AC; lệnh kiểm tra/kết quả; rủi ro/fallback; người review. Nếu thiếu thông tin chỉ chặn phần phụ thuộc, tiếp tục việc độc lập đã được giao.

Trạng thái task được quản lý tại [42-PROJECT-STATUS](42-PROJECT-STATUS.md), không dùng bảng kế hoạch này làm bằng chứng hoàn thành.
