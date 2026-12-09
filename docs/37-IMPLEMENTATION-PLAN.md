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
