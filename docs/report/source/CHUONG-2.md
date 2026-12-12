# CHƯƠNG 2: CƠ SỞ LÝ THUYẾT VÀ CÔNG NGHỆ SỬ DỤNG

Để nghiên cứu một giải pháp hỗ trợ phát hiện ảnh tương đồng trên thiết bị di động, cần xem xét đồng thời nhiều nhóm kiến thức. Trước hết là đặc điểm của môi trường di động, nơi ứng dụng phải hoạt động trong điều kiện giới hạn về tài nguyên, quyền truy cập và khả năng tương tác. Tiếp theo là cơ sở biểu diễn ảnh số, bởi sự giống nhau của dữ liệu tệp không hoàn toàn tương ứng với sự giống nhau mà con người quan sát được. Cuối cùng là những phương pháp chuyển nội dung ảnh thành đặc trưng có thể so sánh, cách tổ chức kết quả và phương pháp đánh giá mức độ phù hợp của giải pháp.

Chương này trình bày các kiến thức trên theo trình tự từ nền tảng phát triển đến phương pháp phân tích hình ảnh. Những nội dung về Flutter và Dart làm rõ công nghệ xây dựng ứng dụng; phần ảnh số giải thích dữ liệu đầu vào và các phép biến đổi; phần so sánh ảnh trình bày các hướng tiếp cận từ đối chiếu dữ liệu đến biểu diễn học sâu. Các mô hình và công nghệ được đề cập là đối tượng khảo sát, chưa được sử dụng như bằng chứng về chất lượng thực nghiệm của đề tài.

## 2.1. Tổng quan về phát triển ứng dụng di động

### 2.1.1. Khái niệm và đặc điểm của ứng dụng di động

Ứng dụng di động là phần mềm được xây dựng để hoạt động trên những thiết bị có tính di động như điện thoại thông minh và máy tính bảng. Thông qua giao diện và các chức năng được cung cấp, người dùng có thể thực hiện những công việc như trao đổi thông tin, quản lý dữ liệu, chụp ảnh hoặc khai thác dịch vụ trực tuyến. Một đặc điểm đáng chú ý của loại phần mềm này là sự gắn kết giữa chức năng ứng dụng với tài nguyên có sẵn trên thiết bị, chẳng hạn camera, thư viện ảnh, bộ nhớ và kết nối mạng.

Khác với môi trường máy tính cá nhân, ứng dụng di động thường được sử dụng trên màn hình có không gian hiển thị hạn chế. Người dùng chủ yếu thao tác bằng cảm ứng, trong những khoảng thời gian có thể ngắn và bị gián đoạn. Vì vậy, một quy trình có nhiều bước cần được trình bày rõ ràng để người dùng biết mình đang ở đâu, hệ thống đang thực hiện công việc gì và thao tác tiếp theo sẽ gây ra thay đổi nào. Nếu thông tin quan trọng bị phân tán hoặc trạng thái không được phản ánh kịp thời, người dùng có thể đưa ra lựa chọn dựa trên dữ liệu đã lỗi thời.

Đối với ứng dụng làm việc với ảnh, giới hạn màn hình ảnh hưởng trực tiếp đến khả năng đối chiếu. Chế độ hiển thị nhiều ảnh thu nhỏ giúp quan sát toàn bộ tập dữ liệu, nhưng có thể che khuất những khác biệt nhỏ về biểu cảm, độ nét hoặc chi tiết. Ngược lại, việc mở từng ảnh ở kích thước lớn giúp xem kỹ nội dung nhưng làm giảm khả năng so sánh đồng thời. Do đó, giao diện cần tổ chức nhiều mức quan sát, từ tổng quan đến chi tiết, để hỗ trợ các nhiệm vụ khác nhau của người dùng.

Một đặc điểm khác là ứng dụng không có toàn quyền quyết định thời gian tồn tại và tài nguyên của mình. Trong quá trình sử dụng, người dùng có thể chuyển sang phần mềm khác, khóa màn hình hoặc thay đổi thiết lập thiết bị. Những tác vụ phân tích kéo dài cần được thiết kế cùng với cơ chế quản lý trạng thái để có thể phản ánh đúng phần công việc đã hoàn thành và phần còn lại. Việc chỉ kiểm tra trường hợp người dùng mở ứng dụng và chờ liên tục đến khi xử lý xong chưa đủ để đánh giá tính ổn định.

Từ những đặc điểm trên, phát triển ứng dụng di động cần được xem là sự phối hợp giữa xử lý nghiệp vụ, giao diện và điều kiện vận hành. Một thuật toán có kết quả tốt mới chỉ giải quyết một phần bài toán. Để trở thành chức năng có thể sử dụng, kết quả đó còn phải được cung cấp trong thời gian phù hợp, được trình bày dễ hiểu và duy trì tính nhất quán khi trạng thái thay đổi.

### 2.1.2. Phát triển Native và Cross-platform

Phát triển Native là cách xây dựng ứng dụng bằng những công cụ và ngôn ngữ gắn trực tiếp với một nền tảng. Với hướng tiếp cận này, chương trình có thể sử dụng các thành phần do hệ điều hành cung cấp và được điều chỉnh theo đặc điểm của nền tảng đó. Khi cần hỗ trợ nhiều hệ điều hành, nhóm phát triển thường phải duy trì những phần triển khai tương ứng, dù một số thành phần xử lý có thể được chia sẻ thông qua thư viện chung.

Phát triển Cross-platform, hay đa nền tảng, hướng đến việc tái sử dụng một phần mã nguồn trong nhiều môi trường. Những thành phần như giao diện, mô hình dữ liệu và logic nghiệp vụ có thể được xây dựng theo một cấu trúc chung. Cách tiếp cận này hỗ trợ giảm sự lặp lại trong quá trình phát triển, nhưng mức độ tái sử dụng phụ thuộc vào công nghệ và chức năng của ứng dụng.

Sự khác biệt giữa hai hướng không nên được diễn giải đơn giản thành một lựa chọn luôn tốt hơn. Một ứng dụng có nhiều yêu cầu đặc thù của hệ điều hành có thể cần phần triển khai Native đáng kể. Trong khi đó, một ứng dụng có quy trình và giao diện tương đối thống nhất giữa các nền tảng có thể khai thác hiệu quả mã nguồn dùng chung. Việc lựa chọn cần dựa trên yêu cầu thực tế, nguồn lực và khả năng kiểm thử.

Trong bài toán quản lý thư viện ảnh, nhiều thao tác ở mức nghiệp vụ có thể được mô tả chung, chẳng hạn tổ chức kết quả thành nhóm, quản lý lựa chọn hoặc tính toán độ tương đồng. Tuy nhiên, cách xin quyền, tiếp nhận ảnh và gửi yêu cầu làm thay đổi thư viện còn chịu sự quản lý của từng hệ điều hành. Vì vậy, sử dụng công nghệ đa nền tảng không loại bỏ nhu cầu hiểu và kiểm tra hành vi riêng của nền tảng.

Một nguyên tắc cần thiết là phân biệt phần giao diện dùng chung với hợp đồng dữ liệu ở ranh giới hệ điều hành. Khi chức năng đọc hoặc xóa ảnh trả về kết quả, lớp nghiệp vụ phải hiểu rõ kết quả đó thể hiện điều gì. Nếu bỏ qua sự khác biệt này, ứng dụng có thể hiển thị cùng một giao diện nhưng phản ánh sai trạng thái dữ liệu trên một nền tảng cụ thể.

### 2.1.3. Các đặc điểm của Android

Android cung cấp mô hình ứng dụng trong đó hệ thống phối hợp vòng đời của các thành phần. `Activity` là một thành phần quan trọng liên quan đến tương tác với người dùng và có các giai đoạn như tạo, bắt đầu hiển thị, tiếp nhận tương tác, tạm dừng và ngừng hiển thị. Những thay đổi này được thông báo thông qua các phương thức vòng đời. [Tài liệu Activity của Android](https://developer.android.com/guide/components/activities/intro-activities), [vòng đời Activity](https://developer.android.com/guide/components/activities/activity-lifecycle.html).

Đối với nghiên cứu ứng dụng di động, cơ sở này cho thấy không nên gắn toàn bộ công việc xử lý với một giả định rằng màn hình luôn tồn tại. Một tác vụ phân tích có thể đang thực hiện khi người dùng rời màn hình. Nếu dữ liệu xử lý và dữ liệu giao diện không được phân chia rõ, chương trình có thể tiếp tục cập nhật một trạng thái không còn phù hợp hoặc thực hiện lại công việc khi màn hình được mở lại.

Android cũng quản lý việc tiếp cận dữ liệu đa phương tiện thông qua các cơ chế của nền tảng. MediaStore hỗ trợ làm việc với tài nguyên đa phương tiện trong bộ nhớ dùng chung; Photo Picker là một lựa chọn để người dùng cung cấp quyền truy cập đến những ảnh hoặc video được chọn. Do đó, ứng dụng không nên mặc định rằng việc sử dụng thư viện ảnh đồng nghĩa với quyền truy cập toàn bộ dữ liệu. [Tài liệu Android về dữ liệu đa phương tiện](https://developer.android.com/training/data-storage/shared/media).

Trong quy trình phát hiện ảnh tương đồng, phạm vi truy cập quyết định tập ảnh thực tế có thể phân tích. Nếu người dùng chỉ cung cấp một phần thư viện, kết quả cần được hiểu trong phạm vi đó. Khi quyền thay đổi, thông tin đã lưu từ lần truy cập trước có thể cần được kiểm tra lại. Việc vẫn hiển thị kết quả cũ mà không xem xét trạng thái hiện tại có thể làm người dùng hiểu sai mức độ bao phủ của quá trình phân tích.

Một vấn đề khác là sự thay đổi của dữ liệu bên ngoài ứng dụng. Ảnh có thể được thêm, chỉnh sửa hoặc xóa bởi công cụ khác. Vì vậy, một định danh hoặc đường tham chiếu đã được lưu không tự bảo đảm rằng nội dung ảnh vẫn giữ nguyên. Hệ thống cần có cách nhận biết dữ liệu không còn phù hợp và cập nhật quan hệ giữa ảnh gốc với kết quả phân tích.

Những đặc điểm này đặt ra yêu cầu kiểm thử theo tình huống. Ngoài trường hợp đọc được ảnh và xử lý thành công, cần xem xét trường hợp thiếu quyền, ảnh không còn tồn tại, dữ liệu thay đổi và ứng dụng bị gián đoạn. Đây là điều kiện để đánh giá tính đúng đắn của quy trình trên Android.

### 2.1.4. Các ràng buộc tài nguyên trên thiết bị di động

Thiết bị di động có sự khác biệt về bộ xử lý, bộ nhớ và khả năng thực thi các tác vụ học máy. Ngoài cấu hình phần cứng, hiệu năng còn có thể chịu ảnh hưởng của trạng thái sử dụng tại thời điểm đo. Vì vậy, một phương pháp phân tích ảnh cần được đánh giá trong điều kiện cụ thể, thay vì suy ra tốc độ chỉ từ tên mô hình hoặc số lượng phép toán.

Bộ nhớ là ràng buộc quan trọng vì dung lượng tệp ảnh không phản ánh trực tiếp lượng bộ nhớ cần sau giải mã. Với một ảnh RGB có chiều rộng \(W\), chiều cao \(H\), sử dụng ba kênh màu và một byte cho mỗi kênh, dữ liệu điểm ảnh cần khoảng:

\[
M_{\text{RGB}}=W\times H\times 3
\]

Nếu ảnh có kích thước \(4.000\times 3.000\), riêng dữ liệu RGB chưa nén chiếm 36.000.000 byte, tương đương khoảng 34,3 MiB. Đây chưa phải mức sử dụng bộ nhớ của toàn bộ ứng dụng, vì chương trình còn có thể giữ ảnh thu nhỏ, bản sao tạm, tensor, trọng số và dữ liệu trung gian.

Khi chuyển dữ liệu ảnh sang tensor số thực, số byte cho mỗi phần tử có thể tiếp tục thay đổi. Chẳng hạn, dữ liệu `float32` sử dụng bốn byte cho mỗi giá trị. Do đó, quá trình chuẩn bị đầu vào cần được xem xét cùng cách phân bổ và giải phóng bộ nhớ. Việc giữ đồng thời nhiều bản biểu diễn của cùng một ảnh có thể làm tăng chi phí ngoài dự kiến.

Thời gian xử lý cũng gồm nhiều thành phần. Một tác vụ có thể phải đọc dữ liệu, giải mã ảnh, điều chỉnh hướng, thay đổi kích thước, chuẩn hóa, thực hiện suy luận và so sánh đặc trưng. Nếu chỉ đo thời gian chạy mô hình, kết quả chưa phản ánh đầy đủ thời gian người dùng phải chờ. Ngược lại, phép đo toàn bộ quy trình cần làm rõ những công việc nào đã được tính vào.

Quy mô dữ liệu làm phát sinh thêm yêu cầu về cách tổ chức xử lý. Đọc toàn bộ ảnh độ phân giải cao vào bộ nhớ có thể không phù hợp. Xử lý theo từng phần giúp kiểm soát tài nguyên, nhưng cần phối hợp với quản lý tiến độ và dữ liệu trung gian. Mọi quyết định về kích thước lô xử lý hoặc mức độ song song cần được kiểm chứng bằng phép đo.

Vì vậy, đánh giá hiệu quả trên thiết bị di động cần xem xét đồng thời chất lượng phát hiện, thời gian, bộ nhớ và khả năng tương tác. Tối ưu tốc độ nhưng làm tăng gom nhầm hoặc khiến giao diện khó phản hồi chưa chắc là một cải thiện phù hợp với mục tiêu của hệ thống.

## 2.2. Framework Flutter và ngôn ngữ Dart

### 2.2.1. Tổng quan Flutter

Flutter là công nghệ phát triển ứng dụng đa nền tảng, sử dụng cách mô tả giao diện theo hướng khai báo. Thay vì điều khiển thủ công từng thay đổi của thành phần hiển thị, người phát triển mô tả giao diện tương ứng với trạng thái. Khi dữ liệu liên quan thay đổi, framework phối hợp cập nhật phần giao diện cần thiết. [Tổng quan Flutter](https://docs.flutter.dev/resources/architectural-overview).

Đối với ứng dụng có nhiều trạng thái xử lý, cách tiếp cận này tạo cơ sở để tổ chức giao diện theo những trường hợp rõ ràng. Một màn hình có thể biểu diễn trạng thái chưa có dữ liệu, đang xử lý, hoàn thành hoặc gặp lỗi. Các trạng thái cần được xác định từ nghiệp vụ thay vì chỉ dựa trên sự xuất hiện của một biểu tượng tải.

Ví dụ, “không có kết quả” và “chưa thực hiện phân tích” là hai trạng thái khác nhau. Trường hợp đầu cho biết một tập dữ liệu đã được xử lý nhưng không tìm thấy quan hệ thỏa tiêu chí; trường hợp sau chưa cung cấp bằng chứng để kết luận. Nếu giao diện thể hiện cả hai bằng một danh sách trống, người dùng có thể hiểu nhầm rằng thư viện đã được kiểm tra.

Trong quá trình xây dựng ứng dụng nghiên cứu, Flutter cung cấp công cụ để hiện thực quy trình sử dụng, nhưng không tự giải quyết tính đúng đắn của dữ liệu. Những quyết định như khi nào kết quả được xem là hoàn thành, cách xử lý ảnh bị bỏ qua và thời điểm cập nhật thống kê phải được xác định ở mức thiết kế.

Vì vậy, vai trò của Flutter trong đề tài là nền tảng phát triển và trình bày tương tác. Việc lựa chọn framework không thay thế quá trình phân tích yêu cầu, xây dựng thuật toán và kiểm thử. Kết quả nghiên cứu vẫn cần được đánh giá theo hành vi và dữ liệu thực tế.

### 2.2.2. Kiến trúc Flutter Framework

Ở mức tổng quát, Flutter được tổ chức thành các lớp có trách nhiệm khác nhau. Framework cung cấp những thành phần cấp cao để xây dựng giao diện; engine đảm nhiệm các chức năng nền tảng phục vụ thực thi và kết xuất; thành phần tích hợp với nền tảng kết nối ứng dụng với môi trường hệ điều hành. Sự phân chia này giải thích khả năng sử dụng mã giao diện chung đồng thời tiếp cận những chức năng riêng của thiết bị. [Kiến trúc Flutter](https://docs.flutter.dev/resources/architectural-overview).

Trong thiết kế ứng dụng, cần phân biệt kiến trúc của framework với kiến trúc phần mềm do nhóm xây dựng. Framework cung cấp công cụ, còn việc chia trách nhiệm giữa giao diện, nghiệp vụ và dữ liệu là quyết định của hệ thống. Nếu toàn bộ việc đọc ảnh, chạy mô hình và cập nhật kết quả được đặt trong một thành phần giao diện, sự phụ thuộc có thể trở nên khó kiểm soát.

Một cách tiếp cận phù hợp về mặt nguyên tắc là xác định đầu vào và đầu ra của từng nhóm công việc. Thành phần truy cập dữ liệu cung cấp ảnh hoặc thông tin cần thiết; thành phần xử lý tạo đặc trưng và quan hệ; thành phần trình bày chuyển kết quả thành thông tin có thể quan sát. Các ranh giới này giúp xác định nơi phát sinh lỗi và xây dựng phép kiểm tra tương ứng.

Chẳng hạn, khi một ảnh bị đưa vào nhóm không phù hợp, cần biết nguyên nhân xuất phát từ đặc trưng, ngưỡng so sánh, cách gom nhóm hay cách ánh xạ kết quả ra giao diện. Nếu các trách nhiệm bị trộn lẫn, việc xác định nguyên nhân sẽ khó hơn và có thể dẫn đến chỉnh sửa sai thành phần.

Sự phân tách còn hỗ trợ thay đổi công nghệ. Khi cần khảo sát một cách biểu diễn ảnh khác, mục tiêu là thay đổi thành phần xử lý có liên quan, đồng thời giữ hợp đồng dữ liệu rõ ràng với những phần còn lại. Điều này tạo điều kiện cho thực nghiệm đối chiếu mà không phải viết lại toàn bộ luồng sử dụng.

### 2.2.3. Widget Tree, StatelessWidget và StatefulWidget

Widget là thành phần dùng để mô tả giao diện trong Flutter. Những widget được kết hợp thành cấu trúc cây, thể hiện quan hệ giữa các thành phần của màn hình. Một vùng hiển thị ảnh có thể nằm trong một phần tử danh sách; danh sách nằm trong một vùng bố cục; vùng bố cục tiếp tục thuộc màn hình tổng thể. Cấu trúc này được gọi là cây widget. [Tài liệu xây dựng giao diện Flutter](https://docs.flutter.dev/ui).

`StatelessWidget` được sử dụng khi thành phần không quản lý một đối tượng trạng thái có thể thay đổi trong vòng đời của chính nó. Điều này không có nghĩa nội dung của widget luôn giữ nguyên trong mọi lần xuất hiện. Widget vẫn có thể được xây dựng lại với dữ liệu mới do thành phần bên ngoài cung cấp.

`StatefulWidget` kết hợp với một đối tượng `State` để quản lý những thay đổi trong quá trình hoạt động. Cần phân biệt widget là mô tả cấu hình với đối tượng trạng thái giữ dữ liệu có thể thay đổi. Sự phân biệt này giúp tránh suy nghĩ rằng mọi giá trị thay đổi đều phải được đặt trực tiếp trong cùng một thành phần giao diện.

Trong bài toán ảnh, một thành phần hiển thị ảnh thu nhỏ có thể chỉ nhận dữ liệu và trạng thái lựa chọn từ bên ngoài. Trong khi đó, một màn hình có thể quản lý những trạng thái tương tác cục bộ như vị trí đang xem. Tuy nhiên, lựa chọn ảnh có ảnh hưởng đến nhiều màn hình cần được xem xét như dữ liệu dùng chung, thay vì lưu riêng ở từng phần tử.

Việc tổ chức cây widget còn liên quan đến hiệu năng. Khi dữ liệu thay đổi, cần tránh để những phần không liên quan phải thực hiện lại công việc nặng một cách không cần thiết. Đặc biệt, hàm xây dựng giao diện không nên trở thành nơi lặp lại quá trình trích xuất đặc trưng ảnh.

Đối với danh sách hoặc lưới lớn, tài liệu Flutter khuyến nghị sử dụng cách xây dựng theo nhu cầu thông qua các hàm builder. Cách tổ chức này giúp hạn chế việc tạo đồng thời toàn bộ phần tử hiển thị. Tuy nhiên, hiệu quả vẫn cần được xem xét cùng việc tải ảnh, bộ nhớ đệm và phạm vi cập nhật. [Hướng dẫn hiệu năng Flutter](https://docs.flutter.dev/perf/best-practices).

### 2.2.4. Quản lý trạng thái ứng dụng

Trạng thái là tập thông tin cần thiết để xác định hành vi và nội dung hiển thị tại một thời điểm. Trong một ứng dụng xử lý ảnh, trạng thái có thể bao gồm tập ảnh hiện tại, phạm vi quyền truy cập, tiến độ phân tích, kết quả gom nhóm và lựa chọn của người dùng.

Có thể phân biệt trạng thái tương tác cục bộ với trạng thái được chia sẻ trong ứng dụng. Một giá trị chỉ ảnh hưởng đến một thành phần nhỏ có thể được quản lý tại đó. Ngược lại, thông tin được nhiều màn hình sử dụng cần có cách quản lý thống nhất. Ranh giới cụ thể phụ thuộc vào ngữ cảnh và thiết kế hệ thống. [Phân biệt trạng thái cục bộ và trạng thái ứng dụng](https://docs.flutter.dev/data-and-backend/state-mgmt/ephemeral-vs-app).

Tính nhất quán là yêu cầu quan trọng hơn việc lựa chọn tên một thư viện quản lý trạng thái. Khi tập dữ liệu thay đổi, những thông tin phụ thuộc cũng phải được xem xét. Ví dụ, một ảnh bị loại khỏi tập hiện tại có thể ảnh hưởng đến số lượng ảnh, thành phần nhóm và lựa chọn đã lưu.

Một mô hình trạng thái rõ ràng cần biểu diễn được các giai đoạn xử lý và những chuyển tiếp hợp lệ. Trạng thái “đang phân tích” khác với “đã hủy” hoặc “hoàn thành một phần”. Nếu chương trình chỉ sử dụng một biến đúng hoặc sai để biểu diễn toàn bộ quá trình, các trường hợp ngoại lệ có thể bị gộp lại và khó trình bày chính xác.

Trong nghiên cứu, quản lý trạng thái còn liên quan đến khả năng lặp lại phép thử. Một kết quả cần gắn với tập dữ liệu và cấu hình đã tạo ra nó. Khi người dùng thay đổi tiêu chí, hệ thống phải xác định kết quả cũ còn có giá trị hay cần tính lại. Việc chỉ thay nhãn hiển thị mà giữ nguyên dữ liệu có thể tạo ra sự khác biệt giữa điều người dùng tin rằng đã xảy ra và công việc thực tế.

Do đó, cơ sở của quản lý trạng thái là xác định nguồn dữ liệu, quan hệ phụ thuộc và quy tắc cập nhật. Công cụ triển khai được lựa chọn sau khi các yêu cầu này đã được làm rõ.

### 2.2.5. Lập trình bất đồng bộ với Future, Stream và Isolate

Một ứng dụng xử lý ảnh phải phối hợp nhiều công việc có thời gian hoàn thành khác nhau. Đọc dữ liệu có thể cần chờ; giải mã và tính đặc trưng cần tài nguyên xử lý; giao diện vẫn cần tiếp nhận thao tác. Lập trình bất đồng bộ cung cấp cách mô tả và phối hợp những công việc này mà không buộc toàn bộ quy trình diễn ra như một chuỗi chờ đồng bộ.

Trong Dart, `Future` biểu diễn một kết quả sẽ được hoàn thành ở thời điểm sau, có thể là giá trị hoặc lỗi. `Stream` biểu diễn một chuỗi sự kiện theo thời gian. Các từ khóa `async` và `await` hỗ trợ viết luồng xử lý bất đồng bộ theo cách thuận tiện hơn. [Tài liệu lập trình bất đồng bộ Dart](https://dart.dev/language/async).

Tuy nhiên, bất đồng bộ không đồng nghĩa với song song. Một phép tính nặng được thực hiện đồng bộ trên isolate hiện tại vẫn có thể giữ thời gian xử lý của isolate đó, dù hàm bao quanh được khai báo `async`. Vì vậy, cần phân biệt công việc đang chờ dữ liệu với công việc đang sử dụng bộ xử lý.

Dart sử dụng isolate như một đơn vị thực thi đồng thời. Các isolate trao đổi thông tin bằng thông điệp và không chia sẻ bộ nhớ khả biến theo mô hình luồng dùng chung thông thường. Tổ chức công việc trong isolate khác có thể giúp tách phần tính toán khỏi isolate phục vụ giao diện. [Mô hình concurrency của Dart](https://dart.dev/language/concurrency), [tài liệu Isolate](https://dart.dev/language/isolates).

Dù vậy, việc tạo isolate và truyền dữ liệu cũng có chi phí. Nếu công việc quá nhỏ hoặc dữ liệu phải trao đổi quá nhiều, tổng thời gian có thể không cải thiện. Khả năng sử dụng hiệu quả cần được xác định theo kích thước tác vụ, dạng dữ liệu và điều kiện thiết bị.

Một vấn đề khác là kết quả trả về muộn. Khi một tác vụ đang chạy, người dùng có thể đổi dữ liệu hoặc bắt đầu một phiên khác. Chương trình cần có cơ sở nhận diện kết quả thuộc về phiên nào để tránh đưa kết quả cũ vào trạng thái mới. Đây là yêu cầu điều phối nghiệp vụ, không tự được giải quyết bằng việc sử dụng `Future`.

Đối với thư viện học máy native, mô hình thực thi còn phụ thuộc vào runtime. Isolate của Dart, luồng nội bộ của runtime và phần cứng tăng tốc là những thành phần khác nhau. Việc phối hợp cần được kiểm tra để tránh tăng mức song song vượt quá khả năng có lợi của thiết bị.

### 2.2.6. Điều hướng và quản lý vòng đời ứng dụng

Điều hướng mô tả cách người dùng chuyển giữa những phần của ứng dụng. Trong bài toán quản lý ảnh, luồng sử dụng có thể đi từ danh sách tổng quan đến một nhóm rồi đến ảnh chi tiết. Quan hệ giữa các màn hình cần duy trì được ngữ cảnh để người dùng quay lại và tiếp tục công việc mà không mất lựa chọn ngoài dự kiến.

Trạng thái điều hướng và trạng thái xử lý có liên quan nhưng không hoàn toàn giống nhau. Việc đóng màn hình chi tiết chưa chắc đồng nghĩa phải hủy toàn bộ phiên phân tích. Ngược lại, nếu một tác vụ chỉ có ý nghĩa đối với dữ liệu của màn hình đã đóng, chương trình cần xác định có tiếp tục hay không.

Quản lý vòng đời còn liên quan đến tài nguyên. Một thành phần có thể tạo đăng ký nhận sự kiện, bộ điều khiển hoặc giữ dữ liệu phục vụ hiển thị. Khi thành phần không còn được sử dụng, những tài nguyên đó cần được xử lý phù hợp để tránh tiếp tục nhận thông tin không cần thiết.

Đối với tác vụ kéo dài, cần phân biệt việc hủy yêu cầu ở giao diện với việc công việc nền thực sự dừng. Một thông báo “đã hủy” chỉ có ý nghĩa khi phạm vi công việc còn tiếp tục và cách xử lý kết quả đã được xác định. Một số thao tác có thể không dừng ngay tại thời điểm người dùng nhấn nút, nên chương trình cần mô tả đúng trạng thái.

Khả năng khôi phục cũng cần được hiểu theo từng lớp dữ liệu. Khôi phục trạng thái hiển thị có thể giúp tiếp tục quan sát kết quả, nhưng không tự khôi phục ảnh đã thay đổi hoặc bị xóa. Những dữ liệu giữ trong bộ nhớ và những dữ liệu đã lưu bền vững cần có vai trò rõ ràng.

Vì vậy, điều hướng và vòng đời cần được đưa vào kiểm thử chức năng. Chỉ kiểm tra từng màn hình độc lập sẽ khó phát hiện những sai lệch xuất hiện khi người dùng quay lại, mở lại ứng dụng hoặc thay đổi ngữ cảnh trong lúc xử lý.

## 2.3. Cơ sở lý thuyết về dữ liệu ảnh số

### 2.3.1. Cấu trúc ảnh số và các mức biểu diễn dữ liệu

Ảnh số có thể được xem xét ở nhiều mức. Ở mức lưu trữ, ảnh là một tệp có cấu trúc theo định dạng. Ở mức giải mã, ảnh là tập hợp các giá trị điểm ảnh. Ở mức phân tích, ảnh có thể được chuyển thành những đặc trưng mô tả màu sắc, cấu trúc hoặc nội dung. Mỗi mức cung cấp một loại thông tin và phù hợp với những phép so sánh khác nhau.

Một ảnh được biểu diễn bằng lưới điểm ảnh có chiều rộng và chiều cao xác định. Với ảnh màu RGB, mỗi điểm chứa ba thành phần tương ứng với đỏ, lục và lam. Một số dạng dữ liệu bổ sung kênh alpha để thể hiện độ trong suốt. Các giá trị này là đầu vào số học, nhưng chưa trực tiếp cho biết đối tượng hoặc ý nghĩa của cảnh.

Sự giống nhau ở một mức không nhất thiết kéo theo giống nhau ở mức khác. Hai tệp có metadata khác nhau có thể cho cùng dữ liệu điểm ảnh sau giải mã. Ngược lại, một ảnh được nén lại có thể thay đổi giá trị điểm ảnh nhưng vẫn trông gần như không đổi với người quan sát.

Khi nghiên cứu ảnh tương đồng, cần xác định mức biểu diễn được sử dụng cho từng kết luận. Nếu mục tiêu là tìm bản sao nguyên vẹn, dữ liệu tệp là căn cứ trực tiếp. Nếu mục tiêu là nhận diện các phiên bản gần giống, cần một biểu diễn có khả năng chấp nhận những thay đổi được quy định.

Việc phân biệt các mức biểu diễn cũng giúp tổ chức thực nghiệm. Kết quả “không trùng tệp” không thể được diễn giải thành “không giống về hình ảnh”. Tương tự, điểm đặc trưng cao chưa đủ để kết luận hai tệp là bản sao. Mỗi kết luận cần gắn với phương pháp đã tạo ra nó.

### 2.3.2. Định dạng ảnh, nén và thông tin metadata

Định dạng ảnh quy định cách dữ liệu được tổ chức trong tệp. Những định dạng khác nhau có thể sử dụng cách mã hóa và lưu thông tin bổ sung khác nhau. Trong thực tế, một thư viện có thể chứa nhiều định dạng và nhiều mức chất lượng, nên quy trình phân tích cần xác định dạng dữ liệu mà công cụ đọc ảnh có thể tiếp nhận.

Nén không mất dữ liệu hướng đến khôi phục chính xác dữ liệu được mã hóa, trong khi nén mất dữ liệu chấp nhận loại bỏ một phần thông tin để giảm dung lượng. Khi một ảnh được lưu lại bằng quá trình nén mất dữ liệu, giá trị điểm ảnh có thể thay đổi. Vì vậy, so sánh trực tiếp dữ liệu tệp hoặc từng điểm ảnh có thể không phù hợp với mục tiêu tìm các phiên bản trông gần giống nhau.

Metadata cung cấp thông tin liên quan đến ảnh nhưng không phải toàn bộ nội dung thị giác. Tùy nguồn dữ liệu, thông tin có thể bao gồm thời điểm chụp, kích thước, hướng hiển thị hoặc thiết bị tạo ảnh. Những thuộc tính này có thể hỗ trợ lựa chọn ảnh để đối chiếu, nhưng cũng có thể thiếu, thay đổi hoặc không phản ánh đúng quan hệ cần tìm.

Chẳng hạn, hai ảnh chụp liên tiếp thường có thời điểm gần nhau, nhưng một bản sao được tải về sau đó có thể có thời gian lưu khác. Nếu chỉ so sánh trong một khoảng thời gian hẹp, hệ thống có thể bỏ qua trường hợp này. Ngược lại, những ảnh được tạo cùng thời điểm chưa chắc giống về nội dung.

Định dạng và metadata vì vậy cần được xem là thông tin hỗ trợ. Nghiên cứu cần giải thích rõ thuộc tính nào được sử dụng, vai trò của nó trong quy trình và tác động khi dữ liệu thiếu hoặc không đáng tin cậy. Việc kết hợp thông tin chỉ có ý nghĩa khi không làm mất tính nhất quán của tiêu chí tương đồng.

### 2.3.3. Tiền xử lý và chuẩn hóa ảnh

Tiền xử lý là quá trình chuẩn bị dữ liệu trước khi áp dụng phương pháp phân tích. Công việc có thể bao gồm giải mã, xử lý hướng hiển thị, thay đổi kích thước, chuyển đổi kênh màu và chuyển dữ liệu sang dạng số phù hợp.

Hướng hiển thị là một ví dụ cho thấy dữ liệu lưu và hình người dùng nhìn thấy có thể khác nhau. Nếu ảnh cần được xoay theo thông tin hướng nhưng bước này bị bỏ qua, phương pháp có thể nhận dữ liệu theo một bố cục không phù hợp. Kết quả so sánh khi đó phản ánh sự khác biệt do quy trình đọc ảnh tạo ra.

Thay đổi kích thước giúp đưa ảnh về đầu vào thống nhất và giảm chi phí xử lý. Tuy nhiên, việc giảm độ phân giải làm mất một phần chi tiết. Một khác biệt nhỏ có thể không còn quan sát được sau khi thu nhỏ. Nếu kéo giãn ảnh không giữ tỷ lệ, hình dạng của đối tượng cũng có thể thay đổi.

Một số quy trình lựa chọn cắt ảnh để tạo kích thước cố định. Cách này có thể giữ hình dạng nhưng loại bỏ thông tin ở vùng ngoài. Ngược lại, bổ sung vùng đệm giữ được toàn bộ nội dung nhưng tạo thêm vùng không thuộc cảnh gốc. Quyết định lựa chọn phải gắn với yêu cầu của phương pháp và loại ảnh được nghiên cứu.

Chuẩn hóa giá trị số là bước chuyển dữ liệu về phạm vi hoặc phân bố phù hợp. Chẳng hạn, dữ liệu có thể được chia theo một hệ số hoặc chuẩn hóa theo từng kênh. Các giá trị cụ thể phải dựa trên yêu cầu của mô hình hoặc phương pháp đang dùng; không có một công thức mặc định phù hợp cho mọi trường hợp.

Vì ảnh hưởng trực tiếp đến đặc trưng, tiền xử lý phải được ghi nhận như một phần của cấu hình thực nghiệm. Khi thay đổi bước này, cần xem xét lại tính tương thích của kết quả đã lưu và thực hiện đánh giá tương ứng.

### 2.3.4. Đặc trưng thị giác và vector biểu diễn ảnh

Đặc trưng là thông tin được trích xuất từ ảnh để phục vụ phân tích. Những đặc trưng đơn giản có thể mô tả phân bố màu hoặc quan hệ độ sáng; những đặc trưng khác có thể phản ánh cạnh, hình dạng và kết cấu. Các mô hình học sâu tạo ra những biểu diễn được học từ dữ liệu thay vì chỉ dựa trên công thức thiết kế thủ công.

Một vector biểu diễn ảnh có dạng:

\[
\mathbf{x}=[x_1,x_2,\ldots,x_d]
\]

Trong đó, \(d\) là số chiều và mỗi phần tử là một giá trị số của biểu diễn. Ý nghĩa riêng của từng chiều không nhất thiết tương ứng với một thuộc tính mà con người có thể gọi tên. Giá trị sử dụng thường nằm ở quan hệ giữa các vector trong cùng một không gian biểu diễn.

Hai ảnh được xem là gần nhau khi vector của chúng đạt điều kiện theo độ đo đã chọn. Tuy nhiên, sự gần nhau phụ thuộc vào cách đặc trưng được xây dựng. Một biểu diễn nhấn mạnh loại đối tượng có thể đưa hai ảnh khác nhau về bố cục đến gần nhau; một biểu diễn chú trọng cấu trúc tổng thể có thể phản ứng khác.

Do đó, cần phân biệt chất lượng biểu diễn với tên độ đo. Cùng sử dụng cosine nhưng hai mô hình có thể tạo ra kết quả rất khác. Độ đo chỉ tính quan hệ trên dữ liệu được cung cấp, không bổ sung thông tin mà đặc trưng đã bỏ qua.

Vector cũng cần được quản lý theo nguồn gốc. Những đặc trưng cùng số chiều chưa chắc có thể so sánh trực tiếp nếu được tạo bởi mô hình hoặc cấu hình khác nhau. Tính tương thích phải được xác định dựa trên toàn bộ quy trình trích xuất.

### 2.3.5. Dữ liệu thiếu, ảnh lỗi và tính toàn vẹn của tập phân tích

Không phải mọi ảnh được liệt kê đều có thể đưa vào phân tích. Một số trường hợp có thể thiếu dữ liệu, không giải mã được hoặc không còn quyền truy cập. Ngoài ra, nội dung ảnh có thể thay đổi trong thời gian giữa lúc thu thập thông tin và lúc xử lý.

Hệ thống cần phân biệt ảnh chưa xử lý, ảnh xử lý thành công và ảnh bị bỏ qua. Nếu một ảnh bị lỗi và bị loại khỏi tập mà không ghi nhận, kết quả đánh giá có thể trông tốt hơn vì những trường hợp khó đã biến mất khỏi mẫu. Do đó, tỷ lệ bao phủ dữ liệu là thông tin cần được báo cáo cùng chất lượng trên những ảnh xử lý thành công.

Quan hệ giữa định danh ảnh và đặc trưng phải được duy trì rõ ràng. Việc dựa hoàn toàn vào vị trí trong danh sách có thể gây sai lệch khi một ảnh bị loại hoặc thứ tự thay đổi. Nếu đặc trưng của ảnh này bị ánh xạ sang ảnh khác, lỗi xảy ra ở toàn bộ kết quả dù phép tính tương đồng vẫn thực hiện đúng.

Khi lưu dữ liệu trung gian, cần giữ đủ thông tin để kiểm tra sự tương ứng với ảnh nguồn và cấu hình xử lý. Tuy nhiên, việc lưu kết quả không có nghĩa hệ thống có bản sao của ảnh. Đây là hai loại dữ liệu có vai trò khác nhau và cần được giải thích riêng.

Tính toàn vẹn trong nghiên cứu vì vậy bao gồm cả việc đọc đúng ảnh, gắn đúng đặc trưng và trình bày đúng phạm vi đã phân tích. Những nội dung này cần được kiểm tra trước khi sử dụng kết quả để kết luận về chất lượng thuật toán.

## 2.4. Các phương pháp so sánh ảnh và công nghệ phân tích liên quan

### 2.4.1. So sánh chính xác theo dữ liệu tệp

So sánh chính xác theo dữ liệu tệp kiểm tra xem hai tệp có cùng chuỗi byte hay không. Đây là một tiêu chí có ý nghĩa rõ ràng: nếu mọi byte tương ứng giống nhau và độ dài bằng nhau, hai tệp trùng dữ liệu.

Cách tiếp cận này phù hợp với việc xác định bản sao nguyên vẹn. Tuy nhiên, một thay đổi nhỏ ở metadata hoặc cách mã hóa cũng có thể làm hai tệp không còn trùng, dù nội dung hiển thị gần giống. Do đó, phạm vi kết luận cần được giới hạn ở mức dữ liệu tệp.

Khi có nhiều tệp, có thể sử dụng kích thước và hash nội dung để lọc ứng viên trước khi đối chiếu. Hash chuyển dữ liệu đầu vào thành một giá trị có độ dài xác định theo thuật toán. Với hash mật mã, mục tiêu không phải duy trì mức tương đồng thị giác, nên không sử dụng khoảng cách giữa các giá trị hash để đo độ giống của ảnh.

Nếu yêu cầu xác nhận tuyệt đối, các tệp có cùng hash có thể tiếp tục được đối chiếu byte. Cách tổ chức này giúp phân biệt một công cụ lọc hiệu quả với căn cứ kết luận cuối cùng. Nó cũng nhắc rằng mọi phương pháp cần có phạm vi bảo đảm được mô tả rõ.

Trong nghiên cứu ảnh tương đồng, đối chiếu chính xác có thể được sử dụng như một phương pháp cơ sở cho nhóm bản sao dữ liệu. Tuy nhiên, kết quả tốt ở nhóm này chưa thể hiện khả năng tìm các phiên bản đã biến đổi hoặc những ảnh chụp gần giống nhau.

### 2.4.2. So sánh theo điểm ảnh và cấu trúc ảnh

So sánh theo điểm ảnh dựa trên sự khác biệt giữa các giá trị ở những vị trí tương ứng. Một phép đo phổ biến về mặt toán học là sai số bình phương trung bình:

\[
MSE=\frac{1}{N}\sum_{k=1}^{N}(I_k-J_k)^2
\]

Trong đó, \(I_k\) và \(J_k\) là các giá trị tương ứng, còn \(N\) là số phần tử được so sánh. Phép đo này đòi hỏi xác định rõ cách đưa hai ảnh về cùng kích thước và quan hệ vị trí.

MSE nhỏ cho biết dữ liệu tương ứng gần nhau theo phép tính, nhưng chưa phản ánh đầy đủ cách con người nhìn nhận. Một thay đổi nhỏ về vị trí có thể tạo sai khác ở nhiều điểm ảnh. Ngược lại, một sai lệch cục bộ có ý nghĩa đối với người dùng có thể bị làm giảm ảnh hưởng khi tính trung bình trên toàn bộ ảnh.

SSIM là một hướng đánh giá sự tương đồng cấu trúc được đề xuất trong nghiên cứu chất lượng ảnh. Phương pháp xem xét các thành phần liên quan đến độ sáng, độ tương phản và cấu trúc, thay vì chỉ cộng sai số từng điểm. Đây là cơ sở tham khảo khi cần nghiên cứu quan hệ giữa ảnh gốc và ảnh có biến dạng. [Wang và cộng sự, nghiên cứu SSIM](https://ieeexplore.ieee.org/document/1284395/), [trang tài liệu SSIM](https://www.cns.nyu.edu/~lcv/ssim/).

Tuy nhiên, một chỉ số chất lượng ảnh tham chiếu không tự trở thành lời giải cho mọi tình huống tìm ảnh tương đồng. Hai ảnh chụp khác góc nhìn có thể cần xử lý quan hệ không gian trước khi đối chiếu. Vì vậy, cần xem xét giả định của độ đo và cách chuẩn bị dữ liệu trước khi đưa vào thực nghiệm.

### 2.4.3. Băm cảm nhận và khoảng cách Hamming

Băm cảm nhận tạo dấu vân tay từ những đặc điểm cảm nhận của nội dung. Trong bài toán ảnh, biểu diễn thường có kích thước gọn hơn dữ liệu điểm ảnh, nhằm hỗ trợ so sánh những hình ảnh gần giống nhau trong phạm vi biến đổi mà phương pháp hướng đến. [Tài liệu pHash](https://phash.org/docs/howto.html).

Một số cách xây dựng hash dựa trên độ sáng hoặc sự thay đổi độ sáng giữa những vị trí. Những cách khác sử dụng thông tin biến đổi của ảnh. Sự khác nhau trong cách giữ thông tin dẫn đến sự khác nhau về độ nhạy với nén, cắt, xoay hoặc thay đổi bố cục. Do đó, tên gọi băm cảm nhận không đại diện cho một hành vi duy nhất.

Với hai mã nhị phân có cùng độ dài \(m\), khoảng cách Hamming được xác định bằng số vị trí có giá trị khác nhau:

\[
d_H(h_1,h_2)=
\sum_{k=1}^{m}\mathbf{1}[h_{1k}\neq h_{2k}]
\]

Trong đó, hàm chỉ báo nhận giá trị 1 khi hai bit khác nhau và 0 khi giống nhau. Khoảng cách nhỏ cho biết hai mã gần nhau theo biểu diễn đang dùng.

Ví dụ, hai chuỗi `10110010` và `10100011` khác nhau ở hai vị trí nên có khoảng cách Hamming bằng 2. Đây là minh họa phép tính; kết luận hai ảnh có gần trùng hay không còn phụ thuộc vào thuật toán tạo hash và tiêu chí thực nghiệm.

Không nên áp dụng cùng một ngưỡng cho mọi loại hash. Độ dài mã, phân bố khoảng cách và khả năng chịu biến đổi có thể khác nhau. Nghiên cứu cần khảo sát trên dữ liệu mục tiêu, đồng thời ghi nhận những trường hợp khác nội dung nhưng có cấu trúc đơn giản khiến hash gần nhau.

### 2.4.4. So sánh vector đặc trưng bằng cosine và khoảng cách Euclid

Khi mỗi ảnh được biểu diễn bằng vector, mức độ liên quan có thể được xác định thông qua một độ đo. Cosine similarity đo tích vô hướng đã chuẩn hóa giữa hai vector khác không:

\[
s(\mathbf{x},\mathbf{y})=
\frac{\mathbf{x}^{T}\mathbf{y}}
{\|\mathbf{x}\|_2\|\mathbf{y}\|_2}
\]

Trong trường hợp tổng quát, cosine nằm trong khoảng từ \(-1\) đến \(1\). Khi hai vector được chuẩn hóa có cùng hướng, giá trị bằng 1. [Định nghĩa cosine similarity](https://scikit-learn.org/stable/modules/generated/sklearn.metrics.pairwise.cosine_similarity.html).

Khoảng cách Euclid đo độ dài đoạn nối hai điểm trong không gian:

\[
d_E(\mathbf{x},\mathbf{y})=
\sqrt{\sum_{k=1}^{d}(x_k-y_k)^2}
\]

Độ tương đồng và khoảng cách có chiều diễn giải khác nhau. Cosine lớn thường được xem là gần hơn theo hướng vector, trong khi khoảng cách nhỏ thể hiện hai điểm gần nhau hơn.

Nếu hai vector được chuẩn hóa về độ dài bằng 1, có quan hệ:

\[
\|\mathbf{x}-\mathbf{y}\|_2^2
=
2-2\mathbf{x}^{T}\mathbf{y}
\]

Quan hệ này giúp giải thích sự liên hệ giữa hai độ đo trong điều kiện chuẩn hóa cụ thể. Nó không có nghĩa mọi dữ liệu dùng cosine và Euclid đều cho kết quả tương đương.

Một điểm quan trọng là cosine không phải xác suất hai ảnh là bản sao. Điểm số chỉ phản ánh quan hệ của những vector được cung cấp. Nếu đặc trưng nhấn mạnh chủ đề, hai ảnh cùng loại đối tượng có thể đạt điểm cao nhưng vẫn cần được xem là những ảnh riêng biệt.

Vector có độ dài bằng 0 cũng cần được xử lý trước vì công thức cosine không xác định khi mẫu số bằng 0. Việc âm thầm đưa dữ liệu không hợp lệ vào phép so sánh có thể làm sai kết quả hoặc tạo những giá trị khó diễn giải.

### 2.4.5. Học sâu và học biểu diễn hình ảnh

Học sâu sử dụng các mô hình gồm nhiều phép biến đổi có tham số để học quan hệ từ dữ liệu. Trong lĩnh vực hình ảnh, mô hình có thể được huấn luyện để phân loại, phát hiện đối tượng hoặc tạo biểu diễn phục vụ những nhiệm vụ tiếp theo.

Học biểu diễn tập trung vào việc tạo đặc trưng có ích. Thay vì chỉ quan tâm nhãn cuối cùng, nghiên cứu có thể sử dụng dữ liệu trung gian hoặc đầu ra đặc trưng để so sánh ảnh. Tuy nhiên, biểu diễn không độc lập với mục tiêu huấn luyện. Một mô hình được tối ưu để phân biệt loại đối tượng có thể bỏ qua những khác biệt nhỏ bên trong cùng một loại.

Cần phân biệt học có giám sát, học tự giám sát và các hình thức sử dụng nhiều nguồn tín hiệu. Trong học có giám sát, mô hình được cung cấp nhãn theo nhiệm vụ. Trong học tự giám sát, tín hiệu học được xây dựng từ dữ liệu và cách tổ chức nhiệm vụ. Những mô hình liên kết ảnh với văn bản sử dụng quan hệ giữa hai loại dữ liệu để hình thành biểu diễn.

Sự phân biệt này có ý nghĩa đối với đề tài vì “không cần gán nhãn cho từng ảnh khi sử dụng” không đồng nghĩa “mô hình không học từ dữ liệu”. Mô hình đã huấn luyện vẫn mang những đặc điểm được hình thành từ dữ liệu và mục tiêu trước đó.

Khi áp dụng một mô hình có sẵn, cần xem xét khả năng chuyển giao sang dữ liệu mục tiêu. Chất lượng trên một bộ kiểm tra công khai chưa thể thay thế thực nghiệm đối với ảnh gần trùng trong thư viện cá nhân. Những trường hợp cùng chủ đề nhưng khác chi tiết cần được đưa vào đánh giá để quan sát giới hạn biểu diễn.

### 2.4.6. Kiến trúc CNN, MobileNet và Vision Transformer

Mạng nơ-ron tích chập, thường gọi là CNN, xử lý ảnh bằng các phép tích chập để trích xuất thông tin từ những vùng dữ liệu. Khi các lớp được kết hợp, mô hình có thể hình thành những biểu diễn ở nhiều mức độ. Trong ứng dụng, đặc trưng được lấy từ CNN có thể được sử dụng cho tác vụ tiếp theo nếu phù hợp với mục tiêu nghiên cứu.

MobileNet là một hướng thiết kế CNN chú trọng hiệu quả tính toán cho các ứng dụng thị giác trên thiết bị di động. Công trình giới thiệu việc sử dụng tích chập tách theo chiều sâu và các tham số điều chỉnh để cân bằng tài nguyên với chất lượng. Đây là một ví dụ về việc kiến trúc mô hình được nghiên cứu cùng điều kiện triển khai. [Howard và cộng sự, MobileNets](https://arxiv.org/abs/1704.04861).

Vision Transformer, hay ViT, tiếp cận ảnh thông qua các phần ảnh được biểu diễn thành chuỗi đầu vào cho kiến trúc Transformer. Công trình gốc nghiên cứu khả năng sử dụng hướng tiếp cận này trong nhận dạng ảnh ở quy mô dữ liệu lớn. [Dosovitskiy và cộng sự, Vision Transformer](https://arxiv.org/abs/2010.11929).

Cần phân biệt kiến trúc với phương pháp huấn luyện. Hai mô hình cùng sử dụng ViT có thể được học theo mục tiêu khác nhau và tạo ra đặc trưng có hành vi khác nhau. Tương tự, việc một kiến trúc được thiết kế cho môi trường di động chưa đủ để kết luận nó phù hợp hơn với mọi bộ ảnh.

Trong nghiên cứu, các nhóm kiến trúc giúp hình thành những phương án có thể khảo sát. Việc lựa chọn phải đi kèm cấu hình cụ thể, quy trình đầu vào và phép đo. Không nên so sánh chung “CNN” với “Transformer” như hai phương pháp đơn lẻ nếu chưa xác định mô hình và điều kiện tương ứng.

### 2.4.7. Các mô hình CLIP, DINOv2 và DINOv3

CLIP học mối liên hệ giữa ảnh và văn bản thông qua mục tiêu học tương phản. Biểu diễn ảnh và biểu diễn văn bản được học để phản ánh quan hệ giữa các cặp tương ứng. Công trình cho thấy khả năng chuyển giao sang những tác vụ thị giác thông qua thông tin ngôn ngữ. [Radford và cộng sự, CLIP](https://arxiv.org/abs/2103.00020).

Đối với phát hiện ảnh tương đồng, bộ mã hóa ảnh của CLIP là một hướng khảo sát về biểu diễn. Tuy nhiên, sự liên quan theo ngữ nghĩa có thể rộng hơn mức gần trùng cần tìm. Vì vậy, cần đánh giá riêng trường hợp cùng chủ thể nhưng khác khoảnh khắc, thay vì chỉ kiểm tra những phiên bản dễ nhận biết của cùng ảnh.

DINOv2 nghiên cứu việc học đặc trưng thị giác theo hướng tự giám sát, với mục tiêu tạo biểu diễn có thể sử dụng cho nhiều tác vụ ở mức ảnh và điểm ảnh. Công trình cung cấp cơ sở để khảo sát các đặc trưng thị giác tổng quát mà không phải huấn luyện từ đầu cho từng nhiệm vụ. [Oquab và cộng sự, DINOv2](https://arxiv.org/abs/2304.07193).

Trong bài toán của đề tài, việc sử dụng một biểu diễn như vậy vẫn cần xác định cách lấy đặc trưng, chuẩn hóa và chọn độ đo. Chất lượng của mô hình trên các nhiệm vụ được công bố chưa trực tiếp chứng minh khả năng phát hiện ảnh gần trùng trong điều kiện nghiên cứu.

DINOv3 tiếp tục phát triển hướng biểu diễn thị giác tự giám sát và cung cấp các mô hình công khai phục vụ nghiên cứu. Đây là một hướng cần được nhận diện trong bối cảnh công nghệ, đồng thời xem xét về điều kiện sử dụng và khả năng triển khai. [Kho mô hình DINOv3](https://github.com/facebookresearch/dinov3).

Các mô hình trên có thể được đưa vào phần khảo sát mà không bắt buộc phải cùng xuất hiện trong thực nghiệm. Báo cáo cần phân biệt “được nghiên cứu qua tài liệu” với “đã được chạy và đánh giá”. Những kết luận so sánh chỉ được xây dựng từ phần thực nghiệm có đủ điều kiện đối chiếu.

### 2.4.8. Ngưỡng tương đồng và phương pháp gom nhóm

Độ đo tạo ra một giá trị số, còn quyết định ảnh có liên quan cần một quy tắc. Với cosine, một cặp có thể được chấp nhận khi điểm số không nhỏ hơn ngưỡng. Với khoảng cách, điều kiện thường là không lớn hơn một giới hạn. Ngưỡng là tham số của phương pháp và cần được lựa chọn theo dữ liệu mục tiêu.

Khi ngưỡng tương đồng giảm, số cặp được chấp nhận có thể tăng, bao gồm cả những cặp đúng và những cặp không phù hợp. Khi ngưỡng tăng, kết quả có thể chặt hơn nhưng bỏ sót nhiều hơn. Tác động cụ thể cần được đo, vì phân bố điểm số thay đổi theo loại đặc trưng và bộ ảnh.

Sau bước xác định cặp, một hệ thống có thể tổ chức ảnh thành nhóm. Nếu biểu diễn mỗi ảnh là một đỉnh và mỗi cặp đạt điều kiện là một cạnh, các thành phần liên thông tạo ra một cách nhóm tự nhiên. Tuy nhiên, cách này có thể xuất hiện hiện tượng nối chuỗi.

Chẳng hạn, A giống B và B giống C không bảo đảm A giống C theo cùng điều kiện. Một nhóm có thể mở rộng dần và chứa những ảnh khác nhau đáng kể. Nếu chỉ kiểm tra vài cạnh trong nhóm, người nghiên cứu có thể bỏ qua sự thiếu đồng nhất của toàn bộ nhóm.

Một quy tắc chặt hơn có thể yêu cầu mọi cặp trong nhóm đều thỏa tiêu chí. Đổi lại, những chuỗi ảnh có liên hệ mà người dùng muốn xem chung có thể bị chia nhỏ. Một hướng khác sử dụng ảnh đại diện, nhưng khi đó cần giải thích cách chọn đại diện và cách kiểm tra ảnh còn lại.

Vì vậy, phương pháp gom nhóm là một thành phần cần đánh giá riêng. Chất lượng phân loại cặp và tính hữu ích của nhóm không hoàn toàn tương đương. Kế hoạch kiểm thử phải xác định rõ mức kết quả mà người dùng thực sự tiếp nhận.

### 2.4.9. Độ phức tạp tính toán và lựa chọn cặp ứng viên

Với \(n\) ảnh, số cặp khác nhau nếu so sánh toàn bộ là:

\[
N_{\text{cặp}}=\frac{n(n-1)}{2}
\]

Nếu mỗi phép so sánh vector có chi phí phụ thuộc tuyến tính vào số chiều \(d\), cách đối chiếu toàn bộ có độ phức tạp xấp xỉ \(O(n^2d)\). Công thức này mô tả mức tăng theo quy mô, không trực tiếp cho biết thời gian chạy.

Ví dụ, \(1.000\) ảnh tạo ra \(499.500\) cặp, còn \(2.000\) ảnh tạo ra \(1.999.000\) cặp. Khi số ảnh tăng gấp đôi, số cặp tăng gần bốn lần. Vì vậy, một cấu hình hoạt động thuận lợi ở tập nhỏ có thể gặp giới hạn khi mở rộng.

Có thể giảm số cặp bằng những điều kiện chọn ứng viên, chẳng hạn thông tin thời gian hoặc cách tổ chức chỉ mục đặc trưng. Tuy nhiên, việc lọc có thể loại bỏ cả những cặp đúng. Một bản sao được lưu ở thời điểm khác có thể bị bỏ qua nếu chỉ so sánh ảnh gần nhau về thời gian.

Do đó, cần đánh giá cả phạm vi mà bước chọn ứng viên giữ lại. Nếu chỉ đo độ chính xác trên những cặp đã được phép so sánh, nghiên cứu có thể không nhìn thấy các cặp đúng bị loại từ trước.

Các cấu trúc chỉ mục hoặc phương pháp tìm lân cận gần có thể được xem xét khi dữ liệu lớn hơn, nhưng cũng có chi phí xây dựng, bộ nhớ và đặc điểm xấp xỉ. Trong phạm vi đề tài, quyết định sử dụng cần dựa trên quy mô thực tế và bằng chứng hiệu năng, không chỉ vì phương pháp được xem là hiện đại.

### 2.4.10. ONNX, ONNX Runtime và suy luận trên thiết bị

ONNX là một định dạng biểu diễn mô hình tính toán thông qua đồ thị, toán tử và dữ liệu tham số. Cần phân biệt định dạng mô hình với bộ thực thi. Một tệp ONNX mô tả công việc cần thực hiện, còn runtime cung cấp khả năng chạy những phép toán được hỗ trợ. [Tài liệu ONNX](https://onnx.ai/onnx/intro/).

ONNX Runtime Mobile hỗ trợ triển khai suy luận trên các nền tảng di động. Quá trình sử dụng cần xem xét tính tương thích của toán tử, kiểu dữ liệu và cấu hình thực thi. Tài liệu cũng cung cấp công cụ hỗ trợ đánh giá mức độ phù hợp của mô hình với môi trường di động. [Triển khai ONNX Runtime Mobile](https://onnxruntime.ai/docs/tutorials/mobile/), [Model Usability Checker](https://onnxruntime.ai/docs/tutorials/mobile/helpers/model-usability-checker.html).

Xuất thành công một tệp mô hình chưa đủ để xác nhận việc chuyển đổi là đúng. Cần đưa cùng dữ liệu đầu vào qua mô hình tham chiếu và mô hình đã chuyển đổi để đối chiếu đầu ra trong sai số được chấp nhận. Nếu bỏ qua bước này, sai lệch từ quá trình chuyển đổi có thể bị nhầm thành đặc điểm của phương pháp.

Khả năng sử dụng phần cứng tăng tốc còn phụ thuộc vào mô hình và thành phần thực thi. Không nên kết luận mọi mô hình chạy qua cùng runtime đều có hiệu năng giống nhau. Những phép toán không được hỗ trợ theo một cấu hình có thể làm thay đổi cách thực thi hoặc khả năng sử dụng.

Trong nghiên cứu, cần ghi nhận phiên bản mô hình, cấu hình runtime và cách chuẩn bị dữ liệu. Những yếu tố này tạo thành điều kiện tái lập phép đo. Khi một yếu tố thay đổi, kết quả chất lượng và hiệu năng cần được xem xét lại ở mức phù hợp.

### 2.4.11. Lưu trữ cục bộ và bộ nhớ đệm đặc trưng

Lưu trữ cục bộ có thể được sử dụng để giữ thiết lập, thông tin ảnh và kết quả phân tích. Bộ nhớ đệm đặc trưng giúp sử dụng lại kết quả trích xuất khi ảnh và cấu hình vẫn còn tương thích, từ đó hạn chế những công việc lặp lại.

Tuy nhiên, dữ liệu đệm chỉ có giá trị khi nguồn gốc được quản lý rõ. Một đặc trưng cần được liên hệ với ảnh, phiên bản mô hình, tiền xử lý và dạng đầu ra đã sử dụng. Nếu thay đổi mô hình nhưng tiếp tục dùng đặc trưng cũ như bình thường, kết quả so sánh có thể mất ý nghĩa.

Tính tương thích cũng bị ảnh hưởng khi ảnh được chỉnh sửa hoặc thay thế. Định danh không thay đổi chưa chắc đồng nghĩa nội dung điểm ảnh giữ nguyên. Cần có tiêu chí nhận diện những trường hợp phải tính lại hoặc loại dữ liệu cũ.

Trong phép đo hiệu năng, cần phân biệt chạy chưa có kết quả lưu đệm với chạy đã có dữ liệu tái sử dụng. Hai trường hợp trả lời những câu hỏi khác nhau: khả năng xử lý lần đầu và chi phí khi tiếp tục sử dụng. Việc trộn chúng thành một con số có thể khiến người đọc hiểu sai tốc độ thực tế.

Dữ liệu lưu còn có vòng đời riêng. Khi ảnh nguồn không còn truy cập được, hệ thống cần xác định cách giữ hoặc loại thông tin liên quan. Việc xóa dữ liệu đệm chỉ loại bỏ kết quả tính toán, còn việc xóa ảnh tác động đến dữ liệu người dùng; hai thao tác phải được phân biệt.

Do đó, lưu trữ cục bộ là một phần của tính đúng đắn, không chỉ là biện pháp tăng tốc. Thiết kế cần bảo đảm rằng dữ liệu được tái sử dụng vẫn phản ánh đúng ảnh và phương pháp hiện hành.

### 2.4.12. Đánh giá chất lượng, hiệu năng và giới hạn phương pháp

Đánh giá chất lượng bắt đầu từ dữ liệu tham chiếu. Nhãn cần được xây dựng theo tiêu chí tương đồng đã định nghĩa và độc lập với kết quả của phương pháp cần kiểm tra. Nếu sử dụng chính gợi ý của mô hình làm nhãn đúng, nghiên cứu sẽ không có căn cứ độc lập để phát hiện sai lệch.

Với đánh giá theo cặp, TP là số cặp được phát hiện đúng; FP là số cặp được kết luận tương đồng nhưng không đạt tiêu chí; FN là số cặp đúng bị bỏ sót. Precision và recall được xác định như sau:

\[
Precision=\frac{TP}{TP+FP}
\]

\[
Recall=\frac{TP}{TP+FN}
\]

Precision phản ánh độ tin cậy của những cặp được phát hiện, còn recall phản ánh khả năng tìm được các cặp đúng trong tập tham chiếu. F1-score kết hợp hai đại lượng bằng trung bình điều hòa:

\[
F1=
2\times\frac{Precision\times Recall}
{Precision+Recall}
\]

Ví dụ minh họa, nếu \(TP=90\), \(FP=10\) và \(FN=30\), precision bằng \(0,90\), recall bằng \(0,75\), còn F1 xấp xỉ \(0,818\). Đây chỉ là phép tính giải thích chỉ số, không phải kết quả của đề tài. Các trường hợp mẫu số bằng 0 cần được quy định trước khi tổng hợp kết quả.

Đối với nhóm ảnh, cần thêm cách đánh giá mức độ đồng nhất và khả năng bao phủ. Một ảnh bị đưa nhầm vào nhóm lớn có thể gây khó khăn nhiều hơn một cặp nhầm độc lập. Vì vậy, việc chỉ công bố điểm trung bình có thể che khuất những lỗi quan trọng trong cách người dùng tiếp nhận kết quả.

Dữ liệu đánh giá cũng cần kiểm soát sự mất cân bằng. Trong một tập ảnh lớn, số cặp không liên quan có thể nhiều hơn đáng kể số cặp đúng. Nếu chỉ sử dụng tỷ lệ kết luận đúng trên mọi cặp, một phương pháp gần như luôn trả về “không tương đồng” vẫn có thể đạt giá trị cao nhưng ít hữu ích. Cần lựa chọn chỉ số theo mục tiêu phát hiện và mô tả cách lấy mẫu.

Hiệu năng được đo cùng điều kiện thực nghiệm. Thời gian toàn bộ tác vụ cần được phân biệt với thời gian suy luận; bộ nhớ của toàn ứng dụng cần được phân biệt với kích thước mô hình. Các lần chạy cần ghi nhận quy mô dữ liệu, trạng thái lưu đệm và chế độ thực thi.

Cuối cùng, phân tích lỗi là phần cần thiết của đánh giá. Những trường hợp cùng màu nhưng khác nội dung, ảnh bị cắt mạnh hoặc ảnh có chi tiết quan trọng rất nhỏ cần được xem xét để hiểu giới hạn. Một kết luận có giá trị nghiên cứu cần giải thích được điều kiện áp dụng, thay vì chỉ đưa ra một chỉ số và xem đó là sự bảo đảm cho mọi thư viện ảnh.

## 2.5. Tổng kết chương

Chương 2 đã trình bày các cơ sở lý thuyết và công nghệ phục vụ nghiên cứu phát hiện ảnh tương đồng trên thiết bị di động. Những đặc điểm về tương tác, vòng đời và tài nguyên cho thấy phương pháp xử lý cần được xem xét trong một quy trình ứng dụng hoàn chỉnh. Flutter và Dart cung cấp nền tảng phát triển, nhưng tính đúng đắn vẫn phụ thuộc vào cách tổ chức dữ liệu, trạng thái và các ranh giới xử lý.

Phần lý thuyết ảnh số làm rõ sự khác nhau giữa dữ liệu tệp, điểm ảnh và đặc trưng. Từ đó, các phương pháp đối chiếu chính xác, so sánh cấu trúc, băm cảm nhận và biểu diễn học sâu được đặt trong những phạm vi sử dụng khác nhau. Không có căn cứ để xem một điểm tương đồng như xác suất ảnh dư thừa hoặc dùng chất lượng của một nhóm phương pháp để thay thế đánh giá trên dữ liệu mục tiêu.

Những nội dung về mô hình, triển khai suy luận, lưu đệm và đánh giá tạo cơ sở để lựa chọn giải pháp có thể kiểm chứng. Trên nền tảng này, chương tiếp theo sẽ phân tích yêu cầu và trình bày phương án thiết kế, trong đó các lựa chọn được giải thích theo phạm vi nghiên cứu và điều kiện thực hiện của đề tài.