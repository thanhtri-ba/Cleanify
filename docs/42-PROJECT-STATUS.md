# 42 — Trạng thái dự án

## Mục đích và phạm vi

Nguồn tiến độ chính của các task trong [kế hoạch](37-IMPLEMENTATION-PLAN.md). Cập nhật ngày 09/12/2026, múi giờ Asia/Ho_Chi_Minh. Chỉ phản ánh bằng chứng của các phiên tài liệu trong chat này; chưa tái dựng toàn bộ lịch sử phát triển ứng dụng.

## Hiện trạng tổng thể

Có source Flutter Android/iOS và website riêng. Bản khai báo là `0.1.0+1`; chưa xác nhận phát hành hoặc production-ready. Bộ tài liệu nền tảng đã được soạn, nhưng MVP, ngưỡng chất lượng/hiệu năng và nền tảng ưu tiên chưa được người phụ trách chốt. Chưa triển khai thay đổi code ứng dụng trong các phiên tài liệu này.

## Bảng task

| ID | Trạng thái | Bằng chứng / bước tiếp theo |
| --- | --- | --- |
| DOC-03 | COMPLETED | Thiết kế README dạng giới thiệu sản phẩm, logo/icon vector, poster, badge và bộ hình UI/model; xem nhật ký visual bên dưới |
| DOC-02 | COMPLETED | Viết sâu 10 tài liệu theo nghiệp vụ, dữ liệu, nhánh thuật toán, test case và work package; kiểm tra theo nhật ký bên dưới |
| DOC-01 | COMPLETED | README, 3 file quản trị và 14 file docs; kiểm tra liên kết, heading và diff theo nhật ký dưới |
| RES-01 | TODO | Chưa đọc/đánh giá Immich; cần nghiên cứu riêng và ghi nguồn |
| PROD-01 | TODO | Chờ chốt câu hỏi trong overview và yêu cầu; chưa có phê duyệt MVP |
| ARCH-01 | TODO | Đã có bản mô tả ban đầu; còn cần caller/implementation/test matrix và xác minh hash/native |
| QA-01 | TODO | Chưa chạy baseline hoặc đánh giá độc lập trên thiết bị |
| SAFE-01 | TODO | Kiểm caller xóa và bảo vệ thủ công; cần yêu cầu triển khai trước sửa code |
| DATA-01 | TODO | Xác nhận hành vi thêm album, tái hiện và sửa khi được giao |
| DATA-02 | TODO | Kiểm snapshot cũ/cache invalidation và dữ liệu hỏng |
| UX-01 | TODO | Chốt phạm vi màn và trạng thái lỗi/partial trước triển khai |
| PERF-01 | TODO | Phụ thuộc baseline và mục tiêu hiệu năng |
| REL-01 | TODO | Cần xử lý signing Android, CI và release gate |
| OPS-01 | TODO | Lập quy trình theo phạm vi phát hành được chốt |

Trạng thái hợp lệ: `TODO`, `IN_PROGRESS`, `IN_REVIEW`, `BLOCKED`, `COMPLETED`. Chưa dùng BLOCKED cho các task chỉ đang chờ đến lượt hoặc chưa được giao triển khai.

## Nhật ký phiên 09/12/2026

### Hoàn thành

- Đối chiếu master prompt với repository; thay README mẫu bằng tài liệu riêng của Cleanify.
- Soạn hướng dẫn agent, đóng góp, changelog và các tài liệu được liệt kê trong [index](00-DOCUMENTATION-INDEX.md).
- Truy vết cấu hình gom mặc định và override iOS, dữ liệu cục bộ, snapshot và một số native method.
- Ghi các vấn đề cần kiểm: hash trong scanner, bảo vệ ở service xóa, thêm album, cache/snapshot, native handler và debug signing.
- Đồng bộ README để không còn mô tả bộ docs vừa tạo là chưa tồn tại.

### File thay đổi

`README.md`, `AGENTS.md`, `CONTRIBUTING.md`, `CHANGELOG.md` và toàn bộ 14 file `.md` trong `docs/` được index. Không thay code ứng dụng hoặc cấu hình build.

### Kiểm tra

- Script Python kiểm đích liên kết tương đối của bộ Markdown quản trị/docs: không có đích file bị thiếu.
- Kiểm tiêu đề, cặp code fence và anchor nội bộ README bằng script: đạt.
- `git diff --check`: đạt cho thay đổi được Git theo dõi; script kiểm trailing whitespace cho các file tài liệu mới: đạt.
- Chưa chạy `flutter analyze`, `flutter test`, build, evaluator hoặc kiểm thiết bị vì phiên này chỉ thay đổi tài liệu. Không có kết quả ứng dụng pass mới.

### Công việc tiếp theo

Ưu tiên PROD-01 và RES-01 để chốt phạm vi, sau đó ARCH-01 và QA-01. Các task sửa code chỉ bắt đầu khi người dùng giao triển khai. Các phát hiện P0/P1 trong [known issues](44-KNOWN-ISSUES.md) cần được xác minh trước phát hành; không có issue nào được đóng chỉ nhờ đã viết tài liệu.

### Quyết định mới

ADR-001 và ADR-004 áp dụng cho cách tổ chức/diễn giải tài liệu; ADR-002 ghi nhận code đã tồn tại; ADR-003 vẫn là đề xuất kiến trúc. Xem [Decision Log](43-DECISION-LOG.md).

## Phiên viết sâu tài liệu 09/12/2026

### Phạm vi DOC-02

Phản hồi của người dùng: tài liệu trước quá khái quát. Bổ sung chi tiết cho 10 tài liệu nghiệp vụ/kỹ thuật thay vì chỉ mở rộng checklist. Không sửa source ứng dụng.

- Requirements: tiền điều kiện, đầu vào/đầu ra, lỗi, ví dụ, chính sách tập ID và các quyết định sản phẩm.
- Architecture/grouping: state machine, tensor/model lifecycle, cấu hình service thật, thứ tự thuật toán, điều kiện gate/ngoại lệ và metadata UI.
- Data: dictionary, JSON minh họa, bố cục cache theo byte, vòng đời dữ liệu và snapshot thiếu feature.
- Quality: TC-DELETE-01/02, TC-RESTORE-01, TC-EXACT-01, TC-ALBUM-01, TC-GROUP-01; quy trình benchmark và nhãn độc lập.
- UX/security: trạng thái từng màn, partial success, ranh giới xóa, dữ liệu dump và runbook nghi xóa nhầm.
- Plan/release/overview: work package theo dependency, file dự kiến, DoD, cách chẩn đoán và tình huống sản phẩm thực tế.
- Known issues bổ sung ISS-14–19, cập nhật ISS-03 theo caller đã truy vết.

### Kiểm tra và giới hạn

Kiểm toàn bộ 18 file Markdown quản trị/docs: liên kết file, anchor nội bộ, code fence và trailing whitespace bằng script; kết quả không có lỗi. `git diff --check` đạt. Chưa chạy analyze/test/build hoặc thử thiết bị; các phát hiện mới được gắn nhãn đọc code, chưa đóng issue hay đánh dấu tính năng đạt nghiệm thu.

### Công việc tiếp theo

Nội dung chi tiết đủ để review luồng và chọn task; chưa có bằng chứng chạy baseline. Ưu tiên xác minh ISS-03/15/16 bằng fake API, chốt định nghĩa exact và kỳ vọng screenshot trước sửa code khi được giao. RES-01 và PROD-01 vẫn TODO; viết sâu không thay phê duyệt MVP hay nghiên cứu tham chiếu.

## Phiên thiết kế README trực quan 09/12/2026

Người dùng yêu cầu README có nhiều hình ảnh như trang giới thiệu app, tham khảo bố cục Immich. Đã đưa logo, tagline, badge local và poster lên đầu; thêm feature matrix, UI showcase, light/dark, bảng tín hiệu AI, brand kit, quickstart và liên kết tài liệu. Nội dung đối chiếu cũ được giữ trong phần details mở rộng.

### Tài nguyên

`docs/assets/readme/` chứa poster PNG tạo bằng built-in imagegen, prompt gốc, SVG logo nền sáng/tối, icon CF phát triển từ nhận diện hiện có, 5 badge local, 7 screenshot web và 4 board PNG kèm nguồn HTML. [Visual assets README](assets/readme/README.md) ghi nguồn, kích thước và cách xuất lại.

### Xác minh và giới hạn

Đã kiểm trực quan poster và bốn board; render README local để kiểm logo/badge/hình. Kiểm liên kết Markdown, tham chiếu ảnh HTML/SVG và `git diff --check`. Chỉ thay tài liệu và tài nguyên giới thiệu; không thay launcher icon, UI ứng dụng, model hoặc cấu hình build. Không gắn AGPL/Discord/store badge chưa có căn cứ. Chưa push hoặc xác minh hiển thị trên GitHub thật; chưa chạy test ứng dụng vì code không đổi trong task này.

## Chỉnh logo theo phản hồi người dùng

Thay monogram CF góc cạnh trong bộ README bằng CF nét tròn lồng nhau theo ảnh poster; chỉnh chữ đen than trên nền ngà và chữ ngà trên nền than. Đồng bộ icon, wordmark, brand kit và preview local. Không thay asset branding đang dùng trong ứng dụng hoặc launcher icon. Kiểm SVG XML, xem ảnh render sáng/tối và `git diff --check`; không chạy test app cho thay đổi tài nguyên README.

## Đồng bộ logo theo ảnh lựa chọn mới nhất

Người dùng yêu cầu áp dụng logo CF góc cạnh trong ảnh mới nhất cho toàn bộ README. Bản chuẩn hiện tại thay thế lựa chọn nét tròn trước đó: đồng bộ wordmark sáng/tối, icon, brand kit, logo preview và poster bằng cùng mẫu góc cạnh. README tham chiếu file hậu tố v3 để tránh cache. Các mục chỉnh nét tròn phía trên là nhật ký lịch sử, không phải bản chuẩn đang dùng. Chưa thay launcher hoặc branding nội bộ app.

## Tab tài liệu trong preview

Bổ sung tab README / Contributing theo ảnh người dùng, render nội dung thật từ hai file Markdown ở gốc. Thêm `tool/preview_readme.py` để xuất lại preview; có trạng thái active, điều khiển bàn phím và theme theo hệ thống. Không nhúng tab giả vào Markdown GitHub. Bản preview local và README hiện có dùng cùng nội dung nguồn.

## Mở rộng các tab tài liệu

Theo yêu cầu thêm các mục ngoài README/Contributing, preview hiện có 8 tab: README, Contributing, Code of Conduct, Security, Tài liệu, Roadmap, Changelog và Tiến độ. Tạo `CODE_OF_CONDUCT.md` và `SECURITY.md` với nội dung phù hợp Cleanify; không tự đặt email hỗ trợ, SLA, bug bounty hoặc giấy phép chưa được chọn. Các tab còn lại render từ tài liệu có sẵn. Đã chuẩn hóa liên kết tương đối theo từng file và prefix heading ID để tránh trùng anchor giữa panel. Giữ điều hướng phím và thanh tab cuộn ngang trên màn nhỏ.
