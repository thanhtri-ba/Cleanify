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

## Rulebook dự án Cleanify

Người dùng xác nhận papers.docx chỉ là tham khảo trình bày; nội dung rulebook dành cho Cleanify. Tạo `docs/45-PROJECT-RULEBOOK.md` và `docs/rulebook/Cleanify-Project-Rulebook-v1.0.docx`: 16 chương, 48 quy tắc, 5 phụ lục, trạng thái dự thảo để review. Mỗi quy tắc có ID, mức áp dụng, nội dung, cách kiểm và ví dụ theo source. Không sửa file papers.docx hoặc code ứng dụng. Rulebook không chứng nhận các vấn đề đang mở đã xử lý. Kiểm ID/nguồn, mục lục/bookmark và render bản Word; không chạy test ứng dụng cho task tài liệu.

Kiểm tra cuối rulebook: bản Word render 25 trang, đã mở xem đủ 25 trang; mục lục đúng vị trí 16 chương và 5 phụ lục, bookmark nội bộ hợp lệ, 48 ID quy tắc duy nhất và đường dẫn source tồn tại. File papers.docx giữ nguyên SHA-256.

## Rulebook 1.1, bản diễn giải văn xuôi

Theo phản hồi người dùng, viết lại phần chính thành văn xuôi với bối cảnh, lập luận, cách áp dụng và ví dụ cho cả 48 quy tắc. Giữ 16 chương và mã quy tắc, bổ sung khoảng 30.000 ký tự giải thích, giảm các nhãn kiểm/ví dụ lặp lại; checklist và mẫu thực hành chủ yếu ở phụ lục. Tạo bản Word v1.1, giữ v1.0 để đối chiếu, cập nhật Markdown nguồn và liên kết README/index. Chỉ thay tài liệu; không thay code ứng dụng.

Kiểm tra bản rulebook 1.1: đã render và mở xem đủ 41 trang; đối chiếu 48 mã quy tắc duy nhất, đích bookmark, số trang mục lục chương/phụ lục và đường dẫn nguồn. File papers.docx gốc giữ nguyên. `git diff --check` đạt.

## CH1-DIAGRAMS-01 — Bộ sơ đồ tổng quan đề tài

Hoàn thành 6 sơ đồ khái niệm/nghiên cứu theo yêu cầu, mỗi hình có PNG 2200 × 1400 và SVG; có hướng dẫn vị trí chèn, chú thích, nguồn kỹ thuật và gói ZIP trong `docs/assets/chapter-1/diagrams/`. Đã mở xem các hình, kiểm tra kích thước PNG và XML của SVG. Không thay giao diện, thuật toán hoặc trạng thái kiểm thử ứng dụng.

Theo phản hồi tiếp theo, bỏ toàn bộ số hình, tiêu đề, mô tả và đường kẻ phía trên ở 6 sơ đồ; cắt gọn khung còn 2120 × 1100. Đồng bộ PNG, SVG, hướng dẫn và ZIP.

Bỏ tiếp ghi chú và đường kẻ cuối cả 6 sơ đồ theo yêu cầu; khung PNG/SVG còn 2120 × 950, cập nhật ZIP và hướng dẫn.

## CH1-DOCX-01 — Chèn sơ đồ vào tài liệu người dùng

Tạo `docs/report/LTTTBMB-Chuong-1-da-chinh.docx` từ LTTTBMB.docx: chèn 6 sơ đồ sạch tiêu đề/ghi chú trong ảnh, thêm câu dẫn, caption và nguồn; chuẩn hóa heading, dấu câu, khoảng cách Chương 1; thêm 7 tài liệu tham khảo có liên kết. Bỏ trang trắng đầu và tách Chương 1 sang trang mới. Giữ các trang biểu mẫu khác của nguồn. Đã render và mở xem đủ 24 trang; xác nhận 6 caption, 8 ảnh gồm 2 logo gốc và 6 sơ đồ. File nguồn giữ nguyên SHA-256.

## CH2-DOCX-01 — Bổ sung Chương 2 vào báo cáo

Tạo `docs/report/LTTTBMB-Chuong-1-2-da-chinh.docx`, giữ bản Chương 1 riêng và tài liệu gốc. Chương 2 dài 25 trang với nội dung văn xuôi, 11 công thức Word chỉnh sửa được; toàn báo cáo 49 trang. Cập nhật mục lục, danh mục hình, chữ viết tắt và 27 tài liệu tham khảo chung; giữ 6 sơ đồ Chương 1. Đã kiểm tra trực quan các trang mới và đối chiếu ảnh các trang giữ nguyên với bản đã duyệt; kiểm tra cấu trúc, số trang và SHA-256 nguồn. Các trang lời cảm ơn/phiếu chấm vẫn giữ theo mẫu. Không thay code hoặc trạng thái kiểm thử ứng dụng.

## CH3-DIAGRAMS-01 — Hình minh họa phân tích và thiết kế

Tạo 7 cặp PNG/SVG nền trắng và ZIP cho Chương 3, không gắn tiêu đề/số hình/ghi chú đầu cuối vào ảnh. Đã mở xem các hình, kiểm PNG và XML SVG. Hướng dẫn phân biệt sơ đồ giản lược, kiến trúc khái quát và hợp đồng xóa cần đáp ứng; không chứng nhận sửa các vấn đề an toàn đã ghi nhận. Không sửa Word hoặc code ứng dụng.

## CH3-DOCX-01 — Chèn hình vào tài liệu người dùng

Tạo `docs/report/LTTTBMB-Chuong-3-da-chen-hinh.docx` từ `LTTTBMB .1 .docx`: chèn 7 sơ đồ đúng các mục Chương 3, thêm câu dẫn, chú thích và nguồn; đánh số theo thứ tự xuất hiện, thiết lập heading Chương 3 và ngắt đầu chương. Giữ nguyên nội dung gốc và lưu bản riêng. Bản render có 59 trang, kiểm bố cục toàn tài liệu và các trang có hình ở kích thước đầy đủ; kiểm 15 ảnh tổng, 7 caption mới, trình tự văn bản và hash nguồn. Mục lục/danh mục hình sẵn có của nguồn chưa được tái tạo trong tác vụ chèn hình này.

## CH4-CODE-01 — Bộ ảnh code Chương 4

Tạo 12 PNG từ mã nguồn thật trong `docs/assets/chapter-4/code/`, kèm TXT/manifest/vị trí chèn và ZIP. Tạo `docs/report/Chuong-4-Anh-ma-nguon-Cleanify.docx` gồm 12 trang ảnh code; đã render, mở xem từng trang và sửa font để giữ dấu tiếng Việt. Các Word báo cáo hiện có chưa chứa Chương 4 nên không chèn vào sai chương; bản này là bộ ảnh mã nguồn riêng, không phải toàn bộ chương. Không sửa mã ứng dụng hoặc các Word gốc.

## CH4-DOCX-01 — Chương triển khai trong báo cáo

Tạo `docs/report/LTTTBMB-Chuong-1-4-hoan-chinh.docx` từ `LTTTBMB.2.docx`, kèm nguồn `docs/report/source/CHUONG-4.md`. Chương 4 dài 19 trang (số in 57–75), có 12 ảnh trích mã và một sơ đồ trình tự; toàn bản render 80 trang. Cập nhật 132 dòng mục lục và 26 mục hình theo số in thực tế. Đã xem bố cục toàn tài liệu và từng trang Chương 4 ở kích thước đầy đủ; kiểm 28 ảnh tổng, 13 caption Chương 4, nguồn mã, placeholder và hash bản gốc. Giữ nguyên nội dung Chương 1–3, phần biểu mẫu và bố cục bìa của file người dùng. Không có screenshot Flutter mới, không chạy analyze/test/build trong tác vụ tài liệu và không thay mã ứng dụng.

## CH5-DOCX-01 — Chương 5 và sơ đồ kiểm thử

Đã tạo `docs/report/LTTTBMB-Chuong-1-5-hoan-chinh.docx` từ bản người dùng lưu lại `LTTTBMB-1,4.docx`. Chương 5 dài 19 trang trong bản render cuối (trang in 81–99; toàn tài liệu 103 trang vật lý), gồm 7 sơ đồ, 4 bảng và 22 ca kiểm thử chức năng. Nội dung phân biệt phương pháp/đọc mã với kết quả chạy chưa thu; không giả số đo hiệu năng hay chất lượng. Đã cập nhật mục lục/danh mục hình theo trang render và kiểm số trang ổn định, kiểm hình và bảng. Đối chiếu XML giữ nguyên 737 đoạn Chương 1–4 trừ khoảng trắng rỗng ở ranh giới chèn, 9 bảng cũ; 30 phần media/header/footer/numbering/theme được kiểm giữ nguyên. Bản nguồn giữ nguyên SHA-256. Không chạy Flutter test/build/benchmark hoặc thao tác xóa ảnh trong task tài liệu này.

## CH5-CASES-02 — Test case thực tế chi tiết

Đã tạo `docs/report/LTTTBMB-Chuong-1-5-test-case-chi-tiet.docx` từ bản Chương 1–5, giữ bản nguồn. Thêm mục 5.2.7 gồm 41 ca/10 nhóm/164 bước và mục 5.2.8 hướng dẫn ghi biên bản; giữ bảng 22 ca ưu tiên làm tra cứu. Mỗi ca có bối cảnh, tiền điều kiện/dữ liệu, hình thức, ưu tiên đề xuất, bước, kết quả mong đợi và bằng chứng; trạng thái chưa thực hiện. Có nguồn Markdown/JSON trong `docs/report/source/CHUONG-5-TEST-CASES.*`. Bản render 123 trang, Chương 5 39 trang (số in 81–119), phần chi tiết bắt đầu số in 89. Đã kiểm 41 mã duy nhất, 164 bước, nội dung cũ 902 đoạn và 13 bảng giữ nguyên, 35 ảnh, 37 package parts media/header/footer/numbering/theme; nguồn giữ nguyên hash. Trước ranh giới chèn, ảnh render chỉ đổi mục lục/danh mục hình ở trang vật lý 10–11; đã kiểm trang thay đổi, trang chi tiết và bố cục phần sau. Mục lục có số trang ổn định qua hai lần render. Chưa chạy test ứng dụng, không thêm test Dart và không thao tác xóa ảnh.

## CH5-EVIDENCE-03 — 29 ảnh minh chứng và thiết kế chú thích

Hoàn thành bản `docs/report/LTTTBMB-Chuong-1-5-minh-chung-thiet-ke-lai.docx`, giữ nguồn và bộ 41 ca. Mục mới là 5.9 (giữ 5.8 Tổng kết chương), từ trang in 122: 29 ảnh thật, khung chữ nhật sát vùng thao tác/kết quả, đường dẫn và ghi chú bên cạnh; 4 thông báo đề xuất trong 2 hình riêng có nhãn minh họa. Có ZIP `Cleanify-29-anh-khung-vuong-va-ghi-chu.zip` gồm 29 ảnh gốc và 31 ảnh trình bày; ảnh gốc giữ hash. Nguồn văn bản tại `docs/report/source/CHUONG-5-MINH-CHUNG.md`.

Đã render bản cuối 159 trang, kiểm trang mới và các trang mục lục/danh mục hình; kiểm 242 mục tra cứu khớp trang in. Kiểm giữ nguyên XML 1.331 đoạn thân tài liệu cũ, 13 bảng và kích thước ảnh cũ; tổng 66 ảnh nhúng, 38 hình Chương 5 tuần tự, 41 mã ca. Các trang giữ lại đã được kiểm ở tác vụ trước; thay đổi đầu tài liệu làm số trang dịch chuyển. `git diff --check` đạt. Chỉ hoàn thành tài liệu và thiết kế minh họa: không triển khai thông báo, không chạy Flutter test/build, không xóa ảnh, không tạo kết quả kiểm thử giả. Bộ ảnh chưa đủ xác nhận xóa, xuất CSV, hiệu năng hoặc độ chính xác; các bước cần thu bằng chứng đã ghi trong báo cáo.

## CH5-EVIDENCE-04 — Chữ lớn và thông báo trong khung app

Tạo `docs/report/LTTTBMB-Chuong-1-5-minh-chung-chu-lon.docx` và `Cleanify-anh-chu-lon-va-thong-bao-trong-app.zip`. Chữ ghi chú tăng 27 → 38 px (khoảng 41%), chiều rộng ảnh trình bày giảm 1560 → 1340 px; ghi chú đặt trong thẻ gọn theo vùng đánh dấu. Bốn thông báo đề xuất nằm trong khung màn hình Cleanify, cùng nền kem, màu xanh và nút bo góc; giữ nhãn minh họa. Giữ phiên bản trước và ảnh gốc.

Kiểm tra: bản cuối render 159 trang, văn bản từng trang trùng bản đã kiểm trước; giữ toàn bộ nội dung đoạn, bảng, chiều cao ảnh và các phần khác của gói Word. Chỉ đổi 31 ảnh thiết kế và chiều rộng của 29 hình chú thích. Đã xem bộ ảnh, các trang có ảnh thay đổi và kiểm liên kết đầu ra; `git diff --check` đạt. Không thay mã ứng dụng hoặc thực hiện test/xóa ảnh. Các thông báo tiếp tục là thiết kế đề xuất.

### Tài liệu Chương 5 — CH5-EVIDENCE-05 (11/12/2026)

Đã tạo bản Word riêng với 40 ảnh thực tế có khung chữ nhật, ghi chú, 10 bước sử dụng và 18 ca đối chiếu ảnh; gói ZIP giữ cả ảnh gốc. Giữ nguyên nội dung thân báo cáo trước mục 5.9 và các bảng. Đây là hoàn thành tài liệu minh chứng, không phải nghiệm thu ứng dụng. Các ảnh mới thể hiện quyền giới hạn và danh sách công cụ; ảnh Video lớn có 0 mục trong phạm vi quyền, không chứng minh toàn thiết bị không có video. Chưa đủ bằng chứng thực thi xóa, xuất CSV và xem trước video có dữ liệu.

### CH5-DETAIL-06 — Chương 5 chi tiết, hình gắn với ca kiểm thử (11/12/2026)

Tạo bản Word riêng `report/LTTTBMB-Chuong-1-5-chi-tiet-test-case-co-hinh.docx` và ZIP `report/Cleanify-Chuong-5-50-test-case-59-hinh.zip`. Chương 5 được viết lại từ tổng quan, thuật ngữ, môi trường/dữ liệu và hướng dẫn cho người mới, tới 50 ca có bảng 4 bước/4 điểm kiểm, 59 hình tại chỗ và cách đánh giá chất lượng/hiệu năng. 17 ca có ảnh giao diện liên quan; 33 ca có sơ đồ đặc tả nội bộ, không giả ảnh kết quả thực thi. Giữ mã/ngữ nghĩa 41 ca trước và bổ sung 9 ca.

Kiểm tra đã chạy: xác minh nguồn không đổi; đối chiếu XML Chương 1–4/tài liệu tham khảo, styles/sections/header/footer; 50 mã duy nhất, 200 bước và hình nằm trong đúng ca; 40 nguồn ảnh đúng SHA-256/crop; 59 caption Chương 5 liên tục; render cuối 163 trang, số trang thân ổn định qua hai lần, 176 heading và 85 mục hình đúng đích. Đã xem bố cục phần mới, mục lục và các trang hình/bảng tiêu biểu ở kích thước đầy đủ; kiểm ZIP và liên kết nguồn. Không chạy analyze/test/build vì không sửa mã ứng dụng; không chạy xóa ảnh hoặc tạo số đo thực nghiệm. Công việc tiếp theo là thực thi và ghi biên bản từng ca theo dữ liệu thử/điều kiện trong chương.

### CH5-DIAGRAM-07 — Thiết kế lại sơ đồ và ảnh giao diện (11/12/2026)

Đã tạo Word riêng `report/LTTTBMB-Chuong-1-5-so-do-giao-dien-thiet-ke-lai.docx`, ZIP `report/Cleanify-so-do-va-giao-dien-thiet-ke-lai.zip` và bộ hình v3. 33 sơ đồ dùng trạng thái, tập ID, quan hệ ảnh, pipeline hoặc bảng điều kiện theo từng ca; bỏ tiêu đề trùng và cảnh báo đỏ dài trong ảnh. 26 hình giao diện dùng ảnh nguyên màn hình trong khung thiết bị, ghi chú ngắn bên ngoài; không thêm giao diện hoặc kết quả giả. Một ảnh nguồn lặp trong cùng hình chỉ hiển thị một lần và giữ nhãn nguồn.

Đã kiểm: 59 PNG/SVG, biên chữ không tràn, hash nguồn ảnh, kích thước/tỷ lệ 59 hình nhúng; 50 ca và 200 bước giữ nguyên, toàn bộ bảng/styles/sections/header/footer giữ nguyên. Một đoạn giới thiệu hình và caption A22 được sửa cho đúng cách trình bày mới. Render cuối 178 trang, số trang thân ổn định qua hai lần; 176 heading và 85 caption đúng đích. Đã rà hình và bố cục phần thay đổi; ZIP và các liên kết nguồn hợp lệ. Không chạy Flutter analyze/test/build hoặc xóa ảnh thật. Các sơ đồ vẫn là đặc tả chưa thực thi; việc tiếp theo khi nghiệm thu là thu bằng chứng chạy theo từng ca.

### CH5-CALLOUT-08 — Công dụng và cơ chế ngoài ảnh (11/12/2026)

Đã tạo bản Word riêng `report/LTTTBMB-Chuong-1-5-chu-thich-cong-dung-co-che.docx`, ZIP `report/Cleanify-anh-chu-thich-cong-dung-co-che.zip`, nguồn `report/source/CHUONG-5-CONG-DUNG-CO-CHE.md` và assets `assets/chapter-5/callouts-v4/`. 38 ảnh nguồn khác nhau có thẻ chú thích công dụng/cơ chế và đường chỉ dẫn ngoài ảnh; A30/A31 dùng ảnh tương ứng A28/A29 vì trùng. 26 hình giao diện được tách thành 39 phần để đọc rõ. Giữ 33 sơ đồ, 50 ca, 200 bước và 59 caption Chương 5. Cơ chế phân biệt hộp thoại iOS, điều khiển app và màn hình cũ; không coi ảnh là bằng chứng ca đã đạt.

Đã kiểm: 100 hình nhúng toàn báo cáo; toàn bộ bảng và văn bản thân giữ nguyên ngoài đoạn giải thích cách đọc hình; 38 PNG/SVG được rà chữ/đường dẫn; liên kết nguồn và ZIP hợp lệ. Word render 191 trang, thân ổn định sau cập nhật mục lục; 176 heading và 85 caption đúng đích; Chương 1–4 giữ nguyên nội dung/phân trang. Đã xem các trang thay đổi và A36 ở kích thước đầy đủ. Không sửa app, không chạy Flutter analyze/test/build hoặc xóa ảnh thật. Tiếp theo là thu bằng chứng thực thi theo các ca đã đặc tả khi nghiệm thu.

### REPORT-APPENDIX-09 — Phụ lục A–H bản M1 (11/12/2026)

Đã tạo `report/LTTTBMB-M1-bo-sung-phu-luc-A-H.docx` từ bản người dùng gửi trên Desktop. Thêm tám phụ lục sau tài liệu tham khảo: yêu cầu, UML/luồng, thư viện, danh mục 50 test case/phiếu kết quả, ảnh giao diện, khởi chạy, mã tiêu biểu, cây thư mục/dữ liệu. Cây thư mục bổ sung build/sites/tệp cấu hình theo ảnh người dùng. Giữ các hình UML/UI tại chương gốc và tham chiếu trong phụ lục. Không bổ sung lời mở đầu/cảm ơn trong lần này.

Đã kiểm: 66 bảng gốc không đổi, 100 hình và các phần styles/header/footer giữ nguyên; văn bản gốc giữ thứ tự ngoài cập nhật số trang mục lục. Thêm 11 bảng và 8 heading phụ lục. Render 206 trang ổn định sau cập nhật; 269 đích mục lục/danh mục hình đúng vị trí. Đã rà các trang phụ lục và mục lục, mã/cây thư mục hiển thị được. Chỉ hoàn thành tài liệu, không chạy kiểm thử/build ứng dụng hoặc xóa ảnh. Tiếp theo là người dùng rà bản Word và ghi nhận kết quả thực thi riêng theo Chương 5.

### REPORT-CODE-IMAGE-10 — Mã phụ lục dưới dạng ảnh (11/12/2026)

Đã tạo `report/LTTTBMB-M1-phu-luc-code-dang-anh.docx` và `assets/appendix-code/` gồm 10 PNG cùng manifest nội dung. Thay 4 khối lệnh terminal và 6 đoạn Dart ở Phụ lục F–G bằng ảnh nền sáng, tô cú pháp; giữ nguyên mã và thụt dòng. Giữ phần giải thích dạng văn bản và cây thư mục H. Gom tiêu đề/nguồn với ảnh để không tách trang. Bản trước giữ nguyên. Không sửa/chạy mã ứng dụng.

Kiểm tra bản mã dạng ảnh: đối chiếu nguyên văn 10 khối, giữ toàn bộ văn bản ngoài khối mã và 77 bảng, 100 ảnh cũ cộng 10 ảnh mới; styles/header/footer không đổi. Render cuối 207 trang, phân trang thân ổn định, 269 mục tra cứu đúng trang. Đã xem các ảnh mã và trang F–G sau dàn; không thực thi test/build app. Tiếp theo: người dùng rà bản Word.
