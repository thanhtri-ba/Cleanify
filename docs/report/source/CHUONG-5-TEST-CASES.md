# Đặc tả kiểm thử chi tiết Cleanify

41 ca, 164 bước. Đây là đặc tả; chưa có kết quả chạy được ghi nhận. Mục 5.2.7 của Word là bản trình bày để đọc trong báo cáo.

## Quyền truy cập thư viện

### TC-PERM-01 — Người dùng từ chối quyền trong lần sử dụng đầu

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng muốn xem thử ứng dụng nhưng chưa đồng ý cho truy cập ảnh. Đây là tình huống bình thường và không được làm ứng dụng rơi vào vòng chờ.

**Tiền điều kiện và dữ liệu:** Cài mới hoặc đặt lại quyền; thư viện thử có 20 ảnh; chưa có phiên quét cũ.

1. Mở Cleanify và chọn bắt đầu quét.
2. Từ chối trong hộp thoại quyền của hệ điều hành.
3. Quan sát màn hình rồi nhấn bắt đầu thêm một lần.
4. Mở hướng dẫn cài đặt quyền, quay lại ứng dụng nhưng chưa cấp quyền.

**Kết quả mong đợi:** Có thông báo phù hợp; không crash hoặc báo quét thành công; không tạo nhóm giả. Mỗi lần thao tác phải kết thúc trạng thái chờ hợp lý và không phát sinh phiên phân tích ngoài phạm vi được phép.

**Bằng chứng cần thu:** Ảnh chụp trạng thái quyền và lỗi; trạng thái pha quét; nhật ký xác nhận không đi vào suy luận khi không có quyền.

### TC-PERM-02 — Quét tập ảnh được cấp quyền giới hạn

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng chỉ cho phép truy cập một số ảnh riêng lẻ và sau đó thay đổi lựa chọn trong cài đặt hệ thống.

**Tiền điều kiện và dữ liệu:** Thiết bị có hỗ trợ quyền giới hạn; thư viện thử 50 ảnh; lần đầu chỉ chọn 8 ảnh và ghi rõ ID được phép.

1. Cấp quyền giới hạn cho 8 ảnh và bắt đầu quét.
2. Đối chiếu số lượng và các ảnh xuất hiện trong kết quả.
3. Mở cài đặt hệ thống, thêm 3 ảnh vào tập cho phép.
4. Quay lại, thực hiện quét mới và đối chiếu với tập 11 ảnh.

**Kết quả mong đợi:** Kết quả chỉ có ý nghĩa với tập được cấp quyền; không nói đã quét toàn bộ 50 ảnh. Phiên mới nhận đúng phạm vi mới; không xuất hiện ảnh ngoài quyền. Nếu hệ điều hành trả dữ liệu khác dự kiến, ghi lại tập ID thực thay vì chỉ so số lượng.

**Bằng chứng cần thu:** Manifest tập quyền trước/sau, số ảnh đầu vào và danh sách ID kết quả.

### TC-PERM-03 — Thu hồi quyền sau khi đã có kết quả

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng quét xong rồi tắt quyền ảnh trong cài đặt, nhưng Cleanify còn giữ kết quả gần nhất.

**Tiền điều kiện và dữ liệu:** Có snapshot chứa nhóm ảnh thử; quyền truy cập ban đầu đầy đủ.

1. Quét và lưu kết quả của thư viện thử.
2. Chuyển sang cài đặt hệ thống và thu hồi quyền.
3. Mở lại Cleanify, thử vào một nhóm cũ và mở ảnh.
4. Thử bắt đầu phiên mới rồi cấp quyền lại.

**Kết quả mong đợi:** Không crash hoặc mở nhầm ảnh. Ứng dụng phải thể hiện tài nguyên không còn truy cập được và không dùng snapshot để khẳng định quyền hiện tại. Sau cấp lại, người dùng có thể đi vào một phiên quét hợp lệ.

**Bằng chứng cần thu:** Video thao tác, ảnh màn hình sau thu hồi và log lỗi truy cập đã loại thông tin riêng tư.

### TC-PERM-04 — Cấp quyền lại sau khi từ chối

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng thay đổi quyết định sau khi đọc hướng dẫn và quay lại ứng dụng để quét.

**Tiền điều kiện và dữ liệu:** Đang ở trạng thái bị từ chối; thư viện có 20 ảnh hợp lệ.

1. Gọi chức năng hướng dẫn mở cài đặt từ Cleanify nếu có.
2. Cấp quyền ảnh trong cài đặt hệ thống.
3. Quay lại ứng dụng và bắt đầu quét.
4. Thực hiện thêm một lần quay lại màn chủ rồi mở tiến trình.

**Kết quả mong đợi:** Không yêu cầu khởi động lại vô lý nếu luồng hỗ trợ làm mới quyền. Tác vụ đi từ trạng thái lỗi sang phiên hợp lệ; không giữ thông báo lỗi cũ hoặc tạo hai phiên cùng lúc.

**Bằng chứng cần thu:** Chuỗi trạng thái trước/sau và số lần khởi tạo dịch vụ suy luận.

## Quét và điều khiển phiên

### TC-SCAN-01 — Thư viện rỗng và thư viện chỉ có một ảnh

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Ứng dụng được sử dụng trên máy mới hoặc trong phạm vi quyền rất nhỏ.

**Tiền điều kiện và dữ liệu:** Hai fixture độc lập: 0 ảnh và 1 ảnh hợp lệ; làm sạch snapshot trước mỗi lần.

1. Chạy quét trên tập không có ảnh.
2. Quan sát trạng thái kết thúc và khả năng quay lại.
3. Chuyển sang tập một ảnh rồi quét lại.
4. Mở kết quả, kiểm tra số ảnh và số nhóm.

**Kết quả mong đợi:** Tập rỗng không gây chờ vô hạn. Tập một ảnh không tạo nhóm có từ hai phần tử; không nhầm trạng thái không có nhóm với lỗi mô hình. Mọi số liệu phải thống nhất với tập tương ứng.

**Bằng chứng cần thu:** Ảnh màn hình kết thúc hai trường hợp; các bộ đếm và nhóm nhận được.

### TC-SCAN-02 — Thư viện đúng giới hạn và vượt giới hạn

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng có nhiều ảnh và cần biết ứng dụng có rà soát đầy đủ hay không.

**Tiền điều kiện và dữ liệu:** Hai tập 2.000 và 2.001 ảnh trong phạm vi được cấp quyền; manifest độc lập.

1. Quét tập 2.000 ảnh, theo dõi số ảnh thành công và lỗi.
2. Lưu thông tin kết thúc của tập đúng giới hạn.
3. Chuyển sang tập 2.001 ảnh và yêu cầu quét.
4. Đọc thông báo, kiểm xem mô hình và tiến trình có tiếp tục ngoài thiết kế hay không.

**Kết quả mong đợi:** Đầu vào 2.000 ảnh được xử lý theo phạm vi hiện tại; nếu có ảnh lỗi phải được ghi nhận. Với 2.001 ảnh, ứng dụng thông báo vượt giới hạn, không âm thầm lấy 2.000 ảnh rồi trình bày đã quét toàn bộ.

**Bằng chứng cần thu:** Số lượng hệ điều hành trả về, thông báo giới hạn, số ảnh thực sự phân tích; thời điểm tạo phiên mô hình.

### TC-SCAN-03 — Một ảnh không đọc được giữa lô ảnh hợp lệ

**Hình thức:** Kiểm thử tích hợp bằng dữ liệu giả. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Trong thư viện có ảnh hỏng hoặc tài nguyên mất ngay khi ứng dụng đang lấy dữ liệu.

**Tiền điều kiện và dữ liệu:** Giả lập 9 asset A–I; cho E không trả thumbnail hoặc trả lỗi; các ảnh khác có đặc trưng nhận biết riêng.

1. Chạy phiên quét với E nằm giữa danh sách.
2. Ghi thứ tự asset và đặc trưng thành công.
3. Chờ kết thúc rồi mở các nhóm có ảnh sau E.
4. Đối chiếu ảnh hiển thị, ID và vector với manifest.

**Kết quả mong đợi:** E được ghi nhận là không phân tích thành công; ảnh còn lại không bị ghép lệch đặc trưng. Kết quả đã có không mất vô lý và tiến trình hoàn tất không được diễn giải thành chín ảnh đều thành công.

**Bằng chứng cần thu:** Mapping ID–feature, số lỗi và số thành công; báo cáo nhóm cuối.

### TC-SCAN-04 — Tạm dừng để xem ứng dụng khác rồi tiếp tục

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng muốn tạm ngừng tác vụ khi điện thoại đang xử lý nhiều ảnh.

**Tiền điều kiện và dữ liệu:** Tập 100 ảnh chưa có cache; ghi batch size và trạng thái trước khi nhấn.

1. Bắt đầu quét, đợi một vài lô hoàn thành.
2. Nhấn tạm dừng và ghi thời điểm thao tác.
3. Đợi tác vụ đang chạy kết thúc theo ranh giới hỗ trợ; quan sát bộ đếm.
4. Nhấn tiếp tục, chờ hoàn tất rồi đối chiếu với lần quét liên tục cùng cấu hình.

**Kết quả mong đợi:** Không kỳ vọng ngắt native tức thời; sau khi tạm dừng có hiệu lực, không phát sinh công việc mới. Tiếp tục không nhân đôi ID hoặc bỏ mất phần còn lại. Sai khác nhóm nếu có cần truy nguyên cấu hình và ảnh lỗi.

**Bằng chứng cần thu:** Mốc thời gian nhấn/phản hồi, bộ đếm khi dừng, tập ID cuối và thông tin cấu hình.

### TC-SCAN-05 — Hủy khi đang tạm dừng và bắt đầu lại

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng thay đổi ý định trong lúc phiên đang tạm dừng.

**Tiền điều kiện và dữ liệu:** Tập 100 ảnh thử; phiên đang dừng giữa chừng; không có thao tác dọn.

1. Nhấn hủy khi trạng thái tạm dừng đang có hiệu lực.
2. Quay lại màn chủ và quan sát trạng thái.
3. Bắt đầu phiên mới trên cùng tập ảnh.
4. Đợi hoàn tất, kiểm log và ảnh nguồn.

**Kết quả mong đợi:** Vòng chờ tạm dừng kết thúc; không duy trì phiên mô hình cũ song song với phiên mới. Cache hợp lệ có thể được sử dụng lại nhưng phải gắn đúng ID. Không ảnh nguồn nào bị xóa vì hủy quét.

**Bằng chứng cần thu:** Số phiên suy luận mở/đóng, log tác vụ cũ và mới, số ảnh trước/sau.

### TC-SCAN-06 — Nhấn bắt đầu nhiều lần liên tiếp

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng tưởng nút chưa nhận thao tác nên nhấn hai hoặc ba lần.

**Tiền điều kiện và dữ liệu:** Tập 100 ảnh; chưa có phiên đang chạy; có khả năng ghi số lần gọi quét.

1. Nhấn bắt đầu liên tiếp ba lần trong khoảng ngắn.
2. Chuyển qua lại giữa màn chủ và tiến trình.
3. Quan sát bộ đếm, trạng thái nút và số phiên mô hình.
4. Hủy một lần, kiểm còn tác vụ nào tiếp tục hay không.

**Kết quả mong đợi:** Không có nhiều phiên ghi đè cùng danh sách ảnh. Hành vi nút khi đang bận phải rõ ràng; một thao tác hủy không để lại phiên khác chạy ẩn. Nếu chưa có cơ chế chặn, ghi ca không đạt và lưu số lần gọi thực.

**Bằng chứng cần thu:** Đếm lời gọi quét, phiên mô hình, thông báo trạng thái và video thao tác.

### TC-SCAN-07 — Có ảnh mới xuất hiện trong lúc đang quét

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng chụp thêm ảnh hoặc tải ảnh từ ứng dụng khác sau khi phiên đã lấy danh sách đầu vào.

**Tiền điều kiện và dữ liệu:** Tập ban đầu 100 ảnh; chuẩn bị 5 ảnh mới với ID khác và giờ nhập rõ ràng.

1. Bắt đầu quét và ghi manifest danh sách của phiên.
2. Thêm 5 ảnh mới qua hệ điều hành khi phiên chưa xong.
3. Chờ kết thúc, kiểm số ảnh và thông tin tổng.
4. Khởi chạy phiên tiếp theo rồi đối chiếu tập ảnh mới.

**Kết quả mong đợi:** Phiên phải nhất quán với chính sách chốt danh sách đầu vào; không đếm ảnh mới vào mẫu số nhưng không xử lý chúng. Nếu danh sách chỉ lấy đầu phiên, 5 ảnh được xét ở phiên sau và không xuất hiện như đã phân tích ở phiên trước.

**Bằng chứng cần thu:** Manifest hai phiên, thời điểm thêm ảnh và các bộ đếm cuối.

## Tiền xử lý và mô hình

### TC-FEAT-01 — Ảnh ngang, dọc, rất nhỏ và có hướng xoay

**Hình thức:** Kiểm thử đơn vị và tích hợp. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Ảnh được tạo từ nhiều thiết bị nên tỷ lệ khung và thông tin hướng không giống nhau.

**Tiền điều kiện và dữ liệu:** Bốn ảnh thử có tỷ lệ và hướng biết trước; có thể quan sát tensor và đặc trưng trong môi trường phát triển.

1. Cho từng ảnh đi qua hàm tiền xử lý.
2. Kiểm kích thước 168 × 168, RGB, thứ tự chiều và hệ số chuẩn hóa.
3. Chạy nhánh DINOv2 hiện tại.
4. Kiểm vector 384 chiều, giá trị hữu hạn và quan hệ với ID ảnh.

**Kết quả mong đợi:** Đầu vào và đầu ra đúng hợp đồng của nhánh sử dụng. Nếu hướng ảnh hoặc phần cắt không phù hợp, ghi rõ trước khi kết luận lỗi gom nhóm; không chấp nhận vector đúng chiều nhưng liên kết nhầm ảnh.

**Bằng chứng cần thu:** Ảnh thử sau tiền xử lý nếu được phép, kích thước tensor và kiểm tra giá trị vector.

### TC-FEAT-02 — Không thể khởi tạo mô hình

**Hình thức:** Bản thử hoặc mô hình giả. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Bản cài thử bị thiếu asset mô hình hoặc runtime không mở được phiên suy luận.

**Tiền điều kiện và dữ liệu:** Bản thử kiểm soát được lỗi nạp model hoặc lớp giả lập ném lỗi khởi tạo; ảnh đầu vào hợp lệ.

1. Yêu cầu quét khi thành phần mô hình trả lỗi khởi tạo.
2. Quan sát trạng thái lỗi và tài nguyên đã tạo.
3. Quay lại và thực hiện một tác vụ điều hướng bình thường.
4. Phục hồi điều kiện mô hình hợp lệ rồi thử lại.

**Kết quả mong đợi:** Lỗi được ghi là lỗi phiên phân tích, không là kết quả không tìm thấy nhóm. Không giữ trạng thái đang quét vô hạn; tài nguyên từng phần được đóng và có thể thực hiện lại sau khi điều kiện được phục hồi.

**Bằng chứng cần thu:** Loại lỗi, pha quét, số phiên mở/đóng; không thay tệp mô hình của bản sử dụng chính để thử.

### TC-FEAT-03 — Ảnh chỉ nằm trên đám mây và mất mạng

**Hình thức:** Thiết bị thử có thư viện đám mây. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Ảnh hiện trong thư viện nhưng nội dung đầy đủ chưa sẵn có trên điện thoại.

**Tiền điều kiện và dữ liệu:** Thiết bị thử có thư viện đám mây; chọn ảnh đã xác nhận chưa có dữ liệu cục bộ; ghi trạng thái mạng.

1. Quét khi mạng hoạt động và ghi ảnh nào lấy được.
2. Làm lại trong điều kiện mất mạng với ảnh chưa có cục bộ.
3. Quan sát chờ đọc ảnh và khả năng hủy.
4. Khôi phục mạng, thử phiên mới và đối chiếu.

**Kết quả mong đợi:** Không suy ra khả năng xử lý ngoại tuyến của mô hình đồng nghĩa mọi ảnh đám mây đều đọc được. Ảnh không lấy được phải được ghi nhận; không treo không kiểm soát hoặc tạo nhóm từ dữ liệu thiếu. Khả năng thử lại được mô tả theo hành vi thực tế.

**Bằng chứng cần thu:** Tình trạng local/cloud, mạng, thời gian chờ, số ảnh lỗi và log hủy.

## Chất lượng và quy tắc gom nhóm

### TC-GROUP-01 — Chuỗi ảnh liên quan nhưng hai đầu khác nhau

**Hình thức:** Kiểm thử lõi, bổ sung ảnh thực. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Một loạt ảnh di chuyển máy dần từ cảnh A sang cảnh C có thể tạo quan hệ nối lan.

**Tiền điều kiện và dữ liệu:** Fixture vector A/B/C với A gần B, B gần C, A–C yếu; thời gian và config được lưu cùng fixture.

1. Chạy quy tắc nhóm với cấu hình cố định.
2. Kiểm các quyết định ghép cặp và hợp nhất.
3. Thay riêng khoảng cách thời gian, giữ nguyên vector.
4. Đối chiếu từng biến thể với nhãn và điều kiện kiểm soát nhóm đã chốt.

**Kết quả mong đợi:** Có kết quả tái lập và giải thích được theo cấu hình. Ca không đặt một nhóm mong đợi chung cho mọi vector; kỳ vọng phải nêu cụ thể trong fixture. Những nhóm lan sai ở ảnh thực được ghi riêng về kích thước và nguyên nhân.

**Bằng chứng cần thu:** Fixture, cấu hình, báo cáo quyết định và nhóm tham chiếu.

### TC-GROUP-02 — Ảnh giao dịch giống bố cục nhưng khác số tiền

**Hình thức:** Thiết bị thử và fixture quy tắc. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng lưu hai ảnh màn hình ngân hàng có cùng giao diện nhưng nội dung giao dịch khác nhau.

**Tiền điều kiện và dữ liệu:** Hai ảnh tổng hợp không chứa tài khoản thật; khác số tiền, mã và ngày; nhãn tham chiếu là hai thông tin cần giữ riêng.

1. Quét cặp ảnh cùng một số ảnh màn hình đối chứng.
2. Ghi phân loại screenshot, dHash và độ tương đồng khi thu được.
3. Thử riêng nhánh thiếu dHash bằng fixture.
4. Đối chiếu kết quả cuối và lựa chọn được giao diện đề nghị.

**Kết quả mong đợi:** Đánh giá sản phẩm mong đợi không gợi ý coi hai giao dịch là bản thay thế tương đương. Nếu bị gom chung, ghi FP theo quy ước và phân tích giới hạn nội dung, không sửa nhãn để phù hợp mô hình.

**Bằng chứng cần thu:** Ảnh tổng hợp, nhãn, config, nhóm cuối và trạng thái lựa chọn dọn.

### TC-GROUP-03 — Kéo thay đổi ngưỡng nhiều lần liên tiếp

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng muốn xem kết quả nhạy hơn hoặc chặt hơn sau lần quét.

**Tiền điều kiện và dữ liệu:** Phiên có đủ đặc trưng và nhiều nhóm; cố định dữ liệu, ghi giá trị ngưỡng ban đầu.

1. Thay đổi ngưỡng qua ba giá trị đã chọn.
2. Thực hiện lần thay tiếp theo khi kết quả trước còn đang gom lại.
3. Đợi trạng thái ổn định và mở nhóm.
4. Chạy lại độc lập với cấu hình cuối để đối chiếu.

**Kết quả mong đợi:** Kết quả hiển thị tương ứng cấu hình cuối; ID không lỗi hoặc lặp. Ghi rõ tham số nào thực sự thay đổi; không yêu cầu tất cả ngưỡng nội bộ cùng thay. Kết quả cũ không được ghi đè kết quả mới.

**Bằng chứng cần thu:** Chuỗi ngưỡng, thời điểm áp dụng và nhóm ở cấu hình cuối.

### TC-GROUP-04 — Loạt ảnh chân dung khác biểu cảm

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng chụp liên tiếp để chọn một ảnh, nhưng mỗi biểu cảm có thể vẫn có giá trị giữ lại.

**Tiền điều kiện và dữ liệu:** Loạt 6 ảnh được phép sử dụng, thời gian chụp liên tiếp; nhãn nhóm và quy ước giữ ảnh được ghi trước.

1. Quét loạt ảnh trong tập hỗn hợp.
2. Mở nhóm được tìm thấy và xem từng ảnh.
3. Kiểm ảnh đại diện, chọn lại ảnh muốn giữ.
4. Đánh dấu bảo vệ thêm một ảnh rồi kiểm danh sách đề nghị dọn.

**Kết quả mong đợi:** Chất lượng nhóm được đánh giá theo nhãn; quyền quyết định giữ ảnh thuộc người dùng. Ảnh đại diện không được diễn giải là ảnh đẹp nhất chỉ vì độ phân giải lớn. Đổi ảnh giữ không tự thay đổi nội dung nguồn.

**Bằng chứng cần thu:** Nhãn loạt chụp, nhóm cuối, tiêu chí đại diện và ID ảnh giữ/bảo vệ.

### TC-GROUP-05 — Cùng địa điểm nhưng chụp ở hai dịp khác nhau

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Hai ảnh cùng một địa điểm du lịch có bố cục gần nhau nhưng ghi lại những kỷ niệm riêng.

**Tiền điều kiện và dữ liệu:** Hai loạt ảnh cùng địa điểm, cách xa thời gian; người gán nhãn xác định quan hệ riêng trước khi xem kết quả.

1. Đưa hai loạt vào cùng tập đánh giá.
2. Quét với cấu hình thời gian và cosine thực tế.
3. Ghi các cặp hoặc nhóm nối qua hai dịp.
4. Phân tích nếu nhóm sai bằng đặc trưng và các nhánh vượt điều kiện thời gian.

**Kết quả mong đợi:** Đánh giá theo nhãn và công bố trường hợp gom nhầm. Không mặc định cứ khác ngày là chắc chắn bị tách vì thuật toán có nhánh tương đồng mạnh; cần kiểm điều kiện đã dẫn đến quyết định cuối.

**Bằng chứng cần thu:** Thời điểm chụp, nhãn độc lập, config và cặp nối giữa hai loạt.

### TC-GROUP-06 — Ảnh xoay và cắt xén so với ảnh gốc

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng có nhiều phiên bản của ảnh sau chỉnh sửa hoặc nhận lại từ ứng dụng nhắn tin.

**Tiền điều kiện và dữ liệu:** Một ảnh gốc, các bản xoay 90/180/270 độ, một bản cắt và một ảnh khác nội dung; đặt ID riêng.

1. Quét trọn tập trên thiết bị với nhánh thử xoay được ghi nhận.
2. Đợi hoàn tất cả các bước sau gom nhóm ban đầu.
3. Đối chiếu nhóm cuối với nhãn.
4. So riêng evaluator trên đặc trưng sẵn có và giải thích chênh lệch nếu có.

**Kết quả mong đợi:** Không kết luận pipeline đạt chỉ từ evaluator bỏ qua bước xoay. Nếu bỏ sót hoặc gom ảnh đối chứng, ghi FN/FP tương ứng; việc chọn góc không được làm mất liên kết ID của ảnh khác.

**Bằng chứng cần thu:** Manifest biến đổi, config ảnh xoay, nhóm cuối và phạm vi từng công cụ.

### TC-EXACT-01 — Quan hệ trùng tuyệt đối đi qua các lớp dữ liệu

**Hình thức:** Kiểm thử tích hợp bằng fixture. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Nhóm được tạo ở lõi có thể thay đổi ý nghĩa khi đi qua bộ dựng nhóm và getter phục vụ giao diện.

**Tiền điều kiện và dữ liệu:** Fixture A/B có contentHash bằng nhau; một ảnh đối chứng hash khác; không giả định scanner đã tính hash.

1. Chạy lõi với fixture và ghi nhóm chỉ số.
2. Dựng nhóm cho giao diện bằng mapper thực tế.
3. Kiểm cờ exact của ảnh đại diện, allExact và tập dọn an toàn.
4. Đối chiếu toàn chuỗi với hợp đồng trùng tuyệt đối dự kiến.

**Kết quả mong đợi:** Các lớp phải bảo toàn ý nghĩa đã xác định; phát hiện nếu đại diện exact=false làm nhóm bị loại ngoài dự kiến. Test này chỉ chứng minh hợp đồng với hash được cung cấp, không chứng minh đầu vào quét có mã băm.

**Bằng chứng cần thu:** Giá trị từng getter, ID và cờ exact xuyên lớp.

## An toàn khi dọn ảnh

### TC-DELETE-01 — Ảnh được bảo vệ đi qua mọi đường dọn

**Hình thức:** Widget/integration test với API giả. **Ưu tiên đề xuất:** Rất cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng bảo vệ một ảnh rồi thực hiện dọn từ màn chi tiết thay vì màn thư viện.

**Tiền điều kiện và dữ liệu:** Nhóm A/B/C; giữ A; bảo vệ thủ công B; C không bảo vệ; tắt chính sách favorite để cô lập biến.

1. Gọi dọn từ màn thư viện với dịch vụ xóa giả.
2. Đặt lại fixture, thực hiện từ màn chi tiết nhóm.
3. Thử gọi trực tiếp ranh giới service với B/C.
4. Kiểm danh sách gửi API, trạng thái service, màn hình và nguồn giả.

**Kết quả mong đợi:** Chỉ C được phép gửi đến API theo chính sách mong đợi. B vẫn tồn tại ở mọi đường thao tác; nếu chỉ một màn lọc đúng thì ca tổng thể chưa đạt. Không sử dụng ảnh cá nhân để xác minh nguy cơ này.

**Bằng chứng cần thu:** Captured arguments của API, ID còn lại ở hai lớp state và số lần gọi.

### TC-DELETE-02 — Hệ điều hành chỉ xóa một trong hai ảnh

**Hình thức:** Kiểm thử tích hợp với API giả. **Ưu tiên đề xuất:** Rất cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng xác nhận dọn hai ảnh nhưng hệ điều hành chỉ hoàn thành một phần.

**Tiền điều kiện và dữ liệu:** Giữ A; B/C được chọn; fake API nhận B/C và chỉ trả [B].

1. Mở nhóm và xác nhận dọn B/C.
2. Cho API giả trả danh sách chỉ có B.
3. Kiểm state dịch vụ và state riêng của màn chi tiết.
4. Quay lại thư viện, mở C và kiểm thống kê.

**Kết quả mong đợi:** Chỉ B bị loại; C vẫn tồn tại và mở được. Thông báo phản ánh một ảnh được xác nhận xóa; thống kê không trừ hai ảnh. Không dùng toàn bộ danh sách yêu cầu làm danh sách đã xóa.

**Bằng chứng cần thu:** Danh sách yêu cầu, phản hồi [B], ID cuối, ảnh màn hình và thông báo.

### TC-DELETE-03 — Hủy xác nhận hoặc hệ điều hành không xóa ảnh nào

**Hình thức:** Widget/integration test với API giả. **Ưu tiên đề xuất:** Rất cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng đổi ý ở hộp thoại hoặc hệ điều hành trả kết quả rỗng.

**Tiền điều kiện và dữ liệu:** Nhóm A/B/C; chuẩn bị bộ đếm API; tách hai lần chạy độc lập.

1. Lần một: mở xác nhận dọn rồi nhấn hủy.
2. Kiểm API chưa được gọi và ảnh còn nguyên.
3. Lần hai: xác nhận dọn, cho fake API trả [].
4. Kiểm lại nhóm, bộ đếm và thông báo.

**Kết quả mong đợi:** Hủy trước API: số lần gọi bằng 0. Phản hồi rỗng: không ID nào bị loại khỏi state. Không hiển thị thành công toàn bộ chỉ vì Future hoàn tất; người dùng có thể tiếp tục thao tác với ảnh còn lại.

**Bằng chứng cần thu:** Số lần gọi, phản hồi rỗng, danh sách ID trước/sau.

### TC-DELETE-04 — Giữ ảnh yêu thích theo tùy chọn

**Hình thức:** Kiểm thử service với API giả. **Ưu tiên đề xuất:** Rất cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng đã đánh dấu favorite trong thư viện hệ thống và muốn ảnh đó được giữ khi dọn.

**Tiền điều kiện và dữ liệu:** Nhóm A/B/C; giữ A; B là favorite; C bình thường; không đặt bảo vệ thủ công B.

1. Bật tùy chọn giữ ảnh yêu thích và yêu cầu dọn nhóm.
2. Kiểm danh sách ID gửi API giả.
3. Đặt lại fixture, tắt tùy chọn và lặp lại.
4. Bật bảo vệ thủ công B trong lần thứ ba để kiểm hai chính sách độc lập.

**Kết quả mong đợi:** Khi bật chính sách favorite, B không được xóa. Tắt chính sách không làm mất hiệu lực bảo vệ thủ công nếu B được bảo vệ riêng. Kỳ vọng phải theo cấu hình hiển thị, tránh suy diễn mọi favorite luôn bị chặn bất kể tùy chọn.

**Bằng chứng cần thu:** Giá trị tùy chọn, favorite, bảo vệ thủ công và captured ID.

### TC-DELETE-05 — Lỗi API và thử lại sau thất bại

**Hình thức:** Kiểm thử tích hợp với API giả. **Ưu tiên đề xuất:** Rất cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Hệ điều hành trả lỗi khi người dùng đã xác nhận dọn.

**Tiền điều kiện và dữ liệu:** Fake API ném lỗi trước khi xác nhận ID nào; nhóm có hai ảnh cần dọn.

1. Xác nhận dọn và cho API trả lỗi.
2. Đọc thông báo, kiểm các ID và trạng thái bận.
3. Thay fake API sang trả một ID thành công rồi thử lại.
4. Kiểm không có hai yêu cầu đang chạy cùng lúc.

**Kết quả mong đợi:** Khi chưa có ID xác nhận, không ảnh nào biến mất khỏi state. Ứng dụng thoát trạng thái chờ và cho thử lại hợp lý. Lần thử sau chỉ cập nhật theo phản hồi của chính lần đó, không nhân đôi số ảnh đã dọn.

**Bằng chứng cần thu:** Log lỗi, chuỗi lời gọi, state bận và ID sau từng lần.

### TC-DELETE-06 — Nhấn xác nhận dọn hai lần

**Hình thức:** Widget/integration test với API giả. **Ưu tiên đề xuất:** Rất cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Giao diện phản hồi chậm khiến người dùng chạm nút xác nhận thêm lần nữa.

**Tiền điều kiện và dữ liệu:** Fake API chờ phản hồi có kiểm soát; danh sách B/C đang được xác nhận.

1. Nhấn xác nhận lần đầu và giữ phản hồi API chưa hoàn tất.
2. Thử nhấn tiếp hoặc mở lại thao tác dọn.
3. Trả kết quả [B] cho yêu cầu đầu.
4. Kiểm số yêu cầu, số ảnh đã dọn và trạng thái của C.

**Kết quả mong đợi:** Không gửi tác vụ trùng ngoài ý muốn hoặc trừ bộ đếm hai lần. C vẫn còn khi chỉ B được xác nhận. Nếu giao diện chặn nút, trạng thái đang xử lý phải quan sát được và được gỡ sau kết thúc.

**Bằng chứng cần thu:** Số API call, thứ tự hoàn thành và thống kê trước/sau.

## Khôi phục và lưu cục bộ

### TC-RESTORE-01 — Dọn ngay sau khi mở lại phiên đã lưu

**Hình thức:** Kiểm thử tích hợp với API giả. **Ưu tiên đề xuất:** Rất cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng không quét lại mà mở nhóm của lần trước để tiếp tục dọn.

**Tiền điều kiện và dữ liệu:** Snapshot giả có A/B/C và nhóm; danh sách feature chưa nạp; API giả xác nhận xóa B.

1. Khởi tạo dịch vụ từ snapshot thử.
2. Mở nhóm đã lưu và xác nhận dọn B.
3. Cho API trả [B].
4. Kiểm ngoại lệ, ID còn lại và khả năng mở A/C.

**Kết quả mong đợi:** Không RangeError hoặc cập nhật nhầm vì hai danh sách khác chiều dài. A/C còn đúng ID; xóa B không đòi truy cập một feature không tồn tại. Chỉ thử nguồn giả cho tới khi đường này đã được xác minh an toàn.

**Bằng chứng cần thu:** Snapshot fixture, stack trace nếu có và state trước/sau.

### TC-RESTORE-02 — Tệp phiên bị ghi dang dở hoặc sai định dạng

**Hình thức:** Kiểm thử lưu trữ trong thư mục tạm. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Ứng dụng bị kết thúc khi lưu dữ liệu hoặc tệp cục bộ không còn hợp lệ.

**Tiền điều kiện và dữ liệu:** Bản thử dùng thư mục dữ liệu tạm; có JSON thiếu phần cuối và JSON đúng cú pháp nhưng thiếu trường.

1. Thay tệp phiên trong thư mục thử bằng JSON dang dở.
2. Mở ứng dụng và quan sát khả năng vào màn chủ.
3. Lặp lại với JSON thiếu trường hoặc phiên bản không hỗ trợ.
4. Tạo phiên hợp lệ mới rồi đóng và mở lại.

**Kết quả mong đợi:** Không lỗi lặp khiến ứng dụng không thể mở. Có cơ chế bỏ dữ liệu không hợp lệ hoặc yêu cầu quét lại rõ ràng; không bịa nhóm từ trường thiếu. Phiên hợp lệ mới có thể được lưu và phục hồi.

**Bằng chứng cần thu:** Fixture tệp lỗi, log đọc tệp và nội dung phiên hợp lệ sau phục hồi.

## Bộ nhớ đệm đặc trưng

### TC-CACHE-01 — Chỉnh sửa ảnh nhưng định danh không đổi

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng cắt hoặc thay đổi nội dung ảnh bằng ứng dụng hệ thống sau lần quét trước.

**Tiền điều kiện và dữ liệu:** Một ảnh A đã có cache; ghi ID và nội dung ban đầu; chọn thao tác chỉnh sửa giữ ID trên thiết bị thử.

1. Quét A để tạo cache và lưu cấu hình.
2. Chỉnh sửa đáng kể nội dung A, kiểm ID có giữ nguyên hay không.
3. Quét lại khi cache vẫn tồn tại.
4. So với lần quét mới không có cache trên cùng nội dung đã sửa.

**Kết quả mong đợi:** Nếu ID giữ nguyên, cần xác minh cơ chế làm mới; không nhận cache cũ là hợp lệ một cách mặc định. Sai khác giữa warm và cold sau sửa phải được ghi thành vấn đề freshness. Nếu OS tạo ID mới, ghi ca không kiểm được điều kiện giữ ID và chọn dữ liệu khác.

**Bằng chứng cần thu:** ID trước/sau, cache hit, đặc trưng và nhóm warm/cold.

### TC-CACHE-02 — Cache sai phiên bản hoặc sai cấu trúc

**Hình thức:** Kiểm thử đơn vị và tích hợp lưu trữ. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Ứng dụng đọc dữ liệu đệm cũ hoặc tệp bị hỏng.

**Tiền điều kiện và dữ liệu:** Cache thử có sai magic, version hoặc chiều vector; không dùng thư mục dữ liệu cá nhân.

1. Đưa từng fixture lỗi vào thư mục tạm.
2. Khởi tạo thành phần cache và bắt đầu quét ảnh hợp lệ.
3. Ghi dữ liệu nào bị từ chối và ảnh nào được tính mới.
4. Lưu cache hợp lệ rồi đọc lại.

**Kết quả mong đợi:** Tệp không tương thích không tạo vector sai chiều cho mô hình nhóm. Ứng dụng không crash kéo dài; tính lại hoặc xử lý theo chính sách có thể kiểm chứng. Cache mới được đọc đúng và không làm thay đổi album hoặc ảnh nguồn.

**Bằng chứng cần thu:** Header fixture, log loại bỏ cache, số vector tính mới và kết quả đọc lại.

### TC-CACHE-03 — Quét lại thư viện không thay đổi

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng mở lại và quét cùng thư viện để xem có ảnh cần dọn hay không.

**Tiền điều kiện và dữ liệu:** Tập 100 ảnh có ID/nội dung cố định; cấu hình và mô hình không đổi.

1. Chạy phiên đầu khi chưa có feature cache.
2. Chạy lại sau khi cache đã lưu hợp lệ.
3. Đối chiếu cache hit/miss, số ảnh thành công và nhóm.
4. Ghi thời gian cả hai lần nhưng chưa kết luận tối ưu từ một mẫu.

**Kết quả mong đợi:** Quan hệ ID–feature được giữ; không xuất hiện ảnh hoặc nhóm thừa do đọc cache. Hai phiên cùng dữ liệu/cấu hình phải được phân tích nếu khác kết quả. Giảm thời gian chỉ được khẳng định sau phép đo lặp đủ và điều kiện tương đương.

**Bằng chứng cần thu:** Cache hit/miss, manifest, cấu hình, nhóm và thời gian từng lần.

## Album nội bộ

### TC-ALBUM-01 — Thêm ảnh vào album qua nhiều lần

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng muốn bổ sung ảnh vào album đã có thay vì thay thế toàn bộ.

**Tiền điều kiện và dữ liệu:** Album đang chứa A/B; thống nhất nghiệp vụ thêm tích lũy trước khi đánh giá.

1. Thêm B/C vào album A/B.
2. Kiểm danh sách ID và mở album.
3. Đóng, mở lại ứng dụng để đọc dữ liệu lưu.
4. Thêm danh sách rỗng rồi kiểm lại.

**Kết quả mong đợi:** Nếu nghiệp vụ tích lũy, album còn A/B/C, không lặp B; thêm rỗng không làm mất ảnh. Việc album là danh sách nội bộ không được diễn giải thành album hệ điều hành đã được tạo.

**Bằng chứng cần thu:** ID trước/sau, dữ liệu albums.json thử và ảnh hiển thị sau mở lại.

### TC-ALBUM-02 — Ảnh trong album đã bị xóa bên ngoài

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng xóa ảnh bằng thư viện hệ thống nhưng album nội bộ vẫn lưu ID.

**Tiền điều kiện và dữ liệu:** Album có A/B/C; chỉ dùng thư viện thử có thể phục hồi.

1. Lưu album, thoát Cleanify.
2. Xóa B bằng ứng dụng hệ thống trên dữ liệu thử.
3. Mở lại album và chạm vị trí từng ảnh.
4. Thêm ảnh D rồi mở lại ứng dụng.

**Kết quả mong đợi:** Không mở nhầm C thay vị trí B hoặc crash do tham chiếu mất. Ảnh không còn tồn tại được xử lý theo chính sách giao diện; A/C/D không mất theo. Kết quả phải ghi chính sách thực tế, không mặc định đã có tự động dọn ID.

**Bằng chứng cần thu:** Manifest nguồn, ID album và trạng thái ô ảnh lỗi.

### TC-ALBUM-03 — Tên album có dấu và trùng tên

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng tạo các album tên tiếng Việt giống nhau hoặc có khoảng trắng đầu cuối.

**Tiền điều kiện và dữ liệu:** Dữ liệu thử; ghi quy tắc chấp nhận tên của giao diện hiện tại.

1. Tạo album tên “Kỷ niệm Đà Lạt”.
2. Tạo thêm album trùng tên nếu giao diện cho phép.
3. Thêm ảnh khác nhau vào từng album.
4. Đóng, mở lại và kiểm dữ liệu theo ID album.

**Kết quả mong đợi:** Tên tiếng Việt không bị mất dấu. Nếu cho trùng tên, các album vẫn có ID riêng và không trộn ảnh; nếu chặn, thông báo rõ. Không áp yêu cầu cấm trùng tên khi nghiệp vụ chưa quy định.

**Bằng chứng cần thu:** ID, tên và danh sách ảnh của từng album sau lưu.

## Giao diện và điều hướng

### TC-UI-01 — Màn hình nhỏ, chữ lớn và chế độ tối

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng tăng cỡ chữ để dễ đọc hoặc sử dụng điện thoại màn nhỏ.

**Tiền điều kiện và dữ liệu:** Thiết bị/emulator có kích thước ghi rõ; hai mức cỡ chữ hệ thống; có kết quả quét thử.

1. Mở màn chủ, tiến trình, thư viện và chi tiết ở cỡ chữ mặc định.
2. Tăng cỡ chữ hệ thống rồi lặp lại.
3. Chuyển sáng/tối và kiểm trạng thái ảnh chọn/bảo vệ.
4. Mở xác nhận dọn bằng API giả, thử nút hủy và quay lại.

**Kết quả mong đợi:** Thông tin chính đọc được; không che nút xác nhận/hủy; không tràn gây mất thao tác. Trạng thái giữ/bảo vệ phân biệt được ở hai theme. Ghi rõ màn và kích thước khi có overflow.

**Bằng chứng cần thu:** Screenshot Flutter ở từng cấu hình; log overflow nếu có; không dùng preview web thay thế.

### TC-UI-02 — Chuyển tab trong lúc quét

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng muốn xem cài đặt hoặc bộ nhớ trong lúc tác vụ đang hoạt động.

**Tiền điều kiện và dữ liệu:** Tập 100 ảnh mới; đã bắt đầu quét; ghi dịch vụ quét dùng chung.

1. Chuyển khỏi tiến trình sang tab khác khi đang xử lý.
2. Quay lại tiến trình sau một khoảng thời gian.
3. Thử nút back và mở lại.
4. Đợi hoàn tất rồi xem kết quả.

**Kết quả mong đợi:** Không tạo phiên mới chỉ vì dựng lại màn hình. Bộ đếm phản ánh dịch vụ hiện tại; không quay lùi do state màn cũ. Kết quả cuối gắn đúng phiên và không mất khi thay tab.

**Bằng chứng cần thu:** Số lần quét, instance dịch vụ, video chuyển tab và bộ đếm.

### TC-UI-03 — Không có nhóm và không phân tích được ảnh

**Hình thức:** Widget/integration test với fixture. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Hai phiên cùng có danh sách nhóm rỗng nhưng nguyên nhân khác nhau.

**Tiền điều kiện và dữ liệu:** Fixture một: nhiều ảnh hợp lệ khác nội dung; fixture hai: tất cả ảnh không đọc được.

1. Chạy phiên một và ghi thông báo kết thúc.
2. Chạy phiên hai trong môi trường giả.
3. So số ảnh thành công, ảnh lỗi và lời giải thích.
4. Thử bắt đầu lại từ mỗi trạng thái.

**Kết quả mong đợi:** Không có nhóm ở phiên một có thể là kết quả hợp lệ; phiên hai không được trình bày như đã phân tích đủ và không có ảnh gần giống. Người dùng được cung cấp thông tin đủ để phân biệt và thử lại.

**Bằng chứng cần thu:** Hai bộ đếm cuối, thông báo và nhóm rỗng tương ứng.

## Gián đoạn, dữ liệu nguồn và hiệu năng

### TC-LIFE-01 — Chuyển nền, khóa máy và bị kết thúc tiến trình

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Điện thoại chuyển sang cuộc gọi hoặc hệ điều hành thu hồi tài nguyên khi ứng dụng đang quét.

**Tiền điều kiện và dữ liệu:** Tập 100 ảnh thử; ba lần chạy độc lập: chuyển nền, khóa màn hình, kết thúc tiến trình.

1. Tại giữa phiên, thực hiện từng loại gián đoạn.
2. Quay lại hoặc mở ứng dụng lại theo tình huống.
3. Quan sát trạng thái tác vụ, snapshot và tài nguyên.
4. Nếu không tiếp tục được, yêu cầu quét mới và kiểm dữ liệu nguồn.

**Kết quả mong đợi:** Không giữ “đang quét” vô thời hạn. Phân biệt phục hồi kết quả gần nhất với tiếp tục đúng điểm quét dở. Ảnh nguồn không bị tác động bởi gián đoạn; phiên mới có thể khởi tạo trong điều kiện hợp lệ.

**Bằng chứng cần thu:** Loại gián đoạn, thời điểm, log vòng đời và trạng thái sau mở lại.

### TC-DATA-01 — Nguồn thay đổi sau khi lưu phiên

**Hình thức:** Thiết bị thử. **Ưu tiên đề xuất:** Rất cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Kết quả cũ chứa một ảnh đã bị xóa hoặc không còn được cấp quyền.

**Tiền điều kiện và dữ liệu:** Snapshot A/B/C; thực hiện hai biến thể độc lập: xóa B và thu hẹp quyền bỏ B.

1. Lưu phiên và đóng ứng dụng.
2. Thay đổi nguồn hoặc quyền theo biến thể.
3. Mở lại nhóm và thử mở B.
4. Quan sát A/C, số lượng và khả năng bắt đầu quét lại.

**Kết quả mong đợi:** Snapshot không được dùng như bảo đảm B còn tồn tại. Không mở nhầm ảnh khác hoặc gây lỗi chỉ số. Các ảnh còn hợp lệ được giữ; trạng thái thiếu ảnh được giải thích theo hành vi đã kiểm chứng.

**Bằng chứng cần thu:** Snapshot, quyền/nguồn hiện tại và log resolve ID.

### TC-PERF-01 — Quét lạnh, quét có cache và tương tác khi tải lớn

**Hình thức:** Thiết bị thật với bộ ảnh thử. **Ưu tiên đề xuất:** Cao. **Trạng thái:** Chưa thực hiện.

**Bối cảnh:** Người dùng có thư viện lớn và cần tác vụ hoàn tất mà vẫn điều khiển được giao diện.

**Tiền điều kiện và dữ liệu:** Các tập 100/500/2.000 ảnh; cùng thiết bị, bản dựng và config; chưa chốt ngưỡng đạt thời gian/RAM.

1. Chạy từng tập chưa có cache, ghi thời gian từng pha và RAM đỉnh.
2. Lặp cùng tập khi cache hợp lệ; ghi hit/miss và số ảnh thành công.
3. Thử tạm dừng/hủy, cuộn và mở nhóm trong kịch bản tương ứng.
4. Lặp tối thiểu năm mẫu cho khảo sát nền và lưu mọi mẫu.

**Kết quả mong đợi:** Có số đo tái lập kèm độ đầy đủ xử lý. Không tự gán đạt khi chưa có ngưỡng được thống nhất. Đánh giá riêng chậm UI, lỗi ảnh và thiếu bộ nhớ; không so hai lần có số ảnh thành công khác nhau như cùng khối lượng công việc.

**Bằng chứng cần thu:** CSV số đo, điều kiện thiết bị, cấu hình, manifest, log lỗi và mốc thao tác.
