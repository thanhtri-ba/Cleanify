# 04 — Yêu cầu, user stories và luồng sử dụng

## Mục đích và cách đọc

Tập hợp yêu cầu chức năng và phi chức năng để chốt MVP. “Có code” là quan sát hiện trạng; “Đề xuất” cần được duyệt và kiểm thử, không phải chứng nhận tính năng đạt yêu cầu.

## Yêu cầu chức năng

| ID | User story / yêu cầu | Hiện trạng | Acceptance criteria đề xuất |
| --- | --- | --- | --- |
| FR-01 | Tôi chọn phạm vi ảnh ứng dụng được truy cập | Có xin quyền và cờ limited | Từ chối quyền không crash; limited chỉ hiển thị số liệu tập được cấp |
| FR-02 | Tôi quét ảnh để xem nhóm gợi ý | Có DINOv2 và giới hạn 2.000 | 0 ảnh, 1 ảnh, 2.000 và 2.001 ảnh có kết quả/trạng thái rõ; không tuyên bố đã quét đủ khi bỏ ảnh |
| FR-03 | Tôi tạm dừng hoặc hủy khi cần | Có trạng thái điều khiển quét | UI phản hồi; tài nguyên được giải phóng; hủy không dẫn đến xóa ảnh |
| FR-04 | Tôi so sánh ảnh và điều chỉnh độ nhạy | Có nhóm và điều chỉnh ngưỡng | Không gọi cosine là xác suất; đổi mức không làm mất ảnh đã bảo vệ |
| FR-05 | Tôi giữ lại ảnh quan trọng | Có bảo vệ thủ công và ảnh yêu thích | Mọi đường dọn đều giữ ảnh được bảo vệ theo chính sách đã chốt |
| FR-06 | Tôi xác nhận trước khi xóa | Có UI gọi dịch vụ xóa | Hủy xác nhận không gọi API xóa; chỉ cập nhật các ID hệ thống trả về đã xóa |
| FR-07 | Tôi mở lại để xem lần quét trước | Có `lan_quet.json` | Ảnh mất quyền/đã xóa ngoài app được xử lý rõ, không dùng snapshot như dữ liệu mới |
| FR-08 | Tôi tổ chức ảnh vào album ứng dụng | Có `albums.json` | Thêm ảnh lần hai không làm mất danh sách cũ nếu nghiệp vụ là thêm tích lũy |
| FR-09 | Tôi đổi giao diện sáng/tối và khung cảnh | Có kho thiết lập | Thiết lập được nạp khi mở lại, fallback khi file hỏng |

## Use cases chính

**UC-01 — Quét:** người dùng mở app → xin quyền → chọn tập được phép → kiểm số ảnh → đọc cache/thumbnail → trích đặc trưng → gom → xem kết quả. Ngoại lệ: từ chối quyền, không có ảnh, vượt giới hạn, lỗi model, ảnh không đọc được, hủy. Kết quả một phần phải phân biệt với quét đủ.

**UC-02 — Dọn:** mở nhóm → so sánh → bảo vệ/chọn ảnh → xem xác nhận → xác nhận hệ thống nếu có → nhận danh sách ID thực sự đã xóa → cập nhật nhóm. Mọi ID không được hệ thống xác nhận vẫn giữ trong kết quả; khả năng khôi phục do hệ điều hành quản lý.

```mermaid
flowchart TD
    A[Mở ứng dụng] --> B{Có quyền ảnh?}
    B -->|Không| C[Giải thích và mở cài đặt]
    B -->|Có hoặc limited| D[Kiểm tra phạm vi và giới hạn]
    D --> E[Quét và gom nhóm]
    E --> F[Xem và bảo vệ ảnh]
    F --> G{Xác nhận dọn?}
    G -->|Hủy| F
    G -->|Đồng ý| H[Gửi yêu cầu xóa hệ thống]
    H --> I[Cập nhật ID được xác nhận đã xóa]
```

## Yêu cầu phi chức năng đề xuất

| ID | Yêu cầu | Cách kiểm chứng |
| --- | --- | --- |
| NFR-01 | Không xóa ảnh ngoài tập được xác nhận | Ghi nhận ID trước/sau; thử hủy và lỗi một phần |
| NFR-02 | Hiệu năng phù hợp thiết bị mục tiêu | Đo cold/warm scan, p50/p95, peak RAM, dung lượng cache trên cùng dữ liệu |
| NFR-03 | Dữ liệu và quyền riêng tư rõ ràng | Kiểm kê file, log, dump và kết nối mạng; duyệt nội dung chia sẻ |
| NFR-04 | Khả năng phục hồi | Thử file hỏng, thiếu model, mất quyền và thư viện thay đổi khi app đóng |
| NFR-05 | UI dễ đọc và điều hướng ổn định | Sáng/tối, màn nhỏ, cỡ chữ lớn và nút xác nhận/hủy truy cập được |

Các ngưỡng hiệu năng và chất lượng số học chờ chốt tại task PROD-01; không dùng thời gian ước lượng UI làm SLA. Liên quan: [chất lượng](29-QUALITY-AND-ACCEPTANCE.md), [an toàn dữ liệu](20-SECURITY-AND-DATA-SAFETY.md).

## Đặc tả nghiệp vụ chi tiết

Các hợp đồng dưới đây là **đề xuất để nghiệm thu**, không phải tuyên bố code hiện tại đáp ứng toàn bộ. Mục “đối chiếu” cho biết hành vi đã đọc được và phần cần sửa khi có yêu cầu triển khai.

### FR-01 — Cấp quyền và xác định phạm vi thư viện

**Tác nhân:** người sử dụng điện thoại. **Điểm bắt đầu:** nhấn quét hoặc thay đổi tập ảnh được cho phép. **Dữ liệu đầu vào:** trạng thái quyền hệ điều hành và tập asset ứng dụng thực sự truy cập được. **Đầu ra:** phạm vi quét, trạng thái limited và hướng xử lý nếu không có quyền.

| Trường hợp | Xử lý nghiệp vụ mong muốn | Không được suy ra |
| --- | --- | --- |
| Chưa cấp quyền | Giải thích mục đích rồi mở yêu cầu hệ thống | Người dùng đồng ý mọi quyền chỉ vì nhấn quét |
| Đã từ chối | Không đọc ảnh; có đường mở cài đặt khi phù hợp | Thư viện rỗng hoặc không có ảnh trùng |
| Limited | Đọc tập được cấp và ghi rõ phạm vi ở kết quả | Số ảnh được cấp là tổng ảnh trên điện thoại |
| Cấp đầy đủ | Đọc số ảnh và áp dụng giới hạn hiện tại | Không còn ảnh lỗi hoặc ảnh cloud chưa truy cập được |
| Quyền thay đổi khi app đóng | Đọc lại quyền ở phiên tiếp theo; đối chiếu dữ liệu cũ | Snapshot là bằng chứng quyền vẫn còn hiệu lực |

**Ví dụ:** điện thoại có 8.000 ảnh nhưng chỉ cấp 120 ảnh. Phạm vi có thể quét là 120; câu kết quả đề xuất là “Đã phân tích 120 ảnh được cho phép”, không phải “Đã kiểm tra toàn bộ thư viện”. Nếu cấp toàn bộ 8.000 ảnh, scanner hiện báo vượt 2.000; không tự cắt lấy 2.000 ảnh rồi báo đã quét đủ.

**Đối chiếu:** `quet()` dùng `requestPermissionExtend`, `hasAccess`, `PermissionState.limited`; `chonThemAnh()` dùng `presentLimited` và đọc lại trạng thái; `moCaiDatQuyen()` mở cài đặt. Cần test cả trường hợp bảng chọn không mở được và trường hợp trở lại app nhưng quyền không đổi.

### FR-02 — Quét và phân biệt đã duyệt với đã phân tích

**Điều kiện trước:** không có phiên đang quét; có quyền ảnh; tập thư viện hợp lệ. **Đơn vị xử lý:** asset ảnh, không phải video. **Đầu ra:** tập ảnh phân tích được, nhóm gợi ý, số ảnh không đọc được, phạm vi quyền và thời điểm quét.

1. Khởi tạo trạng thái phiên và xóa kết quả của lần chạy trong RAM theo hành vi hiện có.
2. Đọc danh sách ảnh theo thời gian tạo giảm dần; kiểm số lượng trước khi tải model.
3. Với từng lô 4 ảnh: tra cache, đọc thumbnail cho ảnh thiếu cache, tiền xử lý và trích embedding.
4. Cập nhật số asset đã đi qua vòng lặp; gom dần nếu có đủ dữ liệu.
5. Kết thúc đọc: lưu cache, gom cuối, thử ảnh xoay lẻ và lấy kích thước ảnh trong nhóm.
6. Xuất kết quả, kèm phần không được phân tích nếu có.

**Ví dụ đối chiếu bộ đếm:** quét 120 asset, 116 ảnh có đặc trưng, 4 ảnh không đọc được. `daQuet = 120` không có nghĩa model đã phân tích đủ 120; `khongDocDuoc = 4`. UX cần hiển thị hai thông tin, tránh một thanh 100% che mất ảnh bị bỏ qua.

**Trạng thái biên:** 0 ảnh trả thông điệp phù hợp; 1 ảnh không có cặp để gom; 2.000 ảnh là biên được phép; 2.001 ảnh dừng ở kiểm số lượng. Không tăng giới hạn như một thao tác tài liệu.

**Lỗi cuối phiên:** code có thể cứu nhóm đã có khi một bước sau lỗi. Nghiệp vụ đề xuất yêu cầu nêu rõ bước chưa hoàn tất; `pha = xong` riêng lẻ không chứng minh các bước đều thành công.

### FR-03 — Pause, resume và hủy

Pause có nghĩa dừng trước lô tiếp theo khi pipeline đến điểm kiểm tra; không hứa native/model đang chạy sẽ bị ngắt tức thời. Resume tiếp tục cùng phiên nếu dữ liệu vẫn hợp lệ. Hủy không xóa ảnh gốc.

**Đối chiếu:** `doiTamDung()` đổi cờ; vòng chờ dùng 120 ms; `huy()` đặt `_huy = true` và bỏ pause. Sau vòng lặp, nhánh hủy đặt trạng thái về `chuaQuet`, xóa nhóm hiển thị rồi return. Cache đã tính có thể được lưu trước nhánh này. Vì vậy “hủy quét” không đồng nghĩa “khôi phục mọi file nội bộ về trước lúc quét”.

**Nghiệm thu:** hủy khi đang pause phải thoát được; bấm quét hai lần không tạo hai phiên; model được đóng ở đường finally; giao diện không biến cache còn lại thành kết quả quét hoàn tất.

### FR-04 — Nhóm ảnh, đại diện và độ nhạy

Nhóm gợi ý có tối thiểu hai ảnh. Đại diện mặc định trong `dungNhom()` ưu tiên số pixel lớn hơn, sau đó thời gian cũ hơn. Đây là heuristic kỹ thuật, không chứng minh ảnh nét nhất, chủ thể đẹp nhất hoặc ảnh người dùng muốn giữ.

Thanh độ nhạy hiện truyền vào `sessionCosine` qua `nguongMoi`; không thay tất cả ngưỡng của thuật toán. Ví dụ tăng lên 0,90 có thể cắt liên kết theo chuỗi nhưng không tự tăng ngưỡng cặp ngoài loạt 0,94 của Android. Thiết kế UX phải giải thích đúng tác động thực tế hoặc có task riêng để thống nhất lại hành vi.

**Quy tắc đề xuất:** đổi ngưỡng không làm mất danh sách bảo vệ; nhóm còn dưới hai ảnh biến mất khỏi danh sách nhóm nhưng ảnh vẫn còn trong thư viện; ảnh không thuộc nhóm không được xem là đã được kiểm chứng độc nhất trên mọi thuật toán.

### FR-05/06 — Chính sách giữ ảnh và xác nhận dọn

Gọi `S` là tập ID người dùng chọn dọn, `P` là tập bảo vệ thủ công, `F` là tập favorite khi bật bảo vệ favorite, `K` là ảnh được chọn giữ theo tác vụ dọn nhóm. Hợp đồng đề xuất:

```text
eligible = unique(S) - P - F - K
request = eligible sau khi đối chiếu quyền và trạng thái ảnh hiện tại
accepted = tập ID hệ điều hành xác nhận đã xóa
UI chỉ loại ảnh thuộc accepted
```

`K` áp dụng cho thao tác “giữ một ảnh mỗi nhóm”, không tự áp vào một tác vụ xóa thủ công chưa có trong MVP. Nếu người dùng bảo vệ hai ảnh trong một nhóm thì giữ cả hai; câu “mỗi nhóm giữ một bản” không đủ chính xác trong trường hợp này.

**Ví dụ:** nhóm A/B/C/D, chọn giữ A, bảo vệ C, D là favorite và tùy chọn favorite bật. Khi yêu cầu dọn B/C/D, tập được gửi xuống hệ thống chỉ gồm B. Nếu tắt bảo vệ favorite thì D có thể được chọn dọn; C vẫn phải giữ theo chính sách bảo vệ thủ công đề xuất.

**Hai lớp xác nhận:** dialog ứng dụng xác nhận ý định; hộp thoại hệ điều hành nếu xuất hiện quyết định quyền thực thi. Đồng ý ở lớp thứ nhất chưa chứng minh xóa thành công. Kết quả `[]` phải giữ nguyên ảnh, kết quả `[B]` chỉ loại B.

**Khoảng trống đã đọc:** service chưa lọc P, màn chi tiết tạo danh sách mọi ảnh trừ keeper, trong khi thư viện có lọc P. Hộp xác nhận trả `true` sau khi gọi service ngay cả khi số xóa bằng 0; màn chi tiết loại cả danh sách yêu cầu khỏi state cục bộ. Những điểm này cần xử lý trước khi nhận đạt FR-05/06.

### FR-07 — Phục hồi phiên cũ

**Đầu vào:** `lan_quet.json` có thể là schema cũ chỉ có số liệu, schema có `phien`, file hỏng hoặc tham chiếu ảnh đã biến mất. **Kết quả mong muốn:** mở app được, phân biệt dữ liệu cũ và dữ liệu mới, không truy cập/xóa ảnh dựa riêng vào ID lưu trước đó.

Ví dụ phiên lưu 200 ảnh hôm qua; hôm nay người dùng xóa 10 ảnh ngoài app và thu hồi quyền 30 ảnh khác. Việc parse JSON thành công không làm 40 ảnh đó trở lại truy cập được. Khi mở ảnh hoặc dọn phải xác minh thực tế; khi quét lại, tổng và nhóm dựa trên tập hiện tại.

Snapshot hiện không chứa đầy đủ đặc trưng để tái tạo trạng thái suy luận trong dịch vụ. Vì vậy cần test “mở lại → đổi ngưỡng/dọn” riêng, không dùng kết quả “mở lại thấy thumbnail” thay cho nghiệm thu toàn bộ phiên.

### FR-08 — Album ứng dụng

Album là tập ID ảnh nội bộ, không phải album hệ thống trừ khi có task riêng triển khai. Nghiệp vụ thêm tích lũy được đề xuất: `ids_after = unique(ids_before + ids_input)`, giữ thứ tự ổn định của ảnh cũ.

Ví dụ album có `[A, B]`, thêm `[B, C]` phải thành `[A, B, C]`. Thêm danh sách rỗng giữ `[A, B]`. Code hiện clear trước khi dựng set nên cần xác nhận/sửa. Quy tắc tên trống, tên trùng, đổi tên, xóa album và dọn ID không còn truy cập được chưa được chốt; không tự thêm các thao tác đó vào MVP.

### FR-09 — Cá nhân hóa

Theme, khung cảnh và trạng thái onboarding có vòng đời lưu riêng. Nghiệm thu tối thiểu gồm đổi theme → đóng/mở lại → cùng lựa chọn; file thiết lập thiếu/hỏng → app mở được bằng fallback. Không dùng đổi theme làm lý do tạo lại ScanService hoặc mất kết quả quét dùng chung.

## Bảng quyết định cần người phụ trách chốt

| Quyết định | Khuyến nghị hiện tại | Hệ quả nếu chọn khác |
| --- | --- | --- |
| Có cho dọn ảnh tương tự? | Cho xem xét thủ công; tách khỏi xác nhận trùng byte | Cần thông điệp và bộ nghiệm thu riêng nếu tự chọn hàng loạt |
| Bảo vệ thủ công có bắt buộc ở service? | Có, để mọi caller cùng chính sách | Nếu chỉ UI, mỗi đường điều hướng phải chứng minh không bỏ lọc |
| Snapshot là kết quả chính thức khi mở lại? | Xem như dữ liệu cũ cần kiểm lại khi hành động | Coi là dữ liệu mới đòi hỏi đồng bộ thay đổi thư viện đầy đủ |
| Ngưỡng performance/quality? | Chọn sau baseline thiết bị và tập đánh giá | Đặt trước cần xác định rõ thiết bị, số ảnh và cách đo |
