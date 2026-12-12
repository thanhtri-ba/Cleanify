# 37 — Roadmap, implementation plan và task breakdown

## Mục đích và phạm vi

Chia việc tiếp theo theo dependency. Đây là kế hoạch đề xuất; phiên hiện tại chỉ được giao viết tài liệu. Các task sửa code bên dưới chưa được phép bắt đầu từ riêng kế hoạch này.

## Task và dependency

| Task ID | Công việc / đầu ra | Dependency | File/khu vực ảnh hưởng | Acceptance / Definition of Done |
| --- | --- | --- | --- | --- |
| DOC-01 | README và bộ tài liệu nền tảng, index, status, decision log | Không | README, AGENTS, CONTRIBUTING, CHANGELOG, docs | Liên kết hợp lệ, trạng thái không mâu thuẫn, giả định tách khỏi hiện trạng |
| DOC-03 | Thiết kế README trực quan và bộ tài nguyên giới thiệu app | DOC-01 | README, docs/assets/readme, changelog/status | Có logo, poster, UI preview có nguồn, model board, badge đúng dữ liệu; kiểm render và liên kết |
| DOC-02 | Viết sâu đặc tả theo phản hồi người dùng | DOC-01 | Requirements, architecture, data, grouping, UX, security, quality, plan, release, overview và nhật ký | Có ví dụ, luồng lỗi, hợp đồng dữ liệu, test case và kiểm liên kết; chỉ tài liệu |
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

## Work package chi tiết cho các bước ưu tiên

### ARCH-01 — Chốt đường chạy thật trước khi sửa

**Mục tiêu:** bỏ sự mơ hồ giữa comment, thuật toán thuần và hành vi UI. **Điều kiện trước:** đọc bộ docs và code hiện tại; chưa cần thiết bị để hoàn thành bản đồ tĩnh. **Phạm vi:** chỉ truy vết và đặc tả; không đổi ngưỡng.

1. Lập bảng `main → ScanService → DinoEmbedder/grouping → dungNhom → UI`.
2. Đánh dấu trường nào scanner tạo, trường nào chỉ có trong test: contentHash, exact, modelCosine, pdqHamming, GroupKind.
3. Lập từng caller xóa: nơi tạo danh sách, nơi lọc keeper/protection, kiểu kết quả và nơi cập nhật state.
4. Truy native method từ Dart tới Swift/Kotlin; method thiếu handler phải ghi unsupported rõ.
5. So default config với service config thực tế; ghi các nhánh bỏ qua gate và ngoại lệ ảnh xoay.
6. Chuyển mỗi mâu thuẫn thành issue có cách tái hiện và quyết định nghiệp vụ cần chốt.

**Deliverable:** bảng luồng, cập nhật grouping/data/security, test plan có fixture. **DoD:** mỗi khẳng định quan trọng có symbol/file và phân biệt đọc code với kết quả chạy. **Rủi ro:** vô tình suy pipeline khác là đang hoạt động; xử lý bằng truy import/caller thay vì chỉ tìm tên file.

### SAFE-01 — Đặc tả sửa an toàn xóa để phê duyệt

**Đề xuất thay đổi khi được giao:** ranh giới xóa nhận ID đã xác nhận, áp bảo vệ thủ công/favorite và trả thông tin phân biệt requested/eligible/deleted/kept/failed thay vì chỉ số hoặc boolean không đủ nghĩa. Tên kiểu trả về cuối cùng do task implementation chốt; đây chưa phải API đã tồn tại.

**Subtask theo dependency:**

1. Chốt chính sách bảo vệ và ý nghĩa keeper theo tác vụ (PROD-01).
2. Viết test mục tiêu bằng fake delete API cho cancel, favorite, protection, partial và exception.
3. Enforce policy tại service hoặc ranh giới được thống nhất; không phụ thuộc từng UI tự nhớ lọc.
4. Đồng bộ hai helper `xacNhanDon` đang trùng và các caller để dùng kết quả thực.
5. Sửa cập nhật `_anh` riêng của màn chi tiết: chỉ loại ID hệ thống xác nhận.
6. Thử mở lại snapshot rồi dọn; nếu cần tách phần DATA-02 trước thì cập nhật dependency.
7. Thử release trên thiết bị bằng ảnh tổng hợp sau khi test logic đạt.

**File dự kiến:** scan_service, nhom_chung, nhom_page, chi_tiet_page, thu_vien_page, test tương ứng; chỉ sửa file cần thiết sau khi truy caller. **Acceptance:** TC-DELETE-01/02 và TC-RESTORE-01 đạt; không mất ảnh được giữ; kết quả rỗng không làm ảnh biến mất khỏi UI. **Fallback:** nếu chưa thể bảo đảm một đường dọn thì ghi issue và đề xuất vô hiệu hóa đường đó để review, không tự phát hành.

### DATA-01 — Thêm ảnh album không làm mất dữ liệu

**Điều kiện:** xác nhận “thêm” là tích lũy. **Kế hoạch:** sao chép input nếu cần → tạo tập hợp từ IDs cũ trước mọi mutation → cập nhật kho → ghi file → kiểm load lại. Thử `[A,B]+[B,C]`, input rỗng, input alias với ids cũ và lỗi ghi. Cần chốt phản hồi UI khi RAM cập nhật nhưng file không ghi được; không nhận pass chỉ dựa state trong cùng phiên.

**Deliverable:** thay đổi nhỏ ở album_store, test hành vi và cập nhật data docs. **DoD:** ảnh cũ còn sau reload, duplicate ID không tăng thêm, lỗi ghi có chính sách rõ. Chưa tự mở rộng thành đồng bộ album hệ thống.

### DATA-02 — Phục hồi và cache có tính toàn vẹn

Tách thành hai phần review độc lập: (A) snapshot/feature index và (B) cache freshness. Phần A ưu tiên trước thử dọn sau mở lại vì có nguy cơ lỗi sau khi OS xóa. Không buộc thêm database để giải quyết lỗi index.

- A1: fixture snapshot có nhóm nhưng feature list rỗng; mock xóa một ID.
- A2: quyết định khôi phục feature từ cache, lazy rebuild hay cập nhật asset không dựa index feature; ghi ADR trade-off.
- A3: kiểm mất quyền/ảnh mất, schema cũ và file dang dở.
- B1: xác định metadata thay đổi ảnh đáng tin trên hai nền tảng.
- B2: chọn fingerprint freshness và version policy, đo chi phí warm scan.
- B3: test sửa giữ ID, thay model/tiền xử lý, cache version cũ và thiếu đĩa.

**Acceptance:** không sai mapping ID-feature; không dùng feature cũ sau thay nội dung theo chính sách; dữ liệu cũ đọc/fallback có bằng chứng; cache và dữ liệu album không bị xử lý cùng một chính sách xóa.

### QA-01 — Baseline trước tối ưu

**Đầu ra phải review được:** manifest ảnh thử, nhãn độc lập, môi trường, config service, số đo cold/warm, kết quả từng AC và danh sách case chưa chạy. Không chỉ chụp màn hình số nhóm.

Thứ tự: unit/fake cho rủi ro dữ liệu → thiết bị với tập 24 ảnh → tập thực được phép → các mức 100/500/2.000 → phân tích lỗi theo nhóm và nền tảng. Có thể phát hiện test cũ mâu thuẫn default config; chốt nghiệp vụ trước cập nhật expectation.

**Gate:** chưa có baseline thì PERF-01 chưa được chứng minh tối ưu. Nếu chưa chọn thiết bị mục tiêu, ghi số đo khám phá và không tuyên bố đạt SLA.

## Điều kiện không vượt phạm vi

Tất cả work package trên là nội dung kế hoạch để review. Việc viết chi tiết không tự cho phép sửa ứng dụng, xóa ảnh thật, thêm dịch vụ hoặc phát hành. Task tài liệu có thể tiếp tục; implementation cần chỉ dẫn người dùng theo phạm vi cụ thể.

## CH3-DIAGRAMS-01 — Sơ đồ minh họa Chương 3

Tài liệu được giao: tạo 7 PNG/SVG cho ca sử dụng, quy trình quét, tuần tự, kiến trúc, lớp, dữ liệu và hợp đồng xóa ảnh; chỉ thay tài liệu. Đầu ra tại `docs/assets/chapter-3/diagrams/`, có hướng dẫn phạm vi và vị trí chèn. Kiểm hình, XML và gói ZIP; không thay code ứng dụng.

## CH4-CODE-01 — Ảnh mã nguồn cho báo cáo

Xuất 12 trích đoạn từ mã Cleanify thành PNG có tô màu và số dòng; kèm TXT, manifest, ZIP và Word riêng. Chỉ bổ sung tài liệu, không thay code ứng dụng. Kiểm font tiếng Việt, đối chiếu trích đoạn và render toàn bộ Word.

## CH4-DOCX-01 — Bổ sung Chương 4 vào báo cáo

Theo yêu cầu, viết và ghép Chương 4 vào bản sao LTTTBMB.2.docx: nội dung 4.1–4.8, 12 ảnh mã nguồn và một sơ đồ trình tự, cập nhật mục lục/danh mục hình. Giữ nguồn và nội dung chương trước; không dùng preview web làm screenshot Flutter. Kiểm render, liên kết ảnh, thứ tự nội dung và số trang.

## CH5-DOCX-01 — Bổ sung Chương 5 và sơ đồ kiểm thử

Bổ sung bản Word Chương 1–5 từ bản Chương 1–4; mở rộng ca kiểm thử Cleanify, thêm sơ đồ tự dựng và các bảng đặc tả, cập nhật mục lục/danh mục hình theo bản render. Giữ nguồn và chương trước; không thay code hoặc chạy xóa ảnh. Phân biệt phương pháp, phát hiện đọc mã và kết quả thực nghiệm chưa thu. Kiểm toàn bộ bố cục và tính toàn vẹn nội dung cũ trước giao.

CH5-DOCX-01 hoàn thành phần tài liệu: nguồn đã được người dùng lưu/đổi tên thành LTTTBMB-1,4.docx trong lúc làm; dùng bản mới đó. Đầu ra có 19 trang Chương 5, 7 sơ đồ, 4 bảng, 22 ca; đã render và đối chiếu nội dung trước, số trang mục lục. Không đồng nghĩa các ca kiểm thử ứng dụng đã được thực thi hoặc nghiệm thu.

## CH5-CASES-02 — Đặc tả test case thực tế chi tiết

Mở rộng Word Chương 1–5 bằng mục 5.2.7 mô tả từng ca: bối cảnh, tiền điều kiện/dữ liệu, bước kiểm tra, kết quả mong đợi và bằng chứng. Giữ 22 ca tổng hợp làm bảng tra cứu, bổ sung kịch bản thực tế và ca xuyên lớp; cập nhật mục lục/số trang. Chỉ viết đặc tả, không sửa ứng dụng hay xóa ảnh thật. Giữ bản nguồn, kiểm nội dung cũ và render kết quả.

CH5-CASES-02 hoàn thành đặc tả: 41 ca, 164 bước trong Word riêng; giữ nội dung cũ, cập nhật mục lục/danh mục hình và kiểm bản render 123 trang. Các ca chưa được thực thi; không thay đổi mã ứng dụng.

## CH5-EVIDENCE-03 — Minh chứng giao diện từ 29 ảnh người dùng

Bổ sung mục 5.8 vào bản Word riêng, giữ nội dung các chương trước: sắp 29 ảnh thành 18 hình; đánh dấu đỏ vùng thao tác/kết quả bằng lớp đồ họa, giữ ảnh gốc; mô tả các nhánh thực tế và năm kịch bản bổ sung chưa có bằng chứng. Đối chiếu giới hạn trang Video lớn/Ảnh màn hình với mã nguồn. Chỉ sửa tài liệu; không chạy xóa ảnh hoặc sửa ứng dụng. Kiểm cấu trúc, nội dung giữ lại, mục lục và bản render trước khi giao.

CH5-EVIDENCE-03, điều chỉnh trình bày theo phản hồi: thay vòng tròn bằng khung chữ nhật khớp ô/nút, đường dẫn và ghi chú có số đặt ngoài ảnh; thiết kế bốn thông báo bổ sung, ghi rõ minh họa đề xuất. Tạo bản Word mới và gói ảnh thiết kế lại; giữ ảnh gốc và phiên bản trước. Không triển khai thông báo vào ứng dụng.

CH5-EVIDENCE-03 hoàn thành phần tài liệu: bản thiết kế lại dùng mục 5.9 để giữ mục 5.8 Tổng kết chương; 159 trang, 29 ảnh thật kèm ghi chú và 4 mẫu thông báo đề xuất. Đã kiểm cấu trúc giữ nguyên thân báo cáo, số trang tra cứu và bản render. Không đồng nghĩa hoàn thành hoặc nghiệm thu tính năng ứng dụng.

## CH5-EVIDENCE-04 — Chữ ghi chú lớn và thông báo trong khung app

Theo phản hồi người dùng, tăng chữ ghi chú từ 27 lên 38 px, giảm chiều rộng cột ghi chú và bỏ nền cột cao trống; đặt bốn thông báo đề xuất trong màn hình Cleanify. Tạo bộ ảnh và Word phiên bản riêng; giữ nội dung, số thứ tự và ảnh gốc. Kiểm ảnh, nội dung giữ lại và render Word. Không sửa code ứng dụng.

CH5-EVIDENCE-04 hoàn thành: 31 ảnh cập nhật, Word riêng 159 trang và ZIP; kiểm nội dung/số trang giữ nguyên và hình không tràn. Không triển khai giao diện vào ứng dụng.

## CH5-EVIDENCE-05 — Bộ 40 ảnh thực tế, test case và hướng dẫn sử dụng

Dùng 40 ảnh người dùng cung cấp, đánh số A01–A40, khung chữ nhật sát từng điều khiển/kết quả và ghi chú chữ lớn. Phân biệt bộ ảnh trước với các ảnh mới về quyền giới hạn, Video lớn và Ảnh màn hình; giữ ảnh lặp nhưng ghi rõ không phải lần chạy độc lập. Tạo ZIP ảnh và cập nhật mục minh chứng Chương 5 trong bản Word riêng, bổ sung luồng sử dụng và ca đối chiếu thực tế. Giữ thay đổi mã nguồn có sẵn, không sửa ứng dụng; kiểm tọa độ, nguồn ảnh, cấu trúc Word và bản render.

CH5-EVIDENCE-05 hoàn thành phần tài liệu: 40 ảnh A01–A40 có khung chữ nhật, đường dẫn và ghi chú; 10 bước hướng dẫn sử dụng và 18 ca TC-MC với 72 bước đối chiếu. Word riêng giữ thân báo cáo trước mục 5.9 và các bảng; ZIP gồm ảnh gốc, ảnh đánh dấu, manifest và ca kiểm thử. Kiểm cấu trúc, nguồn ảnh, tọa độ, mục lục và bản render; không thực thi ca trên ứng dụng, không xóa ảnh thật. A28/A30 và A29/A31 là ảnh lặp; chưa có bằng chứng đầy đủ cho xóa ảnh, CSV hoặc video có dữ liệu.

## CH5-DETAIL-06 — Viết lại chương kiểm thử có hình theo từng ca

Theo yêu cầu, tổ chức lại toàn bộ Chương 5: giải thích Cleanify cho người mới, cách chuẩn bị dữ liệu/môi trường, hướng dẫn theo luồng, ca kiểm thử gắn hình tại chỗ, cách đọc kết quả và đánh giá giới hạn. Giữ mã/ngữ nghĩa 41 ca kỹ thuật đã có; bổ sung ca các công cụ và giao diện trong ảnh mới. Ảnh chụp minh họa giao diện; ca nội bộ chưa có ảnh thực thi dùng sơ đồ giải thích riêng, ghi rõ không là kết quả chạy. Giữ Chương 1–4 và tài liệu tham khảo trong bản Word mới; chỉ sửa tài liệu. Kiểm nội dung, ánh xạ ca–hình, nguồn ảnh, cấu trúc và render, mục lục/số trang.

CH5-DETAIL-06 hoàn thành tài liệu: viết lại toàn Chương 5 với khoảng 22.000 từ theo cách đếm khoảng trắng, 10 mục hướng dẫn và 50 ca/200 bước, kèm 59 hình ngay trong các ca (26 hình trích vùng ảnh thực tế, 33 sơ đồ đặc tả). Giữ ý nghĩa 41 mã kỹ thuật; bổ sung 9 ca giao diện/công cụ. Word 163 trang; Chương 5 từ trang in 84–159. Đã render, rà bố cục mới, kiểm số trang ổn định qua hai lần render, 261 đích tra cứu, nguồn ảnh/crop, ZIP và liên kết. Giữ nguyên XML Chương 1–4/tài liệu tham khảo cùng styles/section/header/footer. Không sửa ứng dụng, không thực thi ca Flutter hoặc xóa ảnh. Kết quả chạy và số đo chưa có vẫn ghi chưa kiểm chứng.

## CH5-DIAGRAM-07 — Thiết kế lại 33 sơ đồ test case

Theo phản hồi về ba ô trống lớn: thay 33 hình sơ đồ bằng bố cục mô tả đúng tình huống (trạng thái quyền, tập ID xóa, quan hệ ảnh, pipeline, cache, album, vòng đời và đo lặp). Bỏ tiêu đề/đoạn cảnh báo đỏ dài trong hình; giữ phân biệt đặc tả với kết quả chạy bằng chú thích phù hợp. Giữ toàn bộ nội dung, ảnh chụp và kích thước hình trong bản Word mới; chỉ thay ảnh nhúng. Kiểm đủ 33 hình, nội dung không đổi, render và phân trang; cung cấp PNG/SVG và ZIP riêng. Không sửa mã ứng dụng.

Phạm vi bổ sung theo phản hồi tiếp: thiết kế lại cả 26 hình giao diện, dùng ảnh đầy đủ trong khung thiết bị thay các mảnh cắt; căn đều, khung đánh dấu tiết chế, ghi chú tách rõ. Giữ nguyên nội dung ảnh thật, không dựng giao diện hoặc kết quả chạy giả. Kích thước hình giao diện có thể thay đổi để đọc được; cập nhật lại phân trang/mục lục sau khi thay.

CH5-DIAGRAM-07 hoàn thành: 33 sơ đồ tình huống thay bố cục ba ô lớn, 26 hình giao diện thay mảnh cắt bằng màn hình đầy đủ và khung thiết bị. Có 59 PNG, 59 SVG, manifest và ZIP; ảnh gốc và bản trước giữ nguyên. Word mới 178 trang, Chương 5 trang in 84–174, đã cập nhật và xác minh 261 đích tra cứu. Giữ 50 ca/200 bước và tất cả bảng; chỉ điều chỉnh một đoạn mô tả cách trình bày hình cùng một caption A22 trùng. Đã kiểm kích thước/tỷ lệ ảnh nhúng, nguồn SHA-256, SVG/XML và biên chữ, bố cục render, phân trang ổn định, ZIP/liên kết và diff. Không sửa ứng dụng hoặc chạy ca thực nghiệm.

## CH5-CALLOUT-08 — Đường chỉ dẫn ngoài ảnh, công dụng và cơ chế

Theo yêu cầu, bổ sung thẻ chú thích ngoài ảnh cho từng vùng UI đánh dấu, nối bằng đường dẫn có số. Mỗi thẻ ghi tên điều khiển, Công dụng và Cơ chế bằng ngôn ngữ dễ hiểu; giữ ảnh nguyên màn hình và các sơ đồ mới. Đối chiếu cơ chế với code đang được import và phân biệt điều khiển hệ điều hành/giao diện cũ. Tách các ảnh ghép thành phần hình có ghi nguồn để chữ không quá nhỏ. Tạo Word mới và bộ PNG/SVG/JSON; giữ 50 ca, bảng, chương trước và ảnh gốc. Kiểm nguồn, đường nối, biên chữ, nội dung giữ lại, phân trang và tra cứu. Chỉ sửa tài liệu; không triển khai code hoặc xóa ảnh.

Hoàn thành tài liệu CH5-CALLOUT-08: 38 bảng hình chú thích, 39 phần giao diện trong Word, giữ 33 sơ đồ. Đã đối chiếu bảng/văn bản thân, render 191 trang ổn định, kiểm 261 đích mục lục/hình, liên kết và ZIP; rà bố cục phần thay đổi. Không thay đổi trạng thái triển khai ứng dụng hoặc kết quả thực thi kiểm thử.

## REPORT-APPENDIX-09 — Bổ sung phụ lục A–H vào bản M1

Người dùng đã yêu cầu chèn bản phụ lục đã đọc vào Word mới nhất trên Desktop. Phạm vi: tạo bản Word riêng trong docs/report, thêm tám phụ lục sau tài liệu tham khảo, cập nhật mục lục và kiểm tra phân trang; giữ nội dung, hình và bảng gốc. Không bổ sung lời mở đầu/cảm ơn trong nhiệm vụ này, không sửa mã ứng dụng. Kiểm tra: đối chiếu nội dung trước/sau, số ảnh/bảng, render và đích mục lục.

REPORT-APPENDIX-09 hoàn thành: bản Word riêng 206 trang, tám phụ lục và 11 bảng mới; 66 bảng/100 hình gốc giữ nguyên. Đã render, kiểm 269 đích tra cứu và rà bố cục; không triển khai hoặc nghiệm thu tính năng ứng dụng.

## REPORT-CODE-IMAGE-10 — Đoạn mã phụ lục dạng ảnh

Theo yêu cầu, chuyển 10 khối lệnh/mã trong Phụ lục F–G thành PNG rõ nét, tô cú pháp, nền sáng để đọc/in trong Word; giữ nguyên nội dung mã và phần giải thích. Cây thư mục H giữ dạng văn bản. Tạo Word mới, giữ các chương trước, cập nhật mục lục và kiểm render. Không chỉnh mã ứng dụng.

REPORT-CODE-IMAGE-10 hoàn thành: 10 PNG thay khối mã F–G, 110 hình nhúng, 77 bảng giữ nguyên, render 207 trang và 269 đích mục lục được kiểm tra. Đã rà chữ/khung và liên kết tiêu đề với ảnh.
