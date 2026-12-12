# CHƯƠNG 4: XÂY DỰNG VÀ TRIỂN KHAI ỨNG DỤNG CLEANIFY

Trên cơ sở phân tích và thiết kế ở Chương 3, ứng dụng Cleanify được hiện thực bằng Flutter nhằm hỗ trợ phát hiện ảnh tương đồng và rà soát thư viện ảnh trên thiết bị di động. Quy trình triển khai kết hợp giao diện tiếng Việt, cơ chế truy cập ảnh của hệ điều hành, mô hình DINOv2 và bộ gom nhóm. Kết quả phân tích được tổ chức để người dùng đối chiếu trước khi lựa chọn ảnh cần giữ hoặc xác nhận thao tác dọn.

Chương này trình bày cấu hình dự án, tổ chức mã nguồn, các chức năng giao diện, quy trình suy luận và quản lý tài nguyên. Các hình trích mã được lấy từ những tệp đang tham gia triển khai, có số dòng và nguồn để thuận tiện đối chiếu. Hình quy trình mô tả sự phối hợp giữa thành phần, không thay thế bằng chứng kiểm thử. Những phần còn hạn chế được ghi nhận theo đúng hiện trạng; các kết luận về chất lượng, hiệu năng và khả năng phát hành được đặt trong phạm vi đánh giá của chương tiếp theo.

## 4.1. Môi trường và cấu hình phát triển

### 4.1.1. Thiết lập Flutter SDK và Dart SDK

Cleanify sử dụng Flutter để xây dựng giao diện và Dart để hiện thực phần lớn logic. Tên kỹ thuật trong cấu hình là cleanify_new, còn tên sản phẩm hiển thị là Cleanify. Tệp pubspec.yaml khai báo phiên bản 0.1.0+1 và ràng buộc Dart SDK từ 3.12.0 đến dưới 4.0.0. Ràng buộc này được sử dụng khi phân giải phụ thuộc và kiểm tra khả năng biên dịch, vì vậy môi trường Flutter cần cung cấp phiên bản Dart phù hợp.

Khi chuẩn bị máy phát triển, người thực hiện kiểm tra bộ công cụ, tải thư viện và xác định thiết bị trước khi chạy ứng dụng. Các lệnh flutter --version, flutter doctor, flutter pub get và flutter devices phục vụ những mục đích khác nhau: xác định phiên bản, kiểm tra môi trường, phân giải phụ thuộc và liệt kê thiết bị. Việc hoàn thành những bước này chỉ xác nhận điều kiện ban đầu; chức năng xử lý ảnh vẫn phải được kiểm tra trên bản chạy thực tế.

Thông tin môi trường cần được ghi lại khi thực nghiệm. Nếu hai lần chạy sử dụng bộ công cụ hoặc chế độ build khác nhau, sự thay đổi thời gian chưa thể quy hoàn toàn cho thuật toán. Do đó, chương này sử dụng cấu hình khai báo làm căn cứ mô tả, không tự bổ sung phiên bản công cụ cài đặt khi chưa có bản ghi tương ứng.

[[CODE:01]]

### 4.1.2. Thư viện và công cụ hỗ trợ

Các thư viện được lựa chọn theo trách nhiệm. photo_manager cung cấp giao tiếp với thư viện ảnh và quyền truy cập; flutter_onnxruntime tạo và chạy phiên mô hình; image thực hiện các thao tác chuẩn bị ảnh; path_provider xác định thư mục lưu dữ liệu nội bộ. Phần giao diện sử dụng thêm flutter_svg và video_player theo tài nguyên, nội dung được triển khai. flutter_test và flutter_lints hỗ trợ kiểm thử và phân tích mã.

Việc tách các nhóm trách nhiệm giúp xác định nguồn lỗi. Chẳng hạn, không đọc được ảnh cần được phân biệt với không tạo được phiên mô hình; cả hai đều khác trường hợp đã phân tích nhưng không tìm thấy nhóm. Khi mô tả chức năng, không suy ra từ tên thư viện rằng mọi khả năng của thư viện đều được ứng dụng sử dụng. Đặc biệt, phụ thuộc video_player không chứng minh đã có thuật toán phát hiện video trùng.

Visual Studio Code hoặc Android Studio có thể được sử dụng để chỉnh sửa và chạy phần Flutter; Xcode phục vụ cấu hình và build iOS. Các công cụ này hỗ trợ phát triển, còn mã nguồn và cấu hình trong repository là căn cứ xác định thành phần đang được sử dụng. Kết quả đánh giá phải gắn với phiên bản mã cụ thể để có thể đối chiếu khi thay mô hình hoặc ngưỡng.

### 4.1.3. Đóng gói tài nguyên và mô hình

Mô hình đang được sử dụng trong đường quét được đặt tại assets/models/dinov2-small.onnx. Tài nguyên được khai báo trong pubspec.yaml để được đưa vào gói ứng dụng. Các thư mục branding, scenes và intro phục vụ nhận diện, khung cảnh và nội dung giới thiệu. Sự phân chia này giúp kiểm tra riêng tài nguyên hiển thị và dữ liệu cần cho suy luận.

Khi triển khai trên thiết bị khác, đường dẫn mô hình phải khớp với khai báo và mã nạp. Nếu thiếu tệp hoặc bộ thực thi không tạo được phiên, ứng dụng cần phản ánh là lỗi phân tích. Không có đầu ra mô hình không đồng nghĩa thư viện không chứa ảnh tương đồng. Ngoài ra, sự tồn tại của các nhánh thử nghiệm hoặc chú thích về mô hình khác không được dùng để khẳng định ứng dụng đang sử dụng đồng thời nhiều mô hình.

[[CODE:02]]

### 4.1.4. Cấu hình nền tảng Android và iOS

Phía Android cấu hình Java và Kotlin ở mức JVM 17. Giá trị minSdk lấy mức lớn hơn giữa cấu hình tối thiểu của Flutter và API 24. Quyền đọc ảnh được khai báo theo các mức nền tảng, trong đó có quyền ảnh do người dùng lựa chọn để nhận biết phạm vi truy cập giới hạn. Các thuộc tính compileSdk và targetSdk được lấy từ cấu hình Flutter của dự án, không được tự gán một con số khác trong báo cáo.

Tài liệu cấu hình ghi nhận deployment target iOS là 16.0. Đây là điều kiện dự án, không phải bằng chứng đã thử trên mọi hệ điều hành từ mức đó. Thiết bị thật cần được sử dụng để kiểm tra quyền, ảnh thu nhỏ, bộ thực thi và thao tác xóa. Trình giả lập có thể hỗ trợ điều hướng hoặc bố cục nhưng chưa đại diện đầy đủ cho chi phí xử lý trên điện thoại.

Các khác biệt nền tảng được xử lý trong cả Dart và mã host. Trên iOS có đường lấy feature print Apple Vision; Android không cung cấp cùng tín hiệu đó trong pipeline hiện tại. Vì vậy, số liệu chất lượng và hiệu năng cần tách theo môi trường đã đo, thay vì dùng một lần chạy để kết luận cho cả hai nền tảng.

## 4.2. Tổ chức mã nguồn và khởi tạo ứng dụng

### 4.2.1. Cấu trúc thư mục và phân công trách nhiệm

Mã Dart được tổ chức thành main.dart, core, features và theme. main.dart chuẩn bị dữ liệu, tạo ứng dụng và kết nối điều hướng. core chứa dino_engine.dart, feature_cache.dart, grouping.dart cùng scanner và các giao tiếp nền tảng. features chia theo nhiệm vụ như giới thiệu, trang chủ, thư viện, nhóm, album, bộ nhớ, cài đặt và chẩn đoán. theme tập trung các thành phần hình thức dùng chung.

Trong phần lõi, dino_engine.dart xử lý đầu vào và suy luận; grouping.dart làm việc trên đặc trưng; feature_cache.dart quản lý dữ liệu dẫn xuất; scan_service.dart điều phối toàn bộ phiên. Sự phân công này giúp thay một quy tắc nhóm mà không phải viết lại bố cục giao diện. Tuy nhiên, dịch vụ vẫn kết hợp nhiều trách nhiệm và một số kho lưu trữ nằm trong module tính năng. Vì vậy, cấu trúc hiện tại được mô tả theo tổ chức thực tế, không xem như đã tách hoàn toàn thành ba tầng độc lập.

Những tệp sao lưu không được import không quyết định hành vi của bản chạy. Khi cần giải thích một thuật toán, phải truy từ nơi gọi đến phần triển khai thực sự được sử dụng. Quy tắc này đặc biệt quan trọng vì trong dự án có những chú thích hoặc tên cũ liên quan đến MobileNet, PDQ và SHA-256 chưa phản ánh đầy đủ đường quét DINOv2 hiện tại.

### 4.2.2. Nạp dữ liệu ở thời điểm khởi động

Hàm main() gọi WidgetsFlutterBinding.ensureInitialized() trước khi sử dụng những thao tác có thể phụ thuộc plugin nền tảng. Sau đó, ứng dụng nạp lần lượt lựa chọn giao diện, khung cảnh, trạng thái giới thiệu, lần quét gần nhất và album. Khi chuẩn bị xong, runApp() dựng CleanifyApp.

Cách nạp này giúp giao diện đầu tiên sử dụng lựa chọn đã lưu. Người dùng đã chọn chế độ tối hoặc một khung cảnh khác không phải thiết lập lại sau mỗi lần mở. Đồng thời, kết quả gần nhất có thể được dựng lại mà chưa cần bắt đầu một lần quét mới. Tuy nhiên, dữ liệu cũ chỉ phản ánh thời điểm lưu; việc đọc JSON thành công không chứng minh ảnh vẫn tồn tại hoặc quyền vẫn còn hiệu lực.

Các kho có xử lý dự phòng khi dữ liệu không có hoặc không đọc được. Đánh giá cần phân biệt ứng dụng vẫn mở được với dữ liệu người dùng được giữ nguyên. Một album không nạp được không thể được xem như album chưa từng tồn tại nếu chưa kiểm tra nguyên nhân.

[[CODE:03]]

### 4.2.3. Quản lý trạng thái và điều hướng dùng chung

CleanifyApp tạo một ScanService dùng chung và truyền đến những màn hình cần dữ liệu. ScanService kế thừa ChangeNotifier; khi pha quét, tiến trình hoặc nhóm thay đổi, dịch vụ thông báo để giao diện cập nhật. Các kho giao diện và album dùng ValueNotifier theo cách tổ chức hiện tại. Việc chuyển tab vì vậy không cần tạo lại một dịch vụ quét độc lập.

HomeGate lựa chọn giao diện theo trạng thái. Khi pha là đang quét, thành phần này dựng ScanView; ở trạng thái còn lại hiển thị HomePage. Nó cũng theo dõi chuyển tiếp từ đang quét sang hoàn thành để lưu lần quét và điều hướng sang thư viện. Cách tổ chức dựa trên chuyển trạng thái giúp tách thao tác bắt đầu khỏi phản ứng khi xử lý kết thúc.

AppDock kết nối navigator, observer và các đích màn hình. Một số màn hình vẫn có state cục bộ, chẳng hạn danh sách ảnh trong chi tiết nhóm. Vì vậy, dùng chung dịch vụ không tự giải quyết mọi vấn đề đồng bộ. Khi dịch vụ thay nhóm hoặc xóa thành công một phần, trạng thái cục bộ cần được cập nhật theo nguồn dữ liệu phù hợp.

## 4.3. Xây dựng giao diện và chức năng sử dụng

### 4.3.1. Màn hình giới thiệu và trang chủ

Phần giới thiệu tạo ngữ cảnh sử dụng: ứng dụng hỗ trợ tìm những ảnh liên quan để xem xét, không tự xác định ảnh nào không còn giá trị. Trạng thái đã xem được lưu riêng. Mã khởi tạo mở màn chào sau khi navigator sẵn sàng, sử dụng callback sau khung hình và giới hạn số lần thử. Lần đầu có luồng làm quen, còn các lần sau dùng cách mở rút gọn theo triển khai hiện tại.

Trang chủ cung cấp hành động quét và thông tin lần quét trước. Thiết kế này phù hợp với tác vụ không diễn ra liên tục: người dùng có thể mở ứng dụng để xem kết quả cũ hoặc bắt đầu một lần phân tích mới. Các số liệu trước đó cần gắn với thời điểm để không bị hiểu là trạng thái thư viện vừa được kiểm tra.

Phần hình thức sử dụng theme, nền trang, biểu tượng và chuyển động trong dự án. Những thành phần này tạo tính nhất quán nhưng không thay thế kiểm tra sử dụng. Nội dung cần đọc được ở cỡ chữ lớn và thao tác chính phải rõ ở cả chế độ sáng lẫn tối. Trong phạm vi chương, không sử dụng ảnh preview của bản web như bằng chứng giao diện Flutter đã chạy trên thiết bị.

### 4.3.2. Xin quyền và xác định tập ảnh

Khi người dùng bắt đầu, dịch vụ yêu cầu quyền qua PhotoManager.requestPermissionExtend(). Nếu không có khả năng truy cập, chương trình phát sinh trạng thái lỗi với nội dung hướng dẫn cấp quyền. Nếu trạng thái là limited, dịch vụ vẫn tiếp tục nhưng lưu quyenHanChe để biểu diễn giới hạn phạm vi.

Sự phân biệt này ảnh hưởng toàn bộ số liệu. Nếu người dùng chỉ cho phép 120 ảnh, tổng ảnh, số nhóm và dung lượng liên quan chỉ nói về tập đó. Không thể dùng kết quả để tuyên bố đã rà soát mọi ảnh trên thiết bị. Khi người dùng chọn thêm ảnh hoặc quay về từ cài đặt, trạng thái quyền và dữ liệu thực tế cần được đọc lại.

Trước suy luận, ứng dụng kiểm tra số lượng. Bản thử nghiệm đặt gioiHanAnh bằng 2.000; vượt mức này dẫn đến thông báo và dừng. Quy trình không âm thầm lấy một phần rồi báo hoàn thành cho toàn thư viện. Các trường hợp 0, 1, 2.000 và 2.001 ảnh cần được kiểm tra riêng vì chúng tương ứng các điều kiện xử lý khác nhau.

[[CODE:04]]

### 4.3.3. Tiến trình, tạm dừng và hủy

Màn hình quét theo dõi dữ liệu dịch vụ thay vì tự thực hiện suy luận trong widget. Dịch vụ quản lý tongAnh, daQuet, tienDo, buoc và những thông tin như taiSuDung, khongDocDuoc. Các giá trị này có ý nghĩa khác nhau. daQuet phản ánh ảnh đã đi qua vòng lặp, không nhất thiết tất cả đều có đặc trưng hợp lệ.

Vòng xử lý chia lô 4 ảnh. Trước lô tiếp theo, chương trình kiểm tra cờ hủy và chờ khi tạm dừng. Cách xử lý này không hứa ngắt một lời gọi mô hình đang chạy ngay lập tức. Khi hủy trong lúc tạm dừng, cờ hủy cần cho phép thoát vòng chờ. Nhánh hủy không gọi xóa ảnh; nó đưa phiên về trạng thái chưa quét và loại nhóm đang hiển thị theo hành vi hiện tại.

Một phần dữ liệu đệm có thể đã được lưu trước nhánh hủy. Vì vậy, hủy tác vụ không đồng nghĩa hoàn nguyên mọi tệp nội bộ. Lần chạy sau có thể tái sử dụng đặc trưng đã tính. Đây cũng là lý do cần ghi trạng thái cache khi đo thời gian, tránh so một lần chạy mới với một lần đã có dữ liệu như thể điều kiện giống nhau.

[[CODE:05]]

### 4.3.4. Thư viện và chi tiết nhóm

Khi có kết quả, ứng dụng dựng nhóm gắn với tài sản ảnh. Mỗi nhóm có thành viên và ảnh đại diện để người dùng tiếp cận nhanh. Ảnh đại diện được ưu tiên theo diện tích điểm ảnh rồi thời gian theo cách dựng hiện tại. Quy tắc này không trực tiếp đánh giá độ nét, biểu cảm hoặc giá trị kỷ niệm, nên không được gọi là đã tìm ảnh tốt nhất.

Màn hình chi tiết giúp xem các ảnh trong cùng ngữ cảnh và thay đổi lựa chọn giữ. Những khác biệt nhỏ cần được quan sát ở mức hiển thị đủ chi tiết; điểm tương đồng chỉ hỗ trợ diễn giải. Ảnh thuộc cùng nhóm không đồng nghĩa mọi thành viên ngoài ảnh đại diện đều có thể bỏ.

Một vấn đề triển khai cần chú ý là hai nguồn trạng thái: dịch vụ giữ nhóm chung, còn chi tiết có danh sách và lựa chọn cục bộ. Khi nhóm thay đổi hoặc xóa thành công một phần, hai nguồn phải được đồng bộ. Việc notifyListeners() được gọi chưa đủ chứng minh mọi màn hình đã loại đúng ID.

### 4.3.5. Điều chỉnh độ nhạy

Dịch vụ lưu ngưỡng và cung cấp datNguong() để gom lại trên đặc trưng sẵn có. Hàm bỏ qua thay đổi rất nhỏ, cập nhật ngưỡng rồi kiểm tra đủ dữ liệu và không có tác vụ gom đang hoạt động. Khi đủ điều kiện, _gomLai() được gọi và cờ đang gom được thu hồi trong finally.

Cơ chế này tiết kiệm công việc vì không cần suy luận lại mọi ảnh cho từng lần đổi mức. Tuy nhiên, nó phụ thuộc đặc trưng đang tồn tại. Snapshot đã phục hồi không chứa đầy đủ dữ liệu tính toán, vì vậy không thể mặc định mọi thao tác sau mở lại giống phiên vừa quét.

Ngưỡng người dùng hiện tác động vào nối theo loạt, không thay đồng thời tất cả điều kiện của thuật toán. Các ngưỡng so cặp và kiểm soát cụm có vai trò riêng. Giao diện và báo cáo vì vậy cần tránh mô tả một thay đổi duy nhất như mức chính xác tổng thể. Khi nhóm biến mất do thay ngưỡng, ảnh vẫn còn trong thư viện nếu chưa có thao tác xóa riêng.

[[CODE:06]]

### 4.3.6. Bảo vệ và xác nhận xóa ảnh

Cleanify có tập bảo vệ thủ công và tùy chọn giữ ảnh yêu thích. Các lựa chọn này cần được kết hợp với ảnh người dùng chọn giữ để xác định tập đủ điều kiện dọn. Nội dung xác nhận và danh sách gửi hệ điều hành phải xuất phát từ cùng chính sách để tránh thông báo một số lượng nhưng tác động tập khác.

Sau xác nhận, dịch vụ gọi PhotoManager.editor.deleteWithIds() và nhận tập ID thực sự đã xóa. Nếu tập trả về rỗng, không được loại toàn bộ yêu cầu khỏi giao diện. Nếu chỉ một phần thành công, các ảnh còn lại vẫn phải được giữ. Kết quả hệ điều hành quan trọng hơn việc hộp xác nhận trong ứng dụng đã đóng.

Hiện trạng đã ghi nhận sự chưa thống nhất của lọc bảo vệ thủ công và cập nhật state ở một số đường gọi. Do đó, việc có nút bảo vệ hoặc đoạn xử lý phản hồi không được dùng để kết luận mọi đường xóa đã an toàn. Các tình huống hủy, thành công một phần và thao tác sau phục hồi cần được kiểm thử bằng dữ liệu giả hoặc bộ ảnh thử được xác định.

[[CODE:11]]

### 4.3.7. Album nội bộ và lần quét gần nhất

Album được biểu diễn bằng mã, tên, thời điểm tạo và danh sách ID ảnh, lưu trong albums.json. Dữ liệu này chỉ tham chiếu đến thư viện hệ điều hành, không sao chép toàn bộ ảnh gốc. Khi ảnh mất quyền hoặc bị xóa bên ngoài, album có thể còn tham chiếu cũ và cần xử lý khi mở.

Nghiệp vụ thêm tích lũy yêu cầu giữ các ID cũ và bổ sung ID mới không trùng. Tài liệu đối chiếu đã ghi nhận hàm hiện tại có thao tác clear trước khi kết hợp, vì vậy cần kiểm tra nguy cơ mất danh sách cũ. Báo cáo xác định đã có kho album và đường ghi đọc, không coi mọi yêu cầu về album đã được nghiệm thu.

Lần quét được lưu qua LanQuet trong lan_quet.json. Snapshot chứa thông tin ảnh, nhóm, kích thước và bảo vệ để dựng lại phần hiển thị. Nó không phục hồi đầy đủ _dacTrung. Các thao tác phụ thuộc danh sách ảnh và đặc trưng theo cùng chỉ số phải kiểm tra trạng thái sau mở lại, tránh sử dụng giả định chỉ đúng trong phiên mới.

### 4.3.8. Bộ nhớ, thiết lập và chẩn đoán

Khu vực bộ nhớ làm việc với dung lượng thiết bị và dữ liệu liên quan đến quét. Dung lượng tệp ảnh, dung lượng đặc trưng và dung lượng trống là các đại lượng khác nhau; chúng không được dùng thay thế nhau. Xóa bộ nhớ đệm chỉ loại dữ liệu có thể tái tạo, không khôi phục hoặc xóa ảnh nguồn.

Thiết lập giao diện được nạp từ tệp riêng và cung cấp qua ValueNotifier. Thay đổi hình thức không cần tạo lại ScanService. Mã xử lý ghi có đường bắt lỗi để giữ khả năng hoạt động, nhưng muốn xác nhận lựa chọn được lưu cần kiểm tra sau đóng và mở ứng dụng, không chỉ nhìn giao diện đổi ngay.

Chẩn đoán hỗ trợ kiểm tra đặc trưng, cấu hình và quá trình gom. Một số dữ liệu có thể xuất để phân tích, nhưng cần xem xét ID, tên ảnh và vector trước khi chia sẻ. Nhóm gợi ý hiện tại không được dùng làm nhãn đúng độc lập để đánh giá chính kết quả của thuật toán.

## 4.4. Triển khai bộ máy phân tích ảnh

### 4.4.1. Chuỗi xử lý và liên kết dữ liệu

Đường phân tích đi từ tài sản ảnh đến dữ liệu đầu vào, đặc trưng, nhóm theo chỉ số và cuối cùng là cấu trúc phục vụ giao diện. ScanService điều phối các bước này. Tập _anh và _dacTrung phải giữ tương ứng để kết quả chỉ số được ghép đúng ảnh. Nếu thứ tự lệch, ngay cả phép so sánh số học đúng vẫn có thể dẫn đến hiển thị hoặc tác động sai tài sản.

Với mỗi lô, chương trình tra cache, tách ảnh thiếu dữ liệu rồi lấy thumbnail và tiền xử lý. Các đầu vào hợp lệ được gửi vào mô hình; vector trả về được ghép theo vị trí hợp lệ của lô. Ảnh không đọc được không nhận một vector giả chỉ để giữ số lượng. Phạm vi thành công cần được theo dõi riêng với số đã duyệt.

Trình tự dưới đây biểu diễn phối hợp ở mức trách nhiệm. Những thông điệp đọc ảnh và suy luận chỉ áp dụng cho phần chưa có dữ liệu phù hợp; biểu đồ không thể hiện mọi vòng lặp và nhánh lỗi.

[[DIAGRAM:hinh-3-3-sequence|Trình tự phối hợp các thành phần trong luồng phân tích chính.]]

### 4.4.2. Tiền xử lý và chuẩn hóa ảnh

Dữ liệu được chuyển về ba kênh RGB, cắt giữa thành hình vuông rồi thay đổi kích thước về 168 × 168. Cắt trước khi thu nhỏ tránh kéo méo trực tiếp ảnh không vuông. Trên iOS, tùy chọn ảnh thu nhỏ có cắt theo khung; trên Android, bước cắt trong Dart giúp thống nhất quy trình đầu vào. Tuy nhiên, điều này chưa chứng minh đầu vào hai nền luôn giống hệt vì nguồn thumbnail có thể khác.

Cắt giữa có đánh đổi: chi tiết ở rìa bị loại khỏi biểu diễn. Khi phân tích trường hợp gom nhầm, cần xem vùng ảnh thực sự được đưa vào mô hình, không chỉ ảnh gốc. Việc một khác biệt nhỏ nằm ngoài vùng giữ lại có thể làm hai đầu vào gần nhau hơn so với quan sát toàn ảnh.

Các kênh được chuẩn hóa bằng trung bình [0,485; 0,456; 0,406] và độ lệch chuẩn [0,229; 0,224; 0,225], sau khi chia giá trị cho 255. Dữ liệu được sắp theo NCHW. Mã nguồn có bảng tra cho 256 giá trị mỗi kênh để giảm phép tính lặp. Hướng thumbnail cũng được kiểm tra theo thông tin ảnh nhằm tránh xoay bổ sung khi dữ liệu đã đúng hướng.

[[CODE:07]]

### 4.4.3. Nạp và thực thi mô hình DINOv2

DinoEmbedder quản lý phiên ONNX, tên đầu vào và đầu ra. Đường quét hiện tại tạo đối tượng với useDinoV2 bằng true, tương ứng mô hình dinov2-small.onnx. Những hằng hoặc nhánh cũ dành cho mô hình khác không chứng minh chúng đang được đóng gói và sử dụng trong lần quét.

Trên iOS, chương trình thử tạo phiên với danh sách provider Core ML và CPU. Nếu không thành công, nó có đường dự phòng. Danh sách provider không tự chứng minh mọi toán tử chạy trên Neural Engine; cần số liệu hoặc công cụ theo dõi tương ứng để kết luận mức tăng tốc.

Trên Android, chương trình thử chép asset ra tệp và tạo phiên bằng đường dẫn nhằm hạn chế cấp phát một mảng byte mô hình lớn trên heap Java. Khi đường này không thành công, chương trình có nhánh nạp dự phòng. Cấu hình largeHeap cũng được khai báo, nhưng không bảo đảm mọi thiết bị tránh được thiếu bộ nhớ. Các đường nạp phải được kiểm tra trên bản release và thiết bị thực tế.

### 4.4.4. Tensor đầu vào và đặc trưng đầu ra

Các ảnh hợp lệ được ghép thành tensor [B, 3, 168, 168], trong đó B là số đầu vào hợp lệ của lô. Mỗi ảnh có 84.672 giá trị; ở dạng float32, riêng dữ liệu tensor đầu vào chiếm 338.688 byte. Con số này không gồm ảnh giải mã, trọng số, đầu ra và những cấp phát nội bộ của bộ thực thi.

Khi suy luận xong, hàm dinoV2ClassEmbeddings() kiểm tra cấu trúc batch và token. Class token được sử dụng có 384 chiều và được chuẩn hóa L2 trước khi so sánh. Kiểm tra này giúp phát hiện sự không tương thích thay vì để đặc trưng sai cấu trúc đi vào bộ gom.

Đầu ra là biểu diễn số của ảnh, không phải nhãn cần xóa hoặc điểm chất lượng ảnh. Việc tạo nhóm còn phụ thuộc phép đo và quy tắc sau suy luận. Những thay đổi mô hình hoặc tiền xử lý có thể làm thang điểm thay đổi nên cần đánh giá lại cấu hình và tính hợp lệ của cache.

[[CODE:08]]

### 4.4.5. Tính dấu vân tay dHash

Bên cạnh embedding, ứng dụng tính dHash 256 bit. Ảnh được chuyển xám và thu về 17 × 16. Mỗi hàng tạo 16 phép so sánh độ sáng kề ngang, tổng cộng 256 phép so sánh; kết quả được lưu thành 32 byte. Khoảng cách Hamming là số bit khác nhau giữa hai dấu vân tay, được tính từ XOR và bảng đếm bit của byte.

Tín hiệu này phục vụ các nhánh phù hợp với ảnh chụp màn hình. Hai màn hình có bố cục hoặc ngữ nghĩa gần nhau vẫn có thể khác ở nội dung cần giữ, nên chỉ dựa vào embedding có thể chưa đủ. Tuy nhiên, dHash cũng là biểu diễn rút gọn; khoảng cách nhỏ không chứng minh hai tệp có cùng dữ liệu byte hoặc mọi chi tiết giống nhau.

Trong báo cáo phải sử dụng đúng tên thuật toán. Dữ liệu dấu vân tay được tạo bởi hàm dHashBits() không được gọi thành PDQ chỉ vì một số tên hoặc chú thích cũ còn nhắc đến thuật ngữ đó. Việc truy từ nơi tạo đến nơi dùng giúp giữ cách giải thích nhất quán.

[[CODE:09]]

### 4.4.6. Gom nhóm trong isolate

Trước khi gom, dịch vụ tạo bản chụp danh sách đặc trưng và tài sản. Isolate nhận dữ liệu tính toán cùng cấu hình rồi trả về nhóm chỉ số và báo cáo. Việc liên kết trở lại AssetEntity được thực hiện ở phía dịch vụ, tránh đưa đối tượng nền tảng vào phần tính toán không cần thiết.

Bản chụp giúp tác vụ có một tập dữ liệu xác định. Sau khi trở về, chương trình kiểm tra số ảnh đã áp dụng để hạn chế một kết quả từ tập nhỏ hơn ghi đè trạng thái đã xử lý nhiều ảnh hơn. Kết quả được dựng thành nhóm và giao diện được thông báo bằng notifyListeners().

Dịch vụ còn lên lịch gom dần khi đủ dữ liệu và chưa có tác vụ gom. Cách này cho phép quan sát nhóm trong quá trình đọc, nhưng cần phối hợp với cờ đang gom và dữ liệu phiên. Không nên khởi chạy vô hạn tác vụ cho mỗi thay đổi nhỏ vì có thể tạo hàng đợi và phản hồi chậm.

[[CODE:10]]

### 4.4.7. Quy tắc nối loạt và so cặp

Lõi sắp chỉ số theo thời gian rồi xét phần tử kề nhau. Cặp khác cờ ảnh màn hình bị bỏ ở nhánh này; do sắp trên toàn danh sách, một ảnh màn hình xen giữa có thể làm hai camera không còn là cặp kề. Nhánh so cặp sau đó có thể tạo quan hệ khác, nên không được mô tả như đã tách camera thành danh sách riêng trước khi nối loạt.

Với camera, quan hệ thời gian được kết hợp ngưỡng cosine và tín hiệu Vision khi áp dụng. Cấu hình lõi có khoảng 15 giây, nhưng dịch vụ đưa ngưỡng người dùng vào cấu hình riêng. So cặp ngoài loạt dùng ngưỡng và cửa sổ thời gian khác; quan hệ rất mạnh có nhánh không giới hạn thời gian theo triển khai. Những giá trị này là tham số hiện tại, chưa phải ngưỡng tối ưu phổ quát.

Ảnh màn hình có nhánh theo thời gian và sàn nội dung riêng. Nhánh so dấu vân tay sử dụng dHash khi có, còn thiếu dữ liệu có đường dựa trên cosine. Ngoài ra, lõi có nhánh xem xét cặp khác cờ với điều kiện rất chặt. Vì vậy, không thể khẳng định camera và ảnh màn hình không bao giờ xuất hiện chung nhóm.

### 4.4.8. Kiểm soát cụm và thử ảnh xoay

Khi nhập hai cụm trong những nhánh có kiểm tra, join() tính trung bình tương đồng giữa mọi cặp chéo và so với meanGuard. Cơ chế này hạn chế một cặp mạnh kéo hai tập khác nhau vào chung. Những nhánh có giới hạn span còn kiểm khoảng thời gian từ ảnh sớm nhất đến muộn nhất của cụm dự kiến.

Sau tạo nhóm camera, _prune() tính tâm từ embedding, chuẩn hóa và bỏ thành viên không đạt memberFloor. Quá trình có thể lặp vì tâm thay đổi. Nhóm ảnh màn hình có ngoại lệ trong bước này, nên mọi nhóm cuối không nhất thiết đi qua cùng hợp đồng kiểm tra.

Dịch vụ tiếp tục thử các góc 90°, 180° và 270° cho một số ảnh chưa thuộc nhóm. Bước này có thể thu hồi ảnh bỏ sót do hướng nhưng cũng tạo thêm chi phí và một đường kết nạp sau gom. Khi kiểm thử, cần ghi có bật thuXoayAnhLe không và xét ảnh chỉ khớp một thành viên. Kết quả evaluator trên đặc trưng có sẵn chưa tự mô phỏng toàn bộ đường đọc và thử xoay của thiết bị.

### 4.4.9. Dựng kết quả và giới hạn diễn giải

Hàm dựng nhóm liên kết chỉ số với tài sản và tạo metadata. Giá trị similarity có thể là cosine với đại diện nhân 100; đây chỉ là đổi cách hiển thị, không trở thành xác suất ảnh trùng. Loại nhóm và cờ exact phải được hiểu theo nơi tính và nguồn bằng chứng thực tế.

Lõi có khả năng nhận contentHash, nhưng đường quét hiện tại chưa được xác nhận tính SHA-256 cho ảnh. Content hash cũng không nằm trong encoder cache đã đối chiếu. Vì vậy, sự tồn tại của trường hoặc kiểm thử lõi có hash không đủ để kết luận ứng dụng đang xác minh từng byte.

Tài liệu đã ghi nhận những điểm chưa thống nhất giữa cách đánh dấu đại diện, điều kiện allExact và loại mặc định của nhóm. Các chức năng dựa trên phân loại này cần kiểm tra xuyên suốt từ đặc trưng, gom, ánh xạ đến giao diện. Không dùng nhãn trên một màn hình như bằng chứng độc lập rằng thuật toán đã xác nhận trùng hoàn toàn.

## 4.5. Lưu trữ và quản lý tài nguyên

### 4.5.1. Định dạng và vòng đời bộ nhớ đệm

FeatureCache lưu dữ liệu tại dac_trung_v1.bin trong thư mục hỗ trợ ứng dụng. Phần đầu gồm nhận diện CLFY, phiên bản, kích thước đầu vào DINO và số bản ghi. Tên tệp có v1 không đồng nghĩa schema đang là phiên bản 1; chương trình kiểm phiên bản được ghi bên trong. Bản ghi gồm mã ảnh, thời gian, cờ loại, các vector và dấu vân tay theo encoder hiện tại.

Khi tệp khác cấu hình hoặc không thể đọc, dữ liệu dẫn xuất có thể được bỏ và tạo lại. Khi không lấy được thư mục, cache có khả năng làm việc trong RAM theo triển khai. Trước lưu, retain() loại các ID không còn thuộc tập hiện tại, giúp hạn chế tích lũy dữ liệu không sử dụng.

Đệm theo ID còn phải xét ảnh chỉnh sửa nhưng giữ mã. Đổi model hoặc tiền xử lý cũng cần thay chính sách tương thích. Việc tái sử dụng làm lần quét sau nhanh hơn chỉ được kết luận bằng số đo; không nên lấy thời gian của lần đã có đệm để mô tả chi phí lần đầu.

### 4.5.2. Dữ liệu cục bộ và tham chiếu ảnh nguồn

Ứng dụng sử dụng các tệp riêng cho cache, snapshot, album và thiết lập. Ảnh gốc vẫn do thư viện hệ điều hành quản lý. Album và snapshot lưu tham chiếu bằng ID, không bảo đảm tài sản còn tồn tại hoặc còn được cấp quyền ở thời điểm mở lại.

Đệm có thể tái tạo từ ảnh và cấu hình, còn album thể hiện công việc tổ chức của người dùng. Hai nhóm cần chính sách xử lý lỗi khác nhau. Bỏ một tệp cache không tương thích có thể chấp nhận về mặt tái tạo, nhưng bỏ dữ liệu album mà không ghi nhận không tương đương với chỉ tính lại đặc trưng.

Các thao tác sau phục hồi phải kiểm tra tính đầy đủ của trạng thái. Đặc biệt, danh sách ảnh đã dựng từ snapshot không chứng minh danh sách đặc trưng cũng được phục hồi. Mọi cập nhật theo chỉ số cần duy trì ràng buộc hoặc dùng một cách cập nhật không phụ thuộc dữ liệu chưa có.

### 4.5.3. Giải phóng tensor và phiên mô hình

Hàm suy luận dùng finally để giải phóng tensor đầu vào và các OrtValue đầu ra dù việc kiểm tra dữ liệu có phát sinh lỗi. Phiên mô hình có close() và được quản lý theo vòng đời quét. Điều này quan trọng vì bộ thực thi native có tài nguyên không chỉ phụ thuộc bộ thu gom rác của Dart.

Tuy nhiên, việc có dispose không chứng minh bộ nhớ cực đại thấp hoặc không rò rỉ. Khi đo cần xét đồng thời trọng số, ảnh giải mã, tensor lô, vector Vision và đối tượng giao diện. Cấu hình largeHeap trên Android chỉ là một phần điều kiện, không thay thế quản lý dữ liệu.

Lỗi ở từng lô có thể được bắt để giữ phần xử lý trước đó. Lỗi ở cuối cũng có đường cố gắng trả nhóm đã có. Khả năng phục hồi này cần đi cùng thông tin phần chưa hoàn tất; một trạng thái xong riêng lẻ không đủ kết luận mọi bước thành công.

[[CODE:12]]

### 4.5.4. Chi phí tính toán và phản hồi giao diện

Một số bước đối chiếu trực tiếp tăng theo số cặp n(n−1)/2. Với 2.000 ảnh có 1.999.000 cặp không thứ tự. Nếu mỗi phép đối chiếu cần d thành phần, riêng phần này có chi phí theo O(n²d). Các kiểm tra trung bình giữa cụm, cắt thành viên và thử xoay bổ sung công việc, nên công thức không đại diện đầy đủ toàn phiên.

Giới hạn hiện tại tạo phạm vi thử nghiệm rõ ràng. Muốn tăng số ảnh phải xác định nút thắt từ số đo rồi xem xét tối ưu, đồng thời đánh giá khả năng bỏ sót nếu giảm ứng viên. Không tăng giới hạn như một thay đổi tài liệu hoặc chỉ từ nhận định bộ xử lý đủ mạnh.

Tiến trình hiện cân chi phí ảnh mới và đệm, nhưng các lô lỗi cũng có thể được cộng để thanh kết thúc. Vì vậy, phản hồi nên phân biệt phần trăm công việc đã đi qua với số ảnh có kết quả hợp lệ. Kiểm thử cần đo cold scan, warm scan, thời gian phản hồi và bộ nhớ trên cùng phạm vi dữ liệu.

## 4.6. Đóng gói và triển khai ứng dụng

### 4.6.1. Kiểm tra trước khi đóng gói

Quy trình chuẩn bị gồm phân tích mã, chạy kiểm thử phù hợp và xác định thiết bị. Các lệnh thường dùng là flutter analyze, flutter test và flutter devices. Khi báo cáo một lần chạy, cần ghi kết quả thực tế, mã thoát và các trường hợp chưa thực hiện, không chỉ chép danh sách lệnh.

Các đường đặc thù của Cleanify cần được xét trước khi dùng rộng hơn: quyền đầy đủ hoặc giới hạn, lỗi ảnh, mô hình không nạp được, pause/hủy, mở lại snapshot và phản hồi xóa một phần. Kiểm thử xóa nên dùng dữ liệu giả hoặc bộ ảnh thử đã xác định, không dựa vào ảnh cá nhân quan trọng.

Phạm vi chương này là mô tả triển khai và quy trình, chưa bổ sung một lần analyze, test hoặc build mới. Các bằng chứng chạy cần được tổng hợp ở chương đánh giá với thiết bị và bản mã tương ứng.

### 4.6.2. Build và cấu hình Android release

Lệnh flutter build apk --release được dùng để tạo APK theo cấu hình dự án. ProGuard/R8 được khai báo kèm tệp quy tắc ONNX vì thành phần native có thể phụ thuộc những tên hoặc lớp cần giữ. Một bản debug chạy được chưa chứng minh release có cùng khả năng nạp mô hình.

Hiện applicationId vẫn là com.example.cleanify_new và release sử dụng signing config debug. Vì vậy, việc tạo được APK không đồng nghĩa đã có cấu hình phân phối chính thức. Khi chốt phát hành cần định danh riêng, cấu hình ký phù hợp và quản lý khóa ngoài mã nguồn.

Sau build, cần cài đúng artifact lên thiết bị và kiểm tra lại các luồng cốt lõi. Tệp đầu ra cần gắn với version, commit và kết quả kiểm để có thể tái hiện. Những yêu cầu này phục vụ truy vết, không thay thế kết quả chức năng.

### 4.6.3. Build iOS và điều kiện cài đặt

Build iOS cần macOS, Xcode và môi trường plugin phù hợp. Lệnh flutter build ios --release --no-codesign phục vụ tạo bản không ký theo điều kiện công cụ. Bản này chưa phải ứng dụng đã sẵn sàng cài hoặc phân phối qua một kênh chính thức; chứng chỉ và phương thức phân phối phải được cấu hình riêng.

Các đường Core ML và Vision cần được kiểm tra trên môi trường thực. Cùng mã Dart nhưng bộ thực thi, dữ liệu thumbnail và tín hiệu phụ trợ có thể khác Android, nên cần ghi nền tảng và backend đã sử dụng. Một thông báo build thành công không chứng minh mọi phép suy luận hoặc truy cập ảnh đã hoạt động.

Các giới hạn còn tồn tại về bảo vệ, phục hồi và metadata nhóm phải được đối chiếu trước phân phối. Trong phạm vi tiểu luận, chúng được xem là nội dung hoàn thiện và kiểm thử, không được che bằng mô tả ứng dụng đã sẵn sàng thương mại.

## 4.7. Quy trình sử dụng trong thực nghiệm

### 4.7.1. Chuẩn bị dữ liệu và bắt đầu quét

Người dùng mở ứng dụng, tiếp cận giới thiệu rồi bắt đầu tại trang chủ. Tập ảnh thử cần chứa những tình huống phục vụ đánh giá như cùng loạt, phiên bản gần giống, ảnh khác cảnh và ảnh màn hình. Việc chọn dữ liệu phải dựa trên mục tiêu đã xác định ở Chương 1, không chỉ chọn các nhóm hệ thống dễ phát hiện.

Khi cấp quyền, cần ghi phạm vi đầy đủ hoặc giới hạn và số ảnh có thể truy cập. Bản thử nghiệm dừng khi vượt 2.000 ảnh. Điều kiện dữ liệu đệm cũng cần được ghi để so sánh thời gian hợp lý. Nếu muốn đo lần đầu, phải xác định dữ liệu tái sử dụng đã được loại theo quy trình, không suy từ việc vừa mở lại ứng dụng.

### 4.7.2. Theo dõi, xem và đối chiếu kết quả

Trong khi chạy, người dùng theo dõi tiến trình và thực hiện pause hoặc hủy nếu cần. Sau khi kết thúc, cần kiểm tra số ảnh hợp lệ và trường hợp không đọc được trước khi diễn giải số nhóm. Kết quả không có nhóm chỉ có ý nghĩa trong phạm vi ảnh và cấu hình đã xử lý.

Người dùng mở chi tiết, xem khác biệt rồi thay ngưỡng nếu cần. Ảnh đại diện không bắt buộc là ảnh nên giữ. Với mục tiêu nghiên cứu, việc thay ngưỡng và ảnh hưởng cần được ghi lại; không điều chỉnh trên chính tập cuối chỉ để đạt một kết quả mong muốn rồi báo như đánh giá độc lập.

### 4.7.3. Lựa chọn xử lý và kiểm tra sau thao tác

Trước khi dọn, người dùng chọn ảnh giữ và kiểm tra bảo vệ thủ công, ảnh yêu thích theo chính sách. Hộp xác nhận phải phản ánh tập thực sự đủ điều kiện. Khi hệ điều hành trả kết quả, giao diện cần được đối chiếu với tập thành công, đặc biệt trong tình huống hủy hoặc chỉ xóa một phần.

Khả năng khôi phục sau xóa phụ thuộc cơ chế nền tảng; không được coi là chức năng phục hồi do ứng dụng tự cung cấp khi chưa có triển khai. Với hiện trạng còn điểm cần xác minh, thao tác phải được thử trên dữ liệu kiểm thử. Việc mở lại rồi thao tác tiếp cũng là một tình huống riêng vì snapshot không chứa đủ mọi dữ liệu tính toán.

## 4.8. Tổng kết chương

Chương 4 đã trình bày quá trình hiện thực Cleanify từ cấu hình, khởi tạo và tổ chức trạng thái đến truy cập ảnh, suy luận và xây dựng nhóm. Các hình trích mã làm rõ đường xử lý thực tế, đồng thời cho phép đối chiếu với nguồn thay vì chỉ mô tả khái quát.

Bộ máy phân tích sử dụng DINOv2 với đầu vào 168 × 168, đặc trưng 384 chiều, xử lý theo lô và kết hợp quy tắc thời gian, dHash cùng tín hiệu nền tảng khi có. Các bước kiểm soát cụm và thử ảnh xoay hỗ trợ tổ chức kết quả nhưng cũng tạo những trường hợp cần đánh giá riêng. Cache, isolate và giải phóng tài nguyên được dùng để giảm công việc lặp và hỗ trợ tương tác.

Nội dung chương phân biệt rõ ảnh nguồn, dữ liệu dẫn xuất và snapshot. Những giới hạn về bảo vệ, cập nhật sau xóa, phục hồi và cấu hình phát hành vẫn được ghi nhận. Chương tiếp theo sử dụng các đặc tả và đường xử lý này để kiểm thử, đánh giá chất lượng và xác định mức độ đáp ứng của hệ thống trong môi trường thực nghiệm.
