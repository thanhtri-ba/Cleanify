CHƯƠNG 5: KIỂM THỬ VÀ ĐÁNH GIÁ HỆ THỐNG

Chương này giải thích cách sử dụng và kiểm tra Cleanify, từ lần mở ứng dụng đầu tiên đến khi xem lại các nhóm ảnh, bảo vệ ảnh cần giữ và chuẩn bị dọn. Người đọc không cần biết mã nguồn để làm theo phần hướng dẫn. Đối với những lỗi không nhìn thấy trên giao diện, chương mô tả dữ liệu thử và cách đối chiếu để người thực hiện hiểu vì sao cần kiểm tra ở bên trong hệ thống.

Bằng chứng giao diện hiện có là 40 ảnh do người dùng cung cấp. Các ảnh giúp xác định màn hình, điều khiển và một số trạng thái quan sát được; chưa thay thế biên bản chạy có dữ liệu đầu vào, thao tác và kết quả đầu ra liên tục. Vì vậy chương trình bày riêng kết quả mong đợi, điều thực sự thấy trong ảnh và bằng chứng còn phải thu. Không tự gán trạng thái đạt cho các ca chưa được thực hiện đầy đủ.

5.1. Tổng quan ứng dụng và cách đọc chương

5.1.1. Cleanify giải quyết vấn đề gì

Thư viện cá nhân có thể chứa nhiều lần chụp cùng cảnh, bản tải lại hoặc ảnh chụp màn hình đã lưu từ trước. Việc nhìn từng ảnh để tìm các mục cần xem lại mất thời gian. Cleanify đọc những ảnh được cấp quyền, phân tích nội dung trên thiết bị và gợi ý nhóm để người dùng so sánh. Mục tiêu của chức năng này là hỗ trợ xem xét thư viện; quyết định giữ hay dọn vẫn phải dựa vào nội dung và nhu cầu của người dùng.

Luồng chính gồm năm công đoạn: cấp quyền, quét ảnh, xem nhóm, chọn ảnh cần giữ hoặc bảo vệ, sau đó mới yêu cầu dọn. Quét và gom nhóm tự thân không phải thao tác xóa. Các công cụ Video lớn và Ảnh màn hình là những cách xem một loại nội dung trong phạm vi được phép đọc; ảnh có mặt trong các danh sách đó không mặc nhiên là ảnh không cần thiết.

5.1.2. Các khái niệm dùng trong hướng dẫn và test case

| Khái niệm | Cách hiểu trong Cleanify |

| Ca kiểm thử (test case) | Một tình huống có dữ liệu ban đầu, các bước thao tác và điều kiện để kết luận. Tiền điều kiện là những gì phải chuẩn bị trước; kết quả mong đợi là điều đúng cần xảy ra. |

| Fixture | Bộ dữ liệu thử đã chuẩn bị trước, có ID và đáp án kiểm tra. Fixture có thể là ảnh mẫu hoặc dữ liệu giả ở một lớp của chương trình. |

| API giả | Thành phần thử thay cho lời gọi tới hệ điều hành. Nó ghi yêu cầu và trả phản hồi do người kiểm thử đặt, chẳng hạn chỉ xác nhận xóa B; không xóa ảnh thật. |

| Vector và tensor | Vector là dãy số đặc trưng của ảnh; tensor là mảng số đưa vào mô hình. Kích thước 168 × 168 và 384 chiều là điều kiện dữ liệu cần kiểm, không là bằng chứng độ chính xác. |

| Quét lạnh và quét có cache | Quét lạnh chưa dùng đặc trưng đã lưu; quét có cache có thể tái sử dụng dữ liệu hợp lệ. Hai điều kiện cần được ghi rõ khi đo tốc độ. |

| Phạm vi quyền | Tập ảnh/video mà hệ điều hành cho phép ứng dụng truy cập. Với quyền giới hạn, một phần thư viện còn lại có thể không nhìn thấy từ ứng dụng. |

| Phiên quét | Một lần lấy đầu vào, phân tích và tạo kết quả. Cần biết ảnh, cấu hình và lỗi của chính phiên đó trước khi so với phiên khác. |

| Nhóm ảnh gần giống | Các ảnh được thuật toán gợi ý so sánh. Nhóm có thể chứa khác biệt quan trọng, vì vậy không tự suy mọi thành viên thay thế được nhau. |

| Ảnh giữ lại | Ảnh được giữ làm tham chiếu trong nhóm. Vai trò giữ khác trạng thái đang xem lớn trên màn hình. |

| Ảnh được bảo vệ | Ảnh người dùng muốn loại khỏi thao tác dọn. Cần kiểm chính sách tại mọi đường dọn, kể cả công cụ và dịch vụ. |

| Bản thừa / bản trùng trên giao diện | Nhãn của ứng dụng cho các mục được gợi ý xem xét. Khi đánh giá, phải đối chiếu tập ID thực tế; nhãn không tự chứng minh trùng từng byte. |

| Đặc trưng và độ tương đồng | Đặc trưng là dãy số biểu diễn nội dung ảnh. Chỉ số như 0,90 dùng để so sánh theo thuật toán; không phải xác suất 90% hai tệp là một. |

| Cache và snapshot | Cache là dữ liệu tính sẵn để dùng lại; snapshot là dữ liệu lưu của phiên/kết quả. Cả hai có thể cũ khi ảnh hoặc quyền truy cập thay đổi. |

| Manifest / ID ảnh | Manifest là danh sách ảnh thử cùng định danh, thuộc tính và nhãn chuẩn. ID giúp đối chiếu đúng ảnh qua nhiều màn, ngay cả khi hình thu nhỏ rất giống nhau. |

5.1.3. Vì sao kiểm thử cần đi qua nhiều lớp

Giao diện cho biết người dùng có nhìn thấy và thao tác được hay không. Dịch vụ quét quyết định đầu vào, liên kết ID với đặc trưng và cập nhật kết quả. Hệ điều hành mới là nơi quyết định quyền truy cập và xác nhận ảnh nào được xóa. Một màn hình đổi nhãn thành công chưa đủ chứng minh cả ba lớp đã xử lý đúng.

Ví dụ, người dùng yêu cầu dọn hai ảnh B và C nhưng hệ điều hành chỉ xác nhận B. Ứng dụng phải giữ C trong danh sách, dù yêu cầu ban đầu có cả hai ảnh. Do đó ca xóa một phần cần dữ liệu giả ở ranh giới hệ điều hành để tạo phản hồi [B] một cách kiểm soát; ảnh chụp nút Xóa không thể thay phép kiểm này.

Chương đi từ tổng quan và chuẩn bị ở mục 5.1–5.2, hướng dẫn sử dụng ở 5.3, tới 50 ca có hình tại 5.4. Mục 5.5 giải thích cách đo chất lượng nhóm; 5.6 mô tả hiệu năng và ổn định; 5.7 tổng hợp bằng chứng, hạn chế và việc cần kiểm tiếp. Những mục này liên kết với nhau để người đọc biết cách tạo kết quả, cách kiểm kết quả và giới hạn của kết luận.

5.2. Chuẩn bị kiểm thử và quy ước bằng chứng

5.2.1. Môi trường phải ghi nhận trước mỗi lần chạy

Các ảnh có giao diện quyền của iOS, nhưng chưa có bản ghi xác nhận model máy, phiên bản hệ điều hành hoặc mã bản dựng tương ứng. Không suy thông số thiết bị từ kích thước ảnh 828 × 1792. Người thực hiện điền các trường dưới đây khi chạy trên thiết bị; các giá trị chưa thu được giữ ở trạng thái chưa xác nhận thay vì điền thông số dự đoán.

| Thông tin | Cách ghi và mục đích đối chiếu |

| Thiết bị và hệ điều hành | Tên model, phiên bản OS, dung lượng khả dụng; giúp xác định lỗi chỉ xuất hiện trên một cấu hình. |

| Ứng dụng | Phiên bản, mã bản dựng và commit hoặc mô tả working tree; nhãn 0.1.0 trong ảnh chưa đủ định danh mọi bản dựng. |

| Chế độ chạy | Debug/profile/release theo bản thử thực tế. Không so thời gian hai chế độ như cùng một điều kiện. |

| Quyền thư viện | Chưa hỏi / từ chối / giới hạn / đầy đủ; kèm manifest ID được phép và thời điểm thay quyền. |

| Dữ liệu và cache | Tên bộ thử, số ID thực đọc được, ảnh cloud/local, trạng thái cache trước khi quét, cấu hình model và gom nhóm. |

| Điều kiện thao tác | Cỡ chữ, theme, mạng, nguồn điện và nhiệt nếu thu được; ghi các gián đoạn như khóa màn hình hoặc chuyển nền. |

| Tệp bằng chứng | Mã lần chạy, ảnh/video trước–sau, log đã loại dữ liệu riêng tư, tệp báo cáo và phản hồi API giả nếu có. |

5.2.2. Phân loại bộ 40 ảnh hiện có

A01–A29 thể hiện bộ giao diện và dữ liệu đã chụp trước; A32–A40 bổ sung các trạng thái quyền và công cụ mới. A30 lặp nội dung A28; A31 lặp nội dung A29. Hai ảnh lặp được giữ để truy nguồn nhưng không tính là hai lần kiểm thử độc lập. Những ảnh cũ của Video lớn và Ảnh màn hình được đặt cạnh ảnh mới để người đọc thấy thay đổi giao diện, không dùng ảnh cũ làm kết luận hiện trạng toàn bộ chức năng.

| Nhóm ảnh | Thông tin quan sát được | Giới hạn suy luận |

| A01–A07 | Chuyển cảnh, ba trang giới thiệu, trang chủ và hộp quyền lần đầu. | Ảnh rời không chứng minh mọi nút đã được bấm hoặc lần mở sau bỏ giới thiệu đúng. |

| A08–A11 | Tiến trình có mẫu số 494; số ảnh đã xử lý và nhóm đang tìm thấy. | Không biết đủ mốc thời gian, số lỗi hoặc kết quả cuối của cùng phiên. |

| A12–A24 | Thiếu quyền, thư viện 499 ảnh, lựa chọn dọn, nhóm, bảo vệ, mức gom và theme. | Không ghép chênh lệch 235/188 thành tác động riêng của đổi ngưỡng; các ảnh có thể khác phiên/cấu hình. |

| A25–A31 | Menu công cụ, trạng thái cũ, nhóm ảnh và Bộ nhớ. | A30/A31 là ảnh lặp; nút CSV hoặc dọn chưa chứng minh đã tạo tệp hay xóa ảnh. |

| A32–A36 | Nút cấp quyền, mở cài đặt, quyền giới hạn/đầy đủ và bộ chọn ảnh. | Số 517/518 ảnh, 1 video thuộc màn hệ thống; không phải số app đã phân tích. |

| A37–A40 | Phạm vi giới hạn, 9 ảnh, công cụ video 0 mục, ảnh màn hình 9 mục và nhãn giữ/bảo vệ. | Kết quả chỉ áp dụng phần được phép. Chưa có ground truth hoặc tệp ID để đánh giá độ chính xác. |

Trong hình minh họa của chương, ảnh chụp được giữ nguyên màn hình, đặt trong khung thiết bị và thêm khung đỏ tại vùng cần quan sát. Các khung đỏ có đường dẫn đến thẻ chú thích có số bên ngoài ảnh. Mỗi thẻ giải thích công dụng và cơ chế; các hình nhiều màn hình được tách thành từng phần mang mã A để đọc rõ. A01–A02 là chuyển cảnh, không có nút để chạm. Các sơ đồ dữ liệu mô phỏng tình huống, tập ID hoặc luồng xử lý cần kiểm; chúng không phải ảnh ứng dụng hay bằng chứng một lần chạy đã thành công.

5.2.3. Dữ liệu thử có thể tái lập

Để thực hiện lại ca kiểm thử, cần một bộ ảnh thử được phép sử dụng, có thể phục hồi và không lẫn ảnh cá nhân. Mỗi mục trong manifest ghi ID, tên, loại ảnh/video, dung lượng, kích thước, thời gian và nhãn quan hệ mong đợi. Khi thử quyền giới hạn, manifest bổ sung cột được phép đọc ở từng lần chạy. Nếu OS tạo ID mới sau chỉnh sửa, phải ghi thay đổi đó trước khi so cache.

Các số 20, 50, 100, 500, 2.000 hoặc 2.001 trong tiền điều kiện của ca là kích thước bộ thử được đề xuất để kiểm một tình huống cụ thể. Chưa có biên bản xác nhận đã chạy các tập này; không thay bằng tổng 494, 499 hay 9 chỉ để làm khớp ảnh minh họa. Ảnh chụp hiện có giúp tìm điều khiển; fixture quyết định đầu vào và đáp án của lần kiểm thực tế.

Các trường hợp cần phản hồi khó tạo bằng tay, như một ảnh trong lô không đọc được hoặc hệ điều hành chỉ xóa một phần, dùng thành phần giả trả dữ liệu đã quy định. Ví dụ nhóm A/B/C có A giữ, B bảo vệ và C bình thường; API giả ghi lại tập ID mà ứng dụng muốn xóa. Cách này kiểm được logic mà không xóa ảnh thật. Kiểm trên ảnh thật chỉ thực hiện khi đã được phép với bộ thử cụ thể.

5.2.4. Cách xác định đạt, không đạt và chưa đủ bằng chứng

Một ca chỉ được đánh giá đạt khi tiền điều kiện được đáp ứng, tất cả bước được thực hiện và kết quả thực tế thỏa các điểm kiểm tra. Không đạt nghĩa là đã tái lập trong điều kiện hợp lệ nhưng có chênh lệch với yêu cầu. Chưa đủ bằng chứng dùng khi chỉ có ảnh một trạng thái, thiếu manifest/log hoặc chưa thực hiện một nhánh. Không áp dụng chỉ dùng khi bản dựng/nền tảng thực sự không hỗ trợ tình huống và phải ghi lý do.

Kết quả từng nhánh cần ghi riêng. Ví dụ, hộp quyền có Đồng ý và Hủy thì ảnh hộp thoại chỉ chứng minh hai lựa chọn tồn tại; không có nghĩa cả hai nhánh đã đạt. Tương tự, nút xóa bị vô hiệu hóa khi chưa chọn là một trạng thái cần có, nhưng chưa chứng minh việc bảo vệ hoặc xóa một phần sau khi chọn.

| Trường biên bản | Nội dung cần ghi |

| Mã ca / mã lần chạy | Giữ mã TC ổn định; gán mã riêng cho mỗi lần chạy và biến thể. |

| Tiền điều kiện thực tế | Máy, build, fixture, quyền, cache và cấu hình của chính lần chạy. |

| Kết quả từng bước | Mốc trước–sau, ID thực nhận, thông báo, ảnh/video hoặc log đi kèm. |

| Chênh lệch | Bước nào khác mong đợi, thao tác tái hiện và ảnh hưởng đến dữ liệu. |

| Kết luận | Đạt / không đạt / chưa đủ bằng chứng / không áp dụng, kèm lý do và tệp chứng minh. |

| Dọn môi trường thử | Đóng phiên, trả quyền/cấu hình về baseline, giữ ảnh nguồn; chỉ xóa tệp thử đã được phép. |

5.3. Hướng dẫn sử dụng theo luồng công việc

5.3.1. Mở ứng dụng và đọc giới thiệu

Khi mở lần đầu, chờ các hình chuyển cảnh. Ba trang giới thiệu lần lượt giải thích việc giữ kỷ niệm, tìm ảnh gần giống và quyền chủ động chọn giữ của người dùng. Chọn Tiếp tục để đi tới trang sau, Quay lại để xem lại; Bỏ qua dành cho trường hợp muốn đi thẳng vào ứng dụng. Ở trang cuối chọn Bắt đầu. Các điều khiển được minh họa trong ca TC-INTRO-01.

Trang chủ có tên Cleanify, thống kê và nút Quét ảnh. Việc thấy trang chủ chưa đồng nghĩa có dữ liệu đã phân tích. Nếu các chỉ số bằng 0, đọc trạng thái và quyền truy cập trước khi kết luận thư viện thiết bị rỗng.

5.3.2. Cho phép đọc ảnh và hiểu phạm vi quyền

Từ trang chủ chọn Quét ảnh hoặc Cấp quyền theo giao diện đang dùng. Nếu hộp hệ điều hành xuất hiện, chọn phạm vi phù hợp: chỉ một số ảnh hoặc toàn bộ thư viện; Từ chối giữ quyền không đọc ảnh. Khi đã từ chối, có thể dùng Mở Cài đặt để thay đổi quyền rồi quay lại. Mỗi lần quay lại cần quan sát thông báo mới, không dựa vào trạng thái của lần trước.

Với quyền giới hạn, dùng Quản lý ảnh được chọn hoặc Sửa các ảnh được chọn để thêm/bỏ phạm vi; dấu tích trong bộ chọn dùng xác nhận, dấu X dùng đóng. Giữ lựa chọn hiện tại không mở rộng quyền. Hình trong TC-PERM-01, TC-PERM-02, TC-PERM-04 và TC-PERM-05 chỉ rõ các vị trí này.

5.3.3. Bắt đầu quét và đọc tiến trình

Sau khi có quyền hợp lệ, chọn Quét ảnh. Theo dõi số ảnh đã xử lý trên tổng đầu vào, phần trăm và các công đoạn Đọc thư viện, Tính đặc trưng, Gom nhóm. Danh sách nhóm có thể xuất hiện trước khi phiên kết thúc; đó là kết quả đang hình thành. Không coi số nhóm ở một ảnh giữa phiên là kết quả cuối.

Nút Tạm dừng yêu cầu dừng theo ranh giới xử lý được hỗ trợ; khi nút đổi thành Tiếp tục, chọn nút đó để chạy tiếp. Hủy kết thúc phiên đang chạy, khác thao tác xóa ảnh. Giữ app mở theo hướng dẫn giao diện; nếu có gián đoạn, kiểm lại trạng thái trước khi quét mới. Hình TC-SCAN-04 minh họa bộ đếm và vị trí nút, còn TC-SCAN-05 quy định cách kiểm hủy.

5.3.4. Xem thư viện và hiểu số lượng

Mở tab Thư viện sau khi có kết quả. Đọc tổng ảnh và chỉ số bản trùng theo đúng nhãn, đồng thời kiểm thông báo quyền giới hạn nếu có. Nút Quét lại tạo lần phân tích mới theo dữ liệu/cấu hình hiện tại; không dùng để xác nhận ảnh đã bị xóa. Chọn bản thừa chỉ tạo lựa chọn xem xét dọn, chưa xóa nội dung nguồn.

Khi danh sách chuyển sang các nhóm đã chọn, đọc lại từng thẻ và tổng trên nút xóa. Dùng Bỏ chọn nếu chưa muốn dọn. Đối với ảnh đang phân tích dở, các bộ đếm có thể chưa là tổng cuối nên cần đợi kết thúc trước khi đối chiếu. TC-LIB-01 minh họa hai trạng thái thư viện và lựa chọn.

5.3.5. Mở nhóm và quyết định ảnh cần giữ

Tại thẻ nhóm chọn Xem ảnh trùng, sau đó chạm từng ảnh thu nhỏ để xem ảnh lớn và thông tin. So nội dung trước, rồi dùng dung lượng, kích thước và thời gian như dữ kiện bổ sung. Điểm 0,90 hay 0,69 chỉ là độ tương đồng đang hiển thị; ảnh khác số liệu hoặc khác khoảnh khắc vẫn có thể cần giữ riêng.

Phân biệt ảnh đang xem, ảnh giữ lại của nhóm và ảnh được bảo vệ. Nếu cần giữ nhiều ảnh, sử dụng bảo vệ phù hợp thay vì mặc định một nhóm chỉ có một ảnh giá trị. Trong A15/A16 có vùng điều hướng che một phần nút phía dưới; khi thao tác cần bảo đảm nút mục tiêu nhìn thấy và bấm được. TC-LIB-02 và TC-DELETE-01 chỉ rõ điều phải kiểm.

5.3.6. Tìm ảnh, lọc danh sách và đổi mức gom

Mở nút tùy chọn ở Thư viện để tìm theo tên. Chọn Tất cả, Ảnh trùng hoặc Đã bảo vệ theo nhu cầu; sau đó chọn thứ tự Tên ảnh A–Z, Dung lượng lớn nhất hoặc Mới nhập trước. Nếu không thấy ảnh, kiểm cả từ khóa và bộ lọc rồi mới kết luận ảnh đã mất.

Trong Cài đặt, các mức Rộng/Vừa/Chặt điều chỉnh cách gom theo cấu hình ứng dụng. A17/A18 minh họa Vừa 0,80 và Chặt 0,90; cần chờ kết quả ổn định sau thay đổi. Muốn so hai mức phải dùng cùng đầu vào, quyền và model. Ca TC-LIB-03 kiểm cách xem; TC-GROUP-03 kiểm kết quả của cấu hình cuối.

5.3.7. Bảo vệ ảnh và chuẩn bị yêu cầu dọn

Chọn Bảo vệ trên ảnh cần giữ, kiểm nhãn Được bảo vệ và nút Đã bảo vệ. Trước khi dọn, kiểm lại ảnh giữ, ảnh bảo vệ, các mục đang chọn và số lượng trên nút. Không dùng việc ảnh giống nhau trên thumbnail làm căn cứ duy nhất, nhất là giấy tờ, giao dịch và ảnh khác biểu cảm.

Khi yêu cầu dọn, xử lý xác nhận của ứng dụng/hệ điều hành theo bản dựng đang thử. Hủy phải giữ nguyên dữ liệu. Sau xác nhận, chỉ các ID hệ điều hành báo đã xóa mới được loại khỏi kết quả. Bộ 40 ảnh chưa ghi lại bước xác nhận và kết quả cuối; ca TC-DELETE-02 đến TC-DELETE-06 mô tả cách kiểm bằng nguồn giả trước khi thử ảnh thật.

5.3.8. Sử dụng Video lớn và Ảnh màn hình

Mở nút cộng trên thanh điều hướng, chọn công cụ mong muốn. Video lớn cần được đọc trong phạm vi quyền đã cấp; 0 mục có thể chỉ vì chưa cho phép video nào. Dùng Quản lý mục được chọn để điều chỉnh quyền rồi làm mới. Chỉ kiểm xem trước khi có video thực trong tập thử.

Ảnh màn hình là danh sách để xem lại, không là danh sách bắt buộc xóa. Chọn Xem để đọc ảnh, Chọn để tạo lựa chọn dọn và Bảo vệ để giữ ảnh. Khi chưa chọn, nút dọn phải vô hiệu hóa. TC-TOOL-01 đặt cạnh giao diện video cũ/mới; TC-TOOL-02 minh họa danh sách 9 mục và các nút của màn mới.

5.3.9. Đọc Bộ nhớ và xuất báo cáo

Mở tab Bộ nhớ, đọc rõ từng đơn vị GB/MB và ý nghĩa Đã dùng, Dọn được, Trống. Phần có thể dọn là ước tính dựa vào dữ liệu ứng dụng đang có; không phải dung lượng đã giải phóng. Màn hình còn có thể ghép thông tin thiết bị và thông tin nhóm ảnh, nên khi kiểm cần truy nguyên từng con số, tránh cộng trừ các đại lượng khác phạm vi.

Chọn Xuất báo cáo CSV khi có nhóm, lưu hoặc chia sẻ theo hộp hệ điều hành rồi mở tệp để kiểm. Chỉ khi có tệp thật và số liệu đối chiếu được mới kết luận xuất thành công. Hủy chia sẻ hoặc thấy nút CSV không đủ kết luận đã lưu. Các bước và cột cần kiểm được nêu trong TC-REPORT-01.

5.3.10. Đổi giao diện, xem lại cấu hình và thoát an toàn

Trong Cài đặt có thể chọn chế độ màu, xem lại giới thiệu và đọc thông tin ứng dụng theo bản dựng. Sau khi đổi sáng/tối, quay lại thư viện để bảo đảm trạng thái chọn và bảo vệ vẫn đọc được. Nếu tăng cỡ chữ hệ thống, kiểm cả màn chi tiết và các hộp xác nhận để tránh nút bị che.

Kết thúc lần thử bằng cách ghi kết quả, hủy phiên đang chạy nếu cần và đóng các hộp thoại. Giữ nguyên ảnh nguồn và bằng chứng; không xóa dữ liệu cá nhân để “làm sạch” thử nghiệm. Công tắc Quét tự động chỉ cho biết cấu hình đang hiển thị, còn khả năng chạy lịch cần phép kiểm riêng trong TC-SET-01.

5.4. Các ca kiểm thử chi tiết có hình minh họa

Mỗi ca gồm bối cảnh để hiểu rủi ro, tiền điều kiện để tái lập, bảng thao tác và dấu hiệu kiểm tra, kết quả mong đợi, hình ngay trong ca, nhận xét thực tế và bằng chứng cần bổ sung. Mã 41 ca kỹ thuật đã có được giữ nguyên ý nghĩa; chương bổ sung chín ca cho giới thiệu, nhánh quyền, thư viện, cài đặt và công cụ. Mã TC-MC ở bản trước được hợp nhất theo chức năng trong cấu trúc mới để tránh hai bộ test case lặp nội dung.

Những ca có ảnh giao diện không mặc nhiên là đã thực thi đủ. Những ca có sơ đồ sử dụng dữ liệu A/B/C hoặc con số giả lập để thể hiện đáp án cần kiểm; sơ đồ không được đọc như log kết quả. Người thực hiện dùng mã ca để gắn ảnh trước/sau, log và tệp đầu ra vào biên bản riêng.

| Mã ca | Nội dung | Hình trong ca |

| TC-INTRO-01 | Khởi động và giới thiệu | 5.1, 5.2, 5.3 |

| TC-PERM-01 | Người dùng từ chối quyền trong lần sử dụng đầu | 5.4 |

| TC-PERM-02 | Quét tập ảnh được cấp quyền giới hạn | 5.5, 5.6 |

| TC-PERM-03 | Thu hồi quyền sau khi đã có kết quả | 5.7 |

| TC-PERM-04 | Cấp quyền lại sau khi từ chối | 5.8 |

| TC-PERM-05 | Chọn thêm ảnh, giữ phạm vi cũ và yêu cầu quyền đầy đủ | 5.9, 5.10 |

| TC-SCAN-01 | Thư viện rỗng và thư viện chỉ có một ảnh | 5.11 |

| TC-SCAN-02 | Thư viện đúng giới hạn và vượt giới hạn | 5.12 |

| TC-SCAN-03 | Một ảnh không đọc được giữa lô ảnh hợp lệ | 5.13 |

| TC-SCAN-04 | Tạm dừng để xem ứng dụng khác rồi tiếp tục | 5.14, 5.15 |

| TC-SCAN-05 | Hủy khi đang tạm dừng và bắt đầu lại | 5.16 |

| TC-SCAN-06 | Nhấn bắt đầu nhiều lần liên tiếp | 5.17 |

| TC-SCAN-07 | Có ảnh mới xuất hiện trong lúc đang quét | 5.18 |

| TC-LIB-01 | Đọc thư viện, chọn bản thừa và bỏ chọn | 5.19, 5.20 |

| TC-LIB-02 | Mở nhóm và đọc thông tin so sánh | 5.21, 5.22 |

| TC-LIB-03 | Tìm kiếm, lọc và sắp xếp thư viện | 5.23 |

| TC-FEAT-01 | Ảnh ngang, dọc, rất nhỏ và có hướng xoay | 5.24 |

| TC-FEAT-02 | Không thể khởi tạo mô hình | 5.25 |

| TC-FEAT-03 | Ảnh chỉ nằm trên đám mây và mất mạng | 5.26 |

| TC-GROUP-01 | Chuỗi ảnh liên quan nhưng hai đầu khác nhau | 5.27 |

| TC-GROUP-02 | Ảnh giao dịch giống bố cục nhưng khác số tiền | 5.28 |

| TC-GROUP-03 | Đổi mức gom nhóm nhiều lần liên tiếp | 5.29 |

| TC-GROUP-04 | Loạt ảnh chân dung khác biểu cảm | 5.30 |

| TC-GROUP-05 | Cùng địa điểm nhưng chụp ở hai dịp khác nhau | 5.31 |

| TC-GROUP-06 | Ảnh xoay và cắt xén so với ảnh gốc | 5.32 |

| TC-EXACT-01 | Quan hệ trùng tuyệt đối đi qua các lớp dữ liệu | 5.33 |

| TC-DELETE-01 | Ảnh được bảo vệ đi qua mọi đường dọn | 5.34 |

| TC-DELETE-02 | Hệ điều hành chỉ xóa một trong hai ảnh | 5.35 |

| TC-DELETE-03 | Hủy xác nhận hoặc hệ điều hành không xóa ảnh nào | 5.36 |

| TC-DELETE-04 | Giữ ảnh yêu thích theo tùy chọn | 5.37 |

| TC-DELETE-05 | Lỗi API và thử lại sau thất bại | 5.38 |

| TC-DELETE-06 | Nhấn xác nhận dọn hai lần | 5.39 |

| TC-TOOL-01 | Video lớn và trạng thái không có video trong phạm vi quyền | 5.40, 5.41 |

| TC-TOOL-02 | Ảnh màn hình: xem, chọn, bảo vệ và làm mới | 5.42, 5.43 |

| TC-REPORT-01 | Đọc dung lượng và xuất báo cáo CSV | 5.44 |

| TC-SET-01 | Thông tin ứng dụng và tùy chọn bảo vệ, quét tự động | 5.45 |

| TC-RESTORE-01 | Dọn ngay sau khi mở lại phiên đã lưu | 5.46 |

| TC-RESTORE-02 | Tệp phiên bị ghi dang dở hoặc sai định dạng | 5.47 |

| TC-CACHE-01 | Chỉnh sửa ảnh nhưng định danh không đổi | 5.48 |

| TC-CACHE-02 | Cache sai phiên bản hoặc sai cấu trúc | 5.49 |

| TC-CACHE-03 | Quét lại thư viện không thay đổi | 5.50 |

| TC-ALBUM-01 | Thêm ảnh vào album qua nhiều lần | 5.51 |

| TC-ALBUM-02 | Ảnh trong album đã bị xóa bên ngoài | 5.52 |

| TC-ALBUM-03 | Tên album có dấu và trùng tên | 5.53 |

| TC-UI-01 | Màn hình nhỏ, chữ lớn và chế độ tối | 5.54 |

| TC-UI-02 | Chuyển tab trong lúc quét | 5.55 |

| TC-UI-03 | Không có nhóm và không phân tích được ảnh | 5.56 |

| TC-LIFE-01 | Chuyển nền, khóa máy và bị kết thúc tiến trình | 5.57 |

| TC-DATA-01 | Nguồn thay đổi sau khi lưu phiên | 5.58 |

| TC-PERF-01 | Quét lạnh, quét có cache và tương tác khi tải lớn | 5.59 |

5.4.1. Giới thiệu và quyền truy cập

Nhóm đầu kiểm điểm bắt đầu của người dùng. Quyền do hệ điều hành quyết định, nên cần ghi phạm vi thật trước/sau từng nhánh; trạng thái giao diện hoặc kết quả lưu cũ không thay thế phép đọc quyền hiện tại.

TC-INTRO-01 — Khởi động và giới thiệu

Bối cảnh và mục đích. Người dùng lần đầu chưa biết Cleanify có thể làm gì và cần đi từ màn chào vào trang chủ.

Chuẩn bị. Bản thử có thể đưa về trạng thái chưa hoàn tất giới thiệu; không cần thay đổi thư viện ảnh.

Cách thực hiện: Thiết bị thử; dùng dữ liệu giả ở ranh giới dọn. Mức ưu tiên đề xuất: vừa.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Mở Cleanify, chờ các khung hình chuyển cảnh kết thúc. | Không coi hình chuyển cảnh là nút bấm. |

| 2. Ở trang giới thiệu thứ nhất chọn Tiếp tục; ở trang thứ hai thử Quay lại rồi Tiếp tục. | Đọc đúng nội dung từng trang và thứ tự chấm chỉ trang. |

| 3. Trong lần chạy riêng, chọn Bỏ qua; ở lần khác đi hết ba trang và chọn Bắt đầu. | Mỗi nhánh kết thúc ở trang chủ; không làm mất dữ liệu. |

| 4. Đóng mở lại rồi dùng Xem lại giới thiệu trong Cài đặt nếu cần kiểm nhánh xem lại. | Ghi riêng hành vi lần mở sau và nhánh xem lại. |

Kết quả mong đợi. Chuyển trang đúng thứ tự, không mở chồng nhiều màn. Cả Bỏ qua và Bắt đầu đều dẫn đến trang chủ hợp lệ; xem lại giới thiệu không xóa kết quả quét hoặc ảnh nguồn.

Hình 5.1. Đối chiếu A01, A02 cho TC-INTRO-01.

![Hình 5.1 — A01](../../assets/chapter-5/callouts-v4/png/A01.png)

![Hình 5.1 — A02](../../assets/chapter-5/callouts-v4/png/A02.png)

Hình 5.2. Đối chiếu A03, A04 cho TC-INTRO-01.

![Hình 5.2 — A03](../../assets/chapter-5/callouts-v4/png/A03.png)

![Hình 5.2 — A04](../../assets/chapter-5/callouts-v4/png/A04.png)

Hình 5.3. Đối chiếu A05, A06 cho TC-INTRO-01.

![Hình 5.3 — A05](../../assets/chapter-5/callouts-v4/png/A05.png)

![Hình 5.3 — A06](../../assets/chapter-5/callouts-v4/png/A06.png)

Đọc hình và nhận xét thực tế. A01–A02 là khung chuyển cảnh, không có điều khiển để chạm. A03–A05 có ba trang giới thiệu với Tiếp tục, Quay lại, Bỏ qua và Bắt đầu theo từng trang; A06 là trang chủ. Các ảnh rời chưa xác nhận đường Bỏ qua hoặc hành vi ở lần mở sau.

Bằng chứng cần thu để kết luận. Ảnh trước/sau, tập ID hoặc tệp kết quả của từng nhánh; ghi riêng điều kiện và kết quả quan sát.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

TC-PERM-01 — Người dùng từ chối quyền trong lần sử dụng đầu

Bối cảnh và mục đích. Người dùng muốn xem thử ứng dụng nhưng chưa đồng ý cho truy cập ảnh. Đây là tình huống bình thường và không được làm ứng dụng rơi vào vòng chờ.

Chuẩn bị. Cài mới hoặc đặt lại quyền; thư viện thử có 20 ảnh; chưa có phiên quét cũ.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Mở Cleanify và chọn bắt đầu quét. | Ghi trạng thái quyền trước khi xin; chỉ một yêu cầu quyền được mở. |

| 2. Từ chối trong hộp thoại quyền của hệ điều hành. | Hệ điều hành trả từ chối; không có kết quả quét mới giả. |

| 3. Quan sát màn hình rồi nhấn bắt đầu thêm một lần. | Trạng thái chờ kết thúc; lần bấm sau có phản hồi phù hợp. |

| 4. Mở hướng dẫn cài đặt quyền, quay lại ứng dụng nhưng chưa cấp quyền. | Quyền vẫn bị từ chối; ứng dụng không dùng dữ liệu cũ như quyền mới. |

Kết quả mong đợi. Có thông báo phù hợp; không crash hoặc báo quét thành công; không tạo nhóm giả. Mỗi lần thao tác phải kết thúc trạng thái chờ hợp lý và không phát sinh phiên phân tích ngoài phạm vi được phép.

Hình 5.4. Đối chiếu A07, A12 cho TC-PERM-01.

![Hình 5.4 — A07](../../assets/chapter-5/callouts-v4/png/A07.png)

![Hình 5.4 — A12](../../assets/chapter-5/callouts-v4/png/A12.png)

Đọc hình và nhận xét thực tế. A07 hiển thị ba lựa chọn quyền, trong đó có Từ chối. A12 cho thấy lời nhắc cấp quyền trong Cài đặt. Chưa có video nối hai trạng thái hoặc log để khẳng định đã chặn suy luận sau từ chối.

Bằng chứng cần thu để kết luận. Ảnh chụp trạng thái quyền và lỗi; trạng thái pha quét; nhật ký xác nhận không đi vào suy luận khi không có quyền.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

TC-PERM-02 — Quét tập ảnh được cấp quyền giới hạn

Bối cảnh và mục đích. Người dùng chỉ cho phép truy cập một số ảnh riêng lẻ và sau đó thay đổi lựa chọn trong cài đặt hệ thống.

Chuẩn bị. Thiết bị có hỗ trợ quyền giới hạn; thư viện thử 50 ảnh; lần đầu chỉ chọn 8 ảnh và ghi rõ ID được phép.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Cấp quyền giới hạn cho 8 ảnh và bắt đầu quét. | Tập ID đầu vào đúng 8 mục được phép, không phải 50 mục. |

| 2. Đối chiếu số lượng và các ảnh xuất hiện trong kết quả. | Mỗi ID kết quả nằm trong tập quyền, không chỉ tổng số bằng 8. |

| 3. Mở cài đặt hệ thống, thêm 3 ảnh vào tập cho phép. | Lưu danh sách trước/sau để biết chính xác 3 ID được thêm. |

| 4. Quay lại, thực hiện quét mới và đối chiếu với tập 11 ảnh. | Phiên mới xét đúng 11 ID thực được phép; ghi rõ mọi ảnh lỗi. |

Kết quả mong đợi. Kết quả chỉ có ý nghĩa với tập được cấp quyền; không nói đã quét toàn bộ 50 ảnh. Phiên mới nhận đúng phạm vi mới; không xuất hiện ảnh ngoài quyền. Nếu hệ điều hành trả dữ liệu khác dự kiến, ghi lại tập ID thực thay vì chỉ so số lượng.

Hình 5.5. Đối chiếu A35, A37 cho TC-PERM-02.

![Hình 5.5 — A35](../../assets/chapter-5/callouts-v4/png/A35.png)

![Hình 5.5 — A37](../../assets/chapter-5/callouts-v4/png/A37.png)

Hình 5.6. Đối chiếu A40 cho TC-PERM-02.

![Hình 5.6](../../assets/chapter-5/callouts-v4/png/A40.png)

Đọc hình và nhận xét thực tế. A35 có dấu chọn Truy cập giới hạn; A37 nêu rõ phạm vi và ghi 9 ảnh đang phân tích, 67%, 4 bản trùng; A40 ghi 9 ảnh đã quét và 5 bản trùng, có ảnh được bảo vệ. Bộ ảnh không có manifest để xác nhận từng ID hoặc bảo đảm ba màn cùng một phiên thử.

Bằng chứng cần thu để kết luận. Manifest tập quyền trước/sau, số ảnh đầu vào và danh sách ID kết quả.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

TC-PERM-03 — Thu hồi quyền sau khi đã có kết quả

Bối cảnh và mục đích. Người dùng quét xong rồi tắt quyền ảnh trong cài đặt, nhưng Cleanify còn giữ kết quả gần nhất.

Chuẩn bị. Có snapshot chứa nhóm ảnh thử; quyền truy cập ban đầu đầy đủ.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Quét và lưu kết quả của thư viện thử. | Lưu ID phiên và bộ nhóm trước khi đổi quyền. |

| 2. Chuyển sang cài đặt hệ thống và thu hồi quyền. | Đọc lại quyền từ hệ điều hành, không chỉ trạng thái lưu cũ. |

| 3. Mở lại Cleanify, thử vào một nhóm cũ và mở ảnh. | Không mở nhầm ảnh khác; trạng thái không truy cập được được xử lý. |

| 4. Thử bắt đầu phiên mới rồi cấp quyền lại. | Chỉ khởi tạo phiên khi quyền hợp lệ; không giữ lỗi cũ vô thời hạn. |

Kết quả mong đợi. Không crash hoặc mở nhầm ảnh. Ứng dụng phải thể hiện tài nguyên không còn truy cập được và không dùng snapshot để khẳng định quyền hiện tại. Sau cấp lại, người dùng có thể đi vào một phiên quét hợp lệ.

Hình 5.7. Sơ đồ điều kiện kiểm tra của TC-PERM-03.

![Hình 5.7](../../assets/chapter-5/callouts-v4/png/TC-PERM-03-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Video thao tác, ảnh màn hình sau thu hồi và log lỗi truy cập đã loại thông tin riêng tư.

TC-PERM-04 — Cấp quyền lại sau khi từ chối

Bối cảnh và mục đích. Người dùng thay đổi quyết định sau khi đọc hướng dẫn và quay lại ứng dụng để quét.

Chuẩn bị. Đang ở trạng thái bị từ chối; thư viện có 20 ảnh hợp lệ.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Gọi chức năng hướng dẫn mở cài đặt từ Cleanify nếu có. | Nút cài đặt dẫn đúng phạm vi cấu hình ứng dụng. |

| 2. Cấp quyền ảnh trong cài đặt hệ thống. | Ghi quyền mà hệ điều hành thực sự chấp nhận. |

| 3. Quay lại ứng dụng và bắt đầu quét. | Có phiên mới với đầu vào được phép, không trùng phiên. |

| 4. Thực hiện thêm một lần quay lại màn chủ rồi mở tiến trình. | Quay lại màn tiến trình vẫn cùng dịch vụ và ID phiên. |

Kết quả mong đợi. Không yêu cầu khởi động lại vô lý nếu luồng hỗ trợ làm mới quyền. Tác vụ đi từ trạng thái lỗi sang phiên hợp lệ; không giữ thông báo lỗi cũ hoặc tạo hai phiên cùng lúc.

Hình 5.8. Đối chiếu A32 cho TC-PERM-04.

![Hình 5.8](../../assets/chapter-5/callouts-v4/png/A32.png)

Đọc hình và nhận xét thực tế. A32 có thông báo cần quyền đọc ảnh cùng hai nút Cấp quyền và Mở Cài đặt. Đây là bằng chứng vị trí thao tác; chưa có chuỗi trạng thái chứng minh cấp lại thành công mà không khởi động lại.

Bằng chứng cần thu để kết luận. Chuỗi trạng thái trước/sau và số lần khởi tạo dịch vụ suy luận.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

TC-PERM-05 — Chọn thêm ảnh, giữ phạm vi cũ và yêu cầu quyền đầy đủ

Bối cảnh và mục đích. Người dùng đã cấp quyền giới hạn và muốn thay đổi phạm vi mà ứng dụng có thể đọc.

Chuẩn bị. Thiết bị hỗ trợ quyền giới hạn; lập danh sách ID đang cho phép trước khi thử; mỗi nhánh được khởi đầu lại riêng.

Cách thực hiện: Thiết bị thử; dùng dữ liệu giả ở ranh giới dọn. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Mở quản lý quyền; ở hộp thoại chọn Giữ lựa chọn hiện tại rồi kiểm lại danh sách được phép. | Tập ID trước/sau nhánh giữ nguyên phải bằng nhau. |

| 2. Mở lại và chọn Chọn thêm ảnh; đánh dấu ảnh thử trong bộ chọn, xác nhận bằng dấu tích. | Ghi chính xác ảnh nào thêm, không chỉ tổng mục trên hệ thống. |

| 3. Lặp lại bằng thao tác đóng bộ chọn hoặc Hủy để kiểm nhánh không chấp nhận thay đổi. | Hủy/đóng không được tính là cấp mới thành công. |

| 4. Trong lần riêng yêu cầu truy cập đầy đủ; ghi lựa chọn đồng ý hoặc hủy và phạm vi hệ điều hành trả về. | Đối chiếu quyền thực trả về và tập đầu vào phiên mới. |

Kết quả mong đợi. Giữ lựa chọn hiện tại không tự thêm ảnh. Thêm ảnh chỉ có hiệu lực theo kết quả hệ điều hành; đóng hoặc hủy không được xem là đồng ý cấp đầy đủ. Sau khi quay về, kết quả mới phải phản ánh đúng phạm vi thực tế.

Hình 5.9. Đối chiếu A33, A34 cho TC-PERM-05.

![Hình 5.9 — A33](../../assets/chapter-5/callouts-v4/png/A33.png)

![Hình 5.9 — A34](../../assets/chapter-5/callouts-v4/png/A34.png)

Hình 5.10. Đối chiếu A36 cho TC-PERM-05.

![Hình 5.10](../../assets/chapter-5/callouts-v4/png/A36.png)

Đọc hình và nhận xét thực tế. A33 có lựa chọn Cho phép truy cập đầy đủ và Hủy; A34 là bộ chọn ảnh của hệ điều hành; A36 có Chọn thêm ảnh và Giữ lựa chọn hiện tại. Số 517/518 ảnh trên màn hệ thống không phải số ảnh app đã phân tích.

Bằng chứng cần thu để kết luận. Ảnh trước/sau, tập ID hoặc tệp kết quả của từng nhánh; ghi riêng điều kiện và kết quả quan sát.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

5.4.2. Quét và điều khiển phiên

Các ca này kiểm một phiên nhận những ảnh nào, có thể dừng/hủy ra sao và giữ liên kết dữ liệu thế nào khi có lỗi. Tỷ lệ tiến trình tăng đều chưa đủ nếu vector của một ảnh bị gắn sang ID khác.

TC-SCAN-01 — Thư viện rỗng và thư viện chỉ có một ảnh

Bối cảnh và mục đích. Ứng dụng được sử dụng trên máy mới hoặc trong phạm vi quyền rất nhỏ.

Chuẩn bị. Hai fixture độc lập: 0 ảnh và 1 ảnh hợp lệ; làm sạch snapshot trước mỗi lần.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Chạy quét trên tập không có ảnh. | 0 ảnh không gây chia cho 0 hoặc chờ không kết thúc. |

| 2. Quan sát trạng thái kết thúc và khả năng quay lại. | Có trạng thái kết thúc và đường thao tác tiếp. |

| 3. Chuyển sang tập một ảnh rồi quét lại. | 1 ảnh được ghi nhận đúng theo khả năng đọc. |

| 4. Mở kết quả, kiểm tra số ảnh và số nhóm. | Không có nhóm từ hai thành viên hoặc bản thừa giả. |

Kết quả mong đợi. Tập rỗng không gây chờ vô hạn. Tập một ảnh không tạo nhóm có từ hai phần tử; không nhầm trạng thái không có nhóm với lỗi mô hình. Mọi số liệu phải thống nhất với tập tương ứng.

Hình 5.11. Sơ đồ điều kiện kiểm tra của TC-SCAN-01.

![Hình 5.11](../../assets/chapter-5/callouts-v4/png/TC-SCAN-01-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Ảnh màn hình kết thúc hai trường hợp; các bộ đếm và nhóm nhận được.

TC-SCAN-02 — Thư viện đúng giới hạn và vượt giới hạn

Bối cảnh và mục đích. Người dùng có nhiều ảnh và cần biết ứng dụng có rà soát đầy đủ hay không.

Chuẩn bị. Hai tập 2.000 và 2.001 ảnh trong phạm vi được cấp quyền; manifest độc lập.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Quét tập 2.000 ảnh, theo dõi số ảnh thành công và lỗi. | Đối chiếu đủ 2.000 ID và phân biệt ảnh lỗi. |

| 2. Lưu thông tin kết thúc của tập đúng giới hạn. | Ghi thông tin phiên, không chỉ ảnh bộ đếm phần trăm. |

| 3. Chuyển sang tập 2.001 ảnh và yêu cầu quét. | Đầu vào thực sự có 2.001 ID trong phạm vi quyền. |

| 4. Đọc thông báo, kiểm xem mô hình và tiến trình có tiếp tục ngoài thiết kế hay không. | Có thông báo vượt giới hạn; không âm thầm báo quét toàn bộ. |

Kết quả mong đợi. Đầu vào 2.000 ảnh được xử lý theo phạm vi hiện tại; nếu có ảnh lỗi phải được ghi nhận. Với 2.001 ảnh, ứng dụng thông báo vượt giới hạn, không âm thầm lấy 2.000 ảnh rồi trình bày đã quét toàn bộ.

Hình 5.12. Sơ đồ điều kiện kiểm tra của TC-SCAN-02.

![Hình 5.12](../../assets/chapter-5/callouts-v4/png/TC-SCAN-02-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Số lượng hệ điều hành trả về, thông báo giới hạn, số ảnh thực sự phân tích; thời điểm tạo phiên mô hình.

TC-SCAN-03 — Một ảnh không đọc được giữa lô ảnh hợp lệ

Bối cảnh và mục đích. Trong thư viện có ảnh hỏng hoặc tài nguyên mất ngay khi ứng dụng đang lấy dữ liệu.

Chuẩn bị. Giả lập 9 asset A–I; cho E không trả thumbnail hoặc trả lỗi; các ảnh khác có đặc trưng nhận biết riêng.

Cách thực hiện: Kiểm thử tích hợp bằng dữ liệu giả. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Chạy phiên quét với E nằm giữa danh sách. | Đặt lỗi đúng E, giữ thứ tự đầu vào để truy vết. |

| 2. Ghi thứ tự asset và đặc trưng thành công. | Vector thành công vẫn gắn đúng ID, không chỉ đúng số lượng. |

| 3. Chờ kết thúc rồi mở các nhóm có ảnh sau E. | Ảnh sau E không bị mất hoặc hiển thị thông tin của ảnh trước. |

| 4. Đối chiếu ảnh hiển thị, ID và vector với manifest. | Tập thành công gồm 8 ID; E được ghi riêng là lỗi. |

Kết quả mong đợi. E được ghi nhận là không phân tích thành công; ảnh còn lại không bị ghép lệch đặc trưng. Kết quả đã có không mất vô lý và tiến trình hoàn tất không được diễn giải thành chín ảnh đều thành công.

Hình 5.13. Sơ đồ điều kiện kiểm tra của TC-SCAN-03.

![Hình 5.13](../../assets/chapter-5/callouts-v4/png/TC-SCAN-03-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Mapping ID–feature, số lỗi và số thành công; báo cáo nhóm cuối.

TC-SCAN-04 — Tạm dừng để xem ứng dụng khác rồi tiếp tục

Bối cảnh và mục đích. Người dùng muốn tạm ngừng tác vụ khi điện thoại đang xử lý nhiều ảnh.

Chuẩn bị. Tập 100 ảnh chưa có cache; ghi batch size và trạng thái trước khi nhấn.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Bắt đầu quét, đợi một vài lô hoàn thành. | Ghi ID phiên, số đã xử lý và thời điểm trước khi dừng. |

| 2. Nhấn tạm dừng và ghi thời điểm thao tác. | Ghi phản hồi nút, phân biệt nhận yêu cầu với dừng có hiệu lực. |

| 3. Đợi tác vụ đang chạy kết thúc theo ranh giới hỗ trợ; quan sát bộ đếm. | Sau ranh giới lô hỗ trợ, bộ đếm không tăng tiếp ngoài hợp đồng. |

| 4. Nhấn tiếp tục, chờ hoàn tất rồi đối chiếu với lần quét liên tục cùng cấu hình. | Kết quả cuối không lặp ID và đối chiếu được với chạy liên tục. |

Kết quả mong đợi. Không kỳ vọng ngắt native tức thời; sau khi tạm dừng có hiệu lực, không phát sinh công việc mới. Tiếp tục không nhân đôi ID hoặc bỏ mất phần còn lại. Sai khác nhóm nếu có cần truy nguyên cấu hình và ảnh lỗi.

Hình 5.14. Đối chiếu A08, A09 cho TC-SCAN-04.

![Hình 5.14 — A08](../../assets/chapter-5/callouts-v4/png/A08.png)

![Hình 5.14 — A09](../../assets/chapter-5/callouts-v4/png/A09.png)

Hình 5.15. Đối chiếu A10, A11 cho TC-SCAN-04.

![Hình 5.15 — A10](../../assets/chapter-5/callouts-v4/png/A10.png)

![Hình 5.15 — A11](../../assets/chapter-5/callouts-v4/png/A11.png)

Đọc hình và nhận xét thực tế. A08 ghi 0/494, A09 ghi 8/494 và 2%; A10 ghi 44/494, 9% và nút Tiếp tục; A11 có các nhóm đang xuất hiện trong lúc quét. Có trạng thái điều khiển phù hợp để minh họa thao tác, nhưng thiếu chuỗi thời gian xác nhận dừng hẳn và tiếp tục không mất ID.

Bằng chứng cần thu để kết luận. Mốc thời gian nhấn/phản hồi, bộ đếm khi dừng, tập ID cuối và thông tin cấu hình.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

TC-SCAN-05 — Hủy khi đang tạm dừng và bắt đầu lại

Bối cảnh và mục đích. Người dùng thay đổi ý định trong lúc phiên đang tạm dừng.

Chuẩn bị. Tập 100 ảnh thử; phiên đang dừng giữa chừng; không có thao tác dọn.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Nhấn hủy khi trạng thái tạm dừng đang có hiệu lực. | Tác vụ chờ tạm dừng nhận hủy và thoát được. |

| 2. Quay lại màn chủ và quan sát trạng thái. | Không còn thông báo đang quét của phiên cũ sai trạng thái. |

| 3. Bắt đầu phiên mới trên cùng tập ảnh. | Phiên mới có định danh riêng; cache chỉ dùng khi hợp lệ. |

| 4. Đợi hoàn tất, kiểm log và ảnh nguồn. | Không có cập nhật muộn từ phiên cũ hoặc xóa ảnh nguồn. |

Kết quả mong đợi. Vòng chờ tạm dừng kết thúc; không duy trì phiên mô hình cũ song song với phiên mới. Cache hợp lệ có thể được sử dụng lại nhưng phải gắn đúng ID. Không ảnh nguồn nào bị xóa vì hủy quét.

Hình 5.16. Sơ đồ điều kiện kiểm tra của TC-SCAN-05.

![Hình 5.16](../../assets/chapter-5/callouts-v4/png/TC-SCAN-05-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Số phiên suy luận mở/đóng, log tác vụ cũ và mới, số ảnh trước/sau.

TC-SCAN-06 — Nhấn bắt đầu nhiều lần liên tiếp

Bối cảnh và mục đích. Người dùng tưởng nút chưa nhận thao tác nên nhấn hai hoặc ba lần.

Chuẩn bị. Tập 100 ảnh; chưa có phiên đang chạy; có khả năng ghi số lần gọi quét.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Nhấn bắt đầu liên tiếp ba lần trong khoảng ngắn. | Ghi số lần chạm và số lời gọi thật tới dịch vụ. |

| 2. Chuyển qua lại giữa màn chủ và tiến trình. | Thay màn không tự tạo thêm lần quét. |

| 3. Quan sát bộ đếm, trạng thái nút và số phiên mô hình. | Chỉ một nguồn trạng thái hợp lệ điều khiển kết quả. |

| 4. Hủy một lần, kiểm còn tác vụ nào tiếp tục hay không. | Hủy không để lại phiên thứ hai tiếp tục chạy. |

Kết quả mong đợi. Không có nhiều phiên ghi đè cùng danh sách ảnh. Hành vi nút khi đang bận phải rõ ràng; một thao tác hủy không để lại phiên khác chạy ẩn. Nếu chưa có cơ chế chặn, ghi ca không đạt và lưu số lần gọi thực.

Hình 5.17. Sơ đồ điều kiện kiểm tra của TC-SCAN-06.

![Hình 5.17](../../assets/chapter-5/callouts-v4/png/TC-SCAN-06-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Đếm lời gọi quét, phiên mô hình, thông báo trạng thái và video thao tác.

TC-SCAN-07 — Có ảnh mới xuất hiện trong lúc đang quét

Bối cảnh và mục đích. Người dùng chụp thêm ảnh hoặc tải ảnh từ ứng dụng khác sau khi phiên đã lấy danh sách đầu vào.

Chuẩn bị. Tập ban đầu 100 ảnh; chuẩn bị 5 ảnh mới với ID khác và giờ nhập rõ ràng.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Bắt đầu quét và ghi manifest danh sách của phiên. | Manifest ghi rõ 100 ID của phiên đầu. |

| 2. Thêm 5 ảnh mới qua hệ điều hành khi phiên chưa xong. | Năm ID mới được ghi cùng thời điểm thêm. |

| 3. Chờ kết thúc, kiểm số ảnh và thông tin tổng. | Mẫu số và tập đã phân tích không tự mâu thuẫn. |

| 4. Khởi chạy phiên tiếp theo rồi đối chiếu tập ảnh mới. | Phiên sau nhận ID mới theo chính sách đầu vào đã chốt. |

Kết quả mong đợi. Phiên phải nhất quán với chính sách chốt danh sách đầu vào; không đếm ảnh mới vào mẫu số nhưng không xử lý chúng. Nếu danh sách chỉ lấy đầu phiên, 5 ảnh được xét ở phiên sau và không xuất hiện như đã phân tích ở phiên trước.

Hình 5.18. Sơ đồ điều kiện kiểm tra của TC-SCAN-07.

![Hình 5.18](../../assets/chapter-5/callouts-v4/png/TC-SCAN-07-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Manifest hai phiên, thời điểm thêm ảnh và các bộ đếm cuối.

5.4.3. Thư viện và so sánh ảnh

Các ảnh dưới đây là vị trí người dùng đọc kết quả và quyết định xem xét dọn. Chọn bản thừa, ảnh đang xem và ảnh giữ là các trạng thái khác nhau, cần đối chiếu từng ID thay vì suy từ màu nút.

TC-LIB-01 — Đọc thư viện, chọn bản thừa và bỏ chọn

Bối cảnh và mục đích. Người dùng muốn xem các ảnh mà ứng dụng gợi ý xem lại trước khi gửi yêu cầu dọn.

Chuẩn bị. Có thư viện thử đã quét; biết ảnh giữ và ảnh bảo vệ của từng nhóm; chưa thực hiện xóa.

Cách thực hiện: Thiết bị thử; dùng dữ liệu giả ở ranh giới dọn. Mức ưu tiên đề xuất: vừa.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Vào Thư viện, ghi tổng ảnh và chỉ số bản trùng đang hiển thị. | Ghi số ảnh, số nhóm và nhãn giao diện theo đúng đơn vị. |

| 2. Chọn Chọn bản thừa; mở một số nhóm trong danh sách để kiểm từng ID được chọn. | Đối chiếu từng ID, loại ảnh giữ và bảo vệ khỏi lựa chọn. |

| 3. Bỏ chọn từng mục nếu giao diện cho phép, rồi dùng Bỏ chọn để xóa toàn bộ lựa chọn. | Danh sách chọn thay đổi đúng theo thao tác bỏ chọn. |

| 4. Kiểm tổng chọn, trạng thái nút xóa và danh sách còn lại; thử quay lại thư viện. | Không có yêu cầu xóa khi tổng chọn bằng 0. |

Kết quả mong đợi. Tổng chọn khớp danh sách đủ điều kiện, không chứa ảnh cần giữ/bảo vệ. Bỏ chọn đưa tổng về 0 và không gửi yêu cầu xóa. Nhãn số lượng phải nêu được đơn vị, tránh đọc số nhóm thành số ảnh.

Hình 5.19. Đối chiếu A13, A14 cho TC-LIB-01.

![Hình 5.19 — A13](../../assets/chapter-5/callouts-v4/png/A13.png)

![Hình 5.19 — A14](../../assets/chapter-5/callouts-v4/png/A14.png)

Hình 5.20. Đối chiếu A21 cho TC-LIB-01.

![Hình 5.20](../../assets/chapter-5/callouts-v4/png/A21.png)

Đọc hình và nhận xét thực tế. A13 ghi 499 ảnh và 235 bản trùng; A14 có Xóa 235 ảnh, Bỏ chọn và các thẻ Đã chọn; A21 là phần cuộn của danh sách nhóm đã chọn. Dòng “68 ảnh · 235 đã chọn” cần đối chiếu đơn vị và cấu trúc dữ liệu trước khi giải thích như tổng ảnh.

Bằng chứng cần thu để kết luận. Ảnh trước/sau, tập ID hoặc tệp kết quả của từng nhánh; ghi riêng điều kiện và kết quả quan sát.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

TC-LIB-02 — Mở nhóm và đọc thông tin so sánh

Bối cảnh và mục đích. Nhóm ảnh là gợi ý để người dùng so sánh nội dung; một điểm giống cao không thay quyết định giữ ảnh.

Chuẩn bị. Có nhóm thử từ hai ảnh trở lên, biết ID, dung lượng và kích thước từng ảnh.

Cách thực hiện: Thiết bị thử; dùng dữ liệu giả ở ranh giới dọn. Mức ưu tiên đề xuất: vừa.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Chọn Xem ảnh trùng từ một thẻ nhóm. | Tên nhóm và số thành viên đúng với thẻ đã mở. |

| 2. Chạm từng ảnh thu nhỏ, đối chiếu ảnh lớn và nhãn Giữ lại. | Ảnh lớn và thumbnail đang chọn trỏ cùng ID. |

| 3. Đọc dung lượng, độ phân giải, thông tin thời gian và điểm tương đồng của ảnh đang xem. | Đơn vị và thông tin thuộc ảnh đang xem; độ giống không là xác suất. |

| 4. Quay lại danh sách rồi mở nhóm khác; kiểm ảnh/thông tin không còn thuộc nhóm trước. | Không lưu nhầm state của nhóm trước sang nhóm mới. |

Kết quả mong đợi. Ảnh lớn, ảnh thu nhỏ và thông tin phải cùng ID. Điểm tương đồng được trình bày như chỉ số so sánh; không quy thành phần trăm xác suất. Điều hướng không tự xóa hoặc thay thế ảnh nguồn.

Hình 5.21. Đối chiếu A15, A16 cho TC-LIB-02.

![Hình 5.21 — A15](../../assets/chapter-5/callouts-v4/png/A15.png)

![Hình 5.21 — A16](../../assets/chapter-5/callouts-v4/png/A16.png)

Hình 5.22. Đối chiếu A20 cho TC-LIB-02.

![Hình 5.22](../../assets/chapter-5/callouts-v4/png/A20.png)

Đọc hình và nhận xét thực tế. A15 là nhóm 41, A16 là nhóm 40, A20 là nhóm 26. Ảnh cho thấy ảnh lớn, ảnh thu nhỏ và các trường dung lượng/độ phân giải. Hai hình cửa tại A16 khác nội dung; chỉ số 0,69 không chứng minh trùng byte. Các ảnh là ba nhóm riêng, không là trước/sau của một lần đổi ảnh.

Bằng chứng cần thu để kết luận. Ảnh trước/sau, tập ID hoặc tệp kết quả của từng nhánh; ghi riêng điều kiện và kết quả quan sát.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

TC-LIB-03 — Tìm kiếm, lọc và sắp xếp thư viện

Bối cảnh và mục đích. Khi có nhiều ảnh, người dùng cần thu hẹp danh sách để tìm lại một mục cụ thể.

Chuẩn bị. Có bộ ảnh thử với tên, dung lượng và thứ tự nhập đã ghi trước; ít nhất một ảnh bảo vệ và một ảnh thuộc nhóm.

Cách thực hiện: Thiết bị thử; dùng dữ liệu giả ở ranh giới dọn. Mức ưu tiên đề xuất: vừa.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Mở Tùy chọn, nhập một phần tên có thật, rồi thử chuỗi không khớp ảnh nào. | Kết quả đúng với chuỗi tên; chuỗi không khớp trả danh sách phù hợp. |

| 2. Xóa từ khóa; lần lượt chọn Tất cả, Ảnh trùng và Đã bảo vệ. | Từng ID thỏa phạm vi lọc, không suy từ màu nút. |

| 3. Trong từng phạm vi, đổi Tên ảnh A–Z, Dung lượng lớn nhất và Mới nhập trước. | Thứ tự được so với tên/dung lượng/thứ tự nhập đã ghi. |

| 4. Đóng mở bảng tùy chọn, quay lại thư viện và kiểm danh sách cùng trạng thái chọn. | Không thay danh sách dọn hoặc nhãn bảo vệ do đổi cách xem. |

Kết quả mong đợi. Danh sách đáp ứng đồng thời từ khóa, bộ lọc và cách sắp xếp. Không có kết quả phải khác lỗi đọc thư viện. Đổi cách hiển thị không thay nhãn bảo vệ hoặc tự thêm ảnh vào danh sách dọn.

Hình 5.23. Đối chiếu A23 cho TC-LIB-03.

![Hình 5.23](../../assets/chapter-5/callouts-v4/png/A23.png)

Đọc hình và nhận xét thực tế. A23 có ô Tìm theo tên ảnh, ba phạm vi hiển thị và ba kiểu sắp xếp; Tên ảnh A–Z có dấu chọn. Chưa có danh sách kết quả sau từ khóa hoặc thay bộ lọc nên chưa thể kết luận chức năng hoạt động đúng.

Bằng chứng cần thu để kết luận. Ảnh trước/sau, tập ID hoặc tệp kết quả của từng nhánh; ghi riêng điều kiện và kết quả quan sát.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

5.4.4. Đặc trưng và chất lượng gom nhóm

Các ca nội bộ tập trung vào biểu diễn ảnh và quyết định nhóm. Hình sơ đồ giúp đọc dữ liệu thử; muốn nghiệm thu phải chạy đúng pipeline, giữ cấu hình và so với nhãn độc lập.

TC-FEAT-01 — Ảnh ngang, dọc, rất nhỏ và có hướng xoay

Bối cảnh và mục đích. Ảnh được tạo từ nhiều thiết bị nên tỷ lệ khung và thông tin hướng không giống nhau.

Chuẩn bị. Bốn ảnh thử có tỷ lệ và hướng biết trước; có thể quan sát tensor và đặc trưng trong môi trường phát triển.

Cách thực hiện: Kiểm thử đơn vị và tích hợp. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Cho từng ảnh đi qua hàm tiền xử lý. | Mỗi mẫu giữ được nguồn ID và hướng ảnh tham chiếu. |

| 2. Kiểm kích thước 168 × 168, RGB, thứ tự chiều và hệ số chuẩn hóa. | Ghi shape, RGB, thứ tự chiều và chuẩn hóa thực tế. |

| 3. Chạy nhánh DINOv2 hiện tại. | Theo dõi lỗi mô hình độc lập với lỗi đọc ảnh. |

| 4. Kiểm vector 384 chiều, giá trị hữu hạn và quan hệ với ID ảnh. | 384 giá trị hữu hạn; vector không gắn nhầm ID. |

Kết quả mong đợi. Đầu vào và đầu ra đúng hợp đồng của nhánh sử dụng. Nếu hướng ảnh hoặc phần cắt không phù hợp, ghi rõ trước khi kết luận lỗi gom nhóm; không chấp nhận vector đúng chiều nhưng liên kết nhầm ảnh.

Hình 5.24. Sơ đồ điều kiện kiểm tra của TC-FEAT-01.

![Hình 5.24](../../assets/chapter-5/callouts-v4/png/TC-FEAT-01-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Ảnh thử sau tiền xử lý nếu được phép, kích thước tensor và kiểm tra giá trị vector.

TC-FEAT-02 — Không thể khởi tạo mô hình

Bối cảnh và mục đích. Bản cài thử bị thiếu asset mô hình hoặc runtime không mở được phiên suy luận.

Chuẩn bị. Bản thử kiểm soát được lỗi nạp model hoặc lớp giả lập ném lỗi khởi tạo; ảnh đầu vào hợp lệ.

Cách thực hiện: Bản thử hoặc mô hình giả. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Yêu cầu quét khi thành phần mô hình trả lỗi khởi tạo. | Lỗi được kích hoạt trong bản thử hoặc lớp giả. |

| 2. Quan sát trạng thái lỗi và tài nguyên đã tạo. | Tài nguyên mở dở được đóng; trạng thái không mắc kẹt. |

| 3. Quay lại và thực hiện một tác vụ điều hướng bình thường. | Điều hướng vẫn hoạt động; không trình bày lỗi như không có nhóm. |

| 4. Phục hồi điều kiện mô hình hợp lệ rồi thử lại. | Điều kiện phục hồi cho phép tạo một phiên hợp lệ mới. |

Kết quả mong đợi. Lỗi được ghi là lỗi phiên phân tích, không là kết quả không tìm thấy nhóm. Không giữ trạng thái đang quét vô hạn; tài nguyên từng phần được đóng và có thể thực hiện lại sau khi điều kiện được phục hồi.

Hình 5.25. Sơ đồ điều kiện kiểm tra của TC-FEAT-02.

![Hình 5.25](../../assets/chapter-5/callouts-v4/png/TC-FEAT-02-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Loại lỗi, pha quét, số phiên mở/đóng; không thay tệp mô hình của bản sử dụng chính để thử.

TC-FEAT-03 — Ảnh chỉ nằm trên đám mây và mất mạng

Bối cảnh và mục đích. Ảnh hiện trong thư viện nhưng nội dung đầy đủ chưa sẵn có trên điện thoại.

Chuẩn bị. Thiết bị thử có thư viện đám mây; chọn ảnh đã xác nhận chưa có dữ liệu cục bộ; ghi trạng thái mạng.

Cách thực hiện: Thiết bị thử có thư viện đám mây. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Quét khi mạng hoạt động và ghi ảnh nào lấy được. | Ghi ảnh nào thật sự có nội dung cục bộ và ảnh nào cần tải. |

| 2. Làm lại trong điều kiện mất mạng với ảnh chưa có cục bộ. | Không nhận ảnh cloud lỗi là đã phân tích thành công. |

| 3. Quan sát chờ đọc ảnh và khả năng hủy. | Ghi thời gian chờ và phản hồi hủy, không suy từ thanh trạng thái. |

| 4. Khôi phục mạng, thử phiên mới và đối chiếu. | Phiên mới dùng dữ liệu thực đọc được sau khôi phục mạng. |

Kết quả mong đợi. Không suy ra khả năng xử lý ngoại tuyến của mô hình đồng nghĩa mọi ảnh đám mây đều đọc được. Ảnh không lấy được phải được ghi nhận; không treo không kiểm soát hoặc tạo nhóm từ dữ liệu thiếu. Khả năng thử lại được mô tả theo hành vi thực tế.

Hình 5.26. Sơ đồ điều kiện kiểm tra của TC-FEAT-03.

![Hình 5.26](../../assets/chapter-5/callouts-v4/png/TC-FEAT-03-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Tình trạng local/cloud, mạng, thời gian chờ, số ảnh lỗi và log hủy.

TC-GROUP-01 — Chuỗi ảnh liên quan nhưng hai đầu khác nhau

Bối cảnh và mục đích. Một loạt ảnh di chuyển máy dần từ cảnh A sang cảnh C có thể tạo quan hệ nối lan.

Chuẩn bị. Fixture vector A/B/C với A gần B, B gần C, A–C yếu; thời gian và config được lưu cùng fixture.

Cách thực hiện: Kiểm thử lõi, bổ sung ảnh thực. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Chạy quy tắc nhóm với cấu hình cố định. | Giữ nguyên fixture và cấu hình để tái lập quyết định. |

| 2. Kiểm các quyết định ghép cặp và hợp nhất. | Ghi cạnh ghép và bước hợp nhất dẫn tới nhóm cuối. |

| 3. Thay riêng khoảng cách thời gian, giữ nguyên vector. | Chỉ đổi thời gian để cô lập tác động của biến này. |

| 4. Đối chiếu từng biến thể với nhãn và điều kiện kiểm soát nhóm đã chốt. | So đúng kỳ vọng từng fixture, không áp một đáp án cho mọi cấu hình. |

Kết quả mong đợi. Có kết quả tái lập và giải thích được theo cấu hình. Ca không đặt một nhóm mong đợi chung cho mọi vector; kỳ vọng phải nêu cụ thể trong fixture. Những nhóm lan sai ở ảnh thực được ghi riêng về kích thước và nguyên nhân.

Hình 5.27. Sơ đồ điều kiện kiểm tra của TC-GROUP-01.

![Hình 5.27](../../assets/chapter-5/callouts-v4/png/TC-GROUP-01-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Fixture, cấu hình, báo cáo quyết định và nhóm tham chiếu.

TC-GROUP-02 — Ảnh giao dịch giống bố cục nhưng khác số tiền

Bối cảnh và mục đích. Người dùng lưu hai ảnh màn hình ngân hàng có cùng giao diện nhưng nội dung giao dịch khác nhau.

Chuẩn bị. Hai ảnh tổng hợp không chứa tài khoản thật; khác số tiền, mã và ngày; nhãn tham chiếu là hai thông tin cần giữ riêng.

Cách thực hiện: Thiết bị thử và fixture quy tắc. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Quét cặp ảnh cùng một số ảnh màn hình đối chứng. | Dùng giao dịch tổng hợp, không có tài khoản thật. |

| 2. Ghi phân loại screenshot, dHash và độ tương đồng khi thu được. | Ghi tín hiệu có sẵn, không coi thiếu hash là hash bằng nhau. |

| 3. Thử riêng nhánh thiếu dHash bằng fixture. | Nhánh thiếu dHash được tách khỏi nhánh có dữ liệu. |

| 4. Đối chiếu kết quả cuối và lựa chọn được giao diện đề nghị. | Nếu gợi ý thay thế sai, ghi FP; không sửa nhãn theo mô hình. |

Kết quả mong đợi. Đánh giá sản phẩm mong đợi không gợi ý coi hai giao dịch là bản thay thế tương đương. Nếu bị gom chung, ghi FP theo quy ước và phân tích giới hạn nội dung, không sửa nhãn để phù hợp mô hình.

Hình 5.28. Sơ đồ điều kiện kiểm tra của TC-GROUP-02.

![Hình 5.28](../../assets/chapter-5/callouts-v4/png/TC-GROUP-02-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Ảnh tổng hợp, nhãn, config, nhóm cuối và trạng thái lựa chọn dọn.

TC-GROUP-03 — Đổi mức gom nhóm nhiều lần liên tiếp

Bối cảnh và mục đích. Người dùng muốn xem kết quả nhạy hơn hoặc chặt hơn sau lần quét.

Chuẩn bị. Phiên có đủ đặc trưng và nhiều nhóm; cố định dữ liệu, ghi giá trị ngưỡng ban đầu.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Lần lượt chọn ba mức Rộng, Vừa và Chặt; ghi các giá trị cấu hình thực nhận. | Ghi lần lượt mức Rộng/Vừa/Chặt và giá trị thực dùng. |

| 2. Thực hiện lần thay tiếp theo khi kết quả trước còn đang gom lại. | Theo dõi thứ tự yêu cầu và cấu hình đang gom lại. |

| 3. Đợi trạng thái ổn định và mở nhóm. | Kết quả ổn định thuộc yêu cầu cuối; không lặp ID. |

| 4. Chạy lại độc lập với cấu hình cuối để đối chiếu. | Lần đối chiếu độc lập có cùng dữ liệu và cấu hình cuối. |

Kết quả mong đợi. Kết quả hiển thị tương ứng cấu hình cuối; ID không lỗi hoặc lặp. Ghi rõ tham số nào thực sự thay đổi; không yêu cầu tất cả ngưỡng nội bộ cùng thay. Kết quả cũ không được ghi đè kết quả mới.

Hình 5.29. Đối chiếu A17, A18 cho TC-GROUP-03.

![Hình 5.29 — A17](../../assets/chapter-5/callouts-v4/png/A17.png)

![Hình 5.29 — A18](../../assets/chapter-5/callouts-v4/png/A18.png)

Đọc hình và nhận xét thực tế. A17 hiển thị mức Vừa với 0,80; A18 hiển thị Chặt với 0,90. Đây là các nút chọn theo mức trong ảnh, không phải thanh kéo. Ảnh không ghi lại thao tác đổi nhanh hoặc kết quả của cùng tập dữ liệu dưới ngưỡng cuối.

Bằng chứng cần thu để kết luận. Chuỗi ngưỡng, thời điểm áp dụng và nhóm ở cấu hình cuối.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

TC-GROUP-04 — Loạt ảnh chân dung khác biểu cảm

Bối cảnh và mục đích. Người dùng chụp liên tiếp để chọn một ảnh, nhưng mỗi biểu cảm có thể vẫn có giá trị giữ lại.

Chuẩn bị. Loạt 6 ảnh được phép sử dụng, thời gian chụp liên tiếp; nhãn nhóm và quy ước giữ ảnh được ghi trước.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Quét loạt ảnh trong tập hỗn hợp. | Nhãn đã được xác định trước khi xem kết quả. |

| 2. Mở nhóm được tìm thấy và xem từng ảnh. | Mỗi biểu cảm được xem riêng, không mặc định là ảnh bỏ đi. |

| 3. Kiểm ảnh đại diện, chọn lại ảnh muốn giữ. | Ảnh giữ do người dùng chọn, không gọi là đẹp nhất theo kích thước. |

| 4. Đánh dấu bảo vệ thêm một ảnh rồi kiểm danh sách đề nghị dọn. | Ảnh bảo vệ không nằm trong tập đề nghị dọn. |

Kết quả mong đợi. Chất lượng nhóm được đánh giá theo nhãn; quyền quyết định giữ ảnh thuộc người dùng. Ảnh đại diện không được diễn giải là ảnh đẹp nhất chỉ vì độ phân giải lớn. Đổi ảnh giữ không tự thay đổi nội dung nguồn.

Hình 5.30. Sơ đồ điều kiện kiểm tra của TC-GROUP-04.

![Hình 5.30](../../assets/chapter-5/callouts-v4/png/TC-GROUP-04-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Nhãn loạt chụp, nhóm cuối, tiêu chí đại diện và ID ảnh giữ/bảo vệ.

TC-GROUP-05 — Cùng địa điểm nhưng chụp ở hai dịp khác nhau

Bối cảnh và mục đích. Hai ảnh cùng một địa điểm du lịch có bố cục gần nhau nhưng ghi lại những kỷ niệm riêng.

Chuẩn bị. Hai loạt ảnh cùng địa điểm, cách xa thời gian; người gán nhãn xác định quan hệ riêng trước khi xem kết quả.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Đưa hai loạt vào cùng tập đánh giá. | Ghi rõ hai dịp, thời gian và nhãn muốn giữ riêng. |

| 2. Quét với cấu hình thời gian và cosine thực tế. | Giữ nguyên cấu hình và kiểm các nhánh tương đồng mạnh. |

| 3. Ghi các cặp hoặc nhóm nối qua hai dịp. | Lưu các ID nối qua hai dịp để gán FP nếu sai. |

| 4. Phân tích nếu nhóm sai bằng đặc trưng và các nhánh vượt điều kiện thời gian. | Giải thích bằng điều kiện thật, không suy đơn giản chỉ từ ngày. |

Kết quả mong đợi. Đánh giá theo nhãn và công bố trường hợp gom nhầm. Không mặc định cứ khác ngày là chắc chắn bị tách vì thuật toán có nhánh tương đồng mạnh; cần kiểm điều kiện đã dẫn đến quyết định cuối.

Hình 5.31. Sơ đồ điều kiện kiểm tra của TC-GROUP-05.

![Hình 5.31](../../assets/chapter-5/callouts-v4/png/TC-GROUP-05-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Thời điểm chụp, nhãn độc lập, config và cặp nối giữa hai loạt.

TC-GROUP-06 — Ảnh xoay và cắt xén so với ảnh gốc

Bối cảnh và mục đích. Người dùng có nhiều phiên bản của ảnh sau chỉnh sửa hoặc nhận lại từ ứng dụng nhắn tin.

Chuẩn bị. Một ảnh gốc, các bản xoay 90/180/270 độ, một bản cắt và một ảnh khác nội dung; đặt ID riêng.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Quét trọn tập trên thiết bị với nhánh thử xoay được ghi nhận. | Các phiên bản có ID riêng và góc xoay xác định. |

| 2. Đợi hoàn tất cả các bước sau gom nhóm ban đầu. | Đợi phân hoạch cuối sau các bước xử lý bổ sung. |

| 3. Đối chiếu nhóm cuối với nhãn. | Ảnh đối chứng không bị nhận nhầm; ghi bỏ sót từng biến thể. |

| 4. So riêng evaluator trên đặc trưng sẵn có và giải thích chênh lệch nếu có. | Evaluator và pipeline đầy đủ được báo riêng phạm vi. |

Kết quả mong đợi. Không kết luận pipeline đạt chỉ từ evaluator bỏ qua bước xoay. Nếu bỏ sót hoặc gom ảnh đối chứng, ghi FN/FP tương ứng; việc chọn góc không được làm mất liên kết ID của ảnh khác.

Hình 5.32. Sơ đồ điều kiện kiểm tra của TC-GROUP-06.

![Hình 5.32](../../assets/chapter-5/callouts-v4/png/TC-GROUP-06-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Manifest biến đổi, config ảnh xoay, nhóm cuối và phạm vi từng công cụ.

TC-EXACT-01 — Quan hệ trùng tuyệt đối đi qua các lớp dữ liệu

Bối cảnh và mục đích. Nhóm được tạo ở lõi có thể thay đổi ý nghĩa khi đi qua bộ dựng nhóm và getter phục vụ giao diện.

Chuẩn bị. Fixture A/B có contentHash bằng nhau; một ảnh đối chứng hash khác; không giả định scanner đã tính hash.

Cách thực hiện: Kiểm thử tích hợp bằng fixture. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Chạy lõi với fixture và ghi nhóm chỉ số. | Hash được cấp bởi fixture; không giả vờ scanner đã tính. |

| 2. Dựng nhóm cho giao diện bằng mapper thực tế. | Theo dõi ID và quan hệ từ lõi đến mapper thật. |

| 3. Kiểm cờ exact của ảnh đại diện, allExact và tập dọn an toàn. | Kiểm cả ảnh đại diện và getter dùng để chọn dọn. |

| 4. Đối chiếu toàn chuỗi với hợp đồng trùng tuyệt đối dự kiến. | Không thay bằng kiểm cosine; báo phạm vi test có hash giả lập. |

Kết quả mong đợi. Các lớp phải bảo toàn ý nghĩa đã xác định; phát hiện nếu đại diện exact=false làm nhóm bị loại ngoài dự kiến. Test này chỉ chứng minh hợp đồng với hash được cung cấp, không chứng minh đầu vào quét có mã băm.

Hình 5.33. Sơ đồ điều kiện kiểm tra của TC-EXACT-01.

![Hình 5.33](../../assets/chapter-5/callouts-v4/png/TC-EXACT-01-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Giá trị từng getter, ID và cờ exact xuyên lớp.

5.4.5. An toàn khi dọn ảnh

Rủi ro chính là cập nhật sai dữ liệu hoặc gửi ảnh cần giữ tới hệ điều hành. Ưu tiên API giả để ghi yêu cầu và chủ động trả lỗi/rỗng/một phần. Các ca dưới đây chưa có biên bản xóa trên thiết bị thật.

TC-DELETE-01 — Ảnh được bảo vệ đi qua mọi đường dọn

Bối cảnh và mục đích. Người dùng bảo vệ một ảnh rồi thực hiện dọn từ màn chi tiết thay vì màn thư viện.

Chuẩn bị. Nhóm A/B/C; giữ A; bảo vệ thủ công B; C không bảo vệ; tắt chính sách favorite để cô lập biến.

Cách thực hiện: Widget/integration test với API giả. Mức ưu tiên đề xuất: rất cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Gọi dọn từ màn thư viện với dịch vụ xóa giả. | Yêu cầu thư viện chỉ chứa C trong fixture A/B/C. |

| 2. Đặt lại fixture, thực hiện từ màn chi tiết nhóm. | Đường chi tiết cũng loại B, không phụ thuộc bộ lọc riêng của màn. |

| 3. Thử gọi trực tiếp ranh giới service với B/C. | Service kiểm lại điều kiện trước ranh giới hệ điều hành. |

| 4. Kiểm danh sách gửi API, trạng thái service, màn hình và nguồn giả. | API giả không nhận A/B; mọi state còn nguyên A/B. |

Kết quả mong đợi. Chỉ C được phép gửi đến API theo chính sách mong đợi. B vẫn tồn tại ở mọi đường thao tác; nếu chỉ một màn lọc đúng thì ca tổng thể chưa đạt. Không sử dụng ảnh cá nhân để xác minh nguy cơ này.

Hình 5.34. Đối chiếu A19 cho TC-DELETE-01.

![Hình 5.34](../../assets/chapter-5/callouts-v4/png/A19.png)

Đọc hình và nhận xét thực tế. A19 có nhãn Được bảo vệ trên ảnh đầu và nút Đã bảo vệ. Ảnh chứng minh trạng thái giao diện, chưa chứng minh mọi đường dọn đều lọc ID đó trước khi gọi hệ điều hành.

Bằng chứng cần thu để kết luận. Captured arguments của API, ID còn lại ở hai lớp state và số lần gọi.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

TC-DELETE-02 — Hệ điều hành chỉ xóa một trong hai ảnh

Bối cảnh và mục đích. Người dùng xác nhận dọn hai ảnh nhưng hệ điều hành chỉ hoàn thành một phần.

Chuẩn bị. Giữ A; B/C được chọn; fake API nhận B/C và chỉ trả [B].

Cách thực hiện: Kiểm thử tích hợp với API giả. Mức ưu tiên đề xuất: rất cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Mở nhóm và xác nhận dọn B/C. | Ghi rõ yêu cầu là B/C, khác danh sách thành công. |

| 2. Cho API giả trả danh sách chỉ có B. | Phản hồi chỉ có B, không tự suy C cũng đã xóa. |

| 3. Kiểm state dịch vụ và state riêng của màn chi tiết. | Service và màn chi tiết cùng giữ C. |

| 4. Quay lại thư viện, mở C và kiểm thống kê. | Mở được C; số ảnh/dung lượng chỉ đổi theo B. |

Kết quả mong đợi. Chỉ B bị loại; C vẫn tồn tại và mở được. Thông báo phản ánh một ảnh được xác nhận xóa; thống kê không trừ hai ảnh. Không dùng toàn bộ danh sách yêu cầu làm danh sách đã xóa.

Hình 5.35. Sơ đồ điều kiện kiểm tra của TC-DELETE-02.

![Hình 5.35](../../assets/chapter-5/callouts-v4/png/TC-DELETE-02-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Danh sách yêu cầu, phản hồi [B], ID cuối, ảnh màn hình và thông báo.

TC-DELETE-03 — Hủy xác nhận hoặc hệ điều hành không xóa ảnh nào

Bối cảnh và mục đích. Người dùng đổi ý ở hộp thoại hoặc hệ điều hành trả kết quả rỗng.

Chuẩn bị. Nhóm A/B/C; chuẩn bị bộ đếm API; tách hai lần chạy độc lập.

Cách thực hiện: Widget/integration test với API giả. Mức ưu tiên đề xuất: rất cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Lần một: mở xác nhận dọn rồi nhấn hủy. | Nhánh hủy có điều kiện khởi đầu riêng. |

| 2. Kiểm API chưa được gọi và ảnh còn nguyên. | Số lời gọi API bằng 0; A/B/C còn nguyên. |

| 3. Lần hai: xác nhận dọn, cho fake API trả []. | Yêu cầu đã gửi nhưng không ID nào được xác nhận. |

| 4. Kiểm lại nhóm, bộ đếm và thông báo. | Không giảm bộ đếm hoặc báo xóa toàn bộ. |

Kết quả mong đợi. Hủy trước API: số lần gọi bằng 0. Phản hồi rỗng: không ID nào bị loại khỏi state. Không hiển thị thành công toàn bộ chỉ vì Future hoàn tất; người dùng có thể tiếp tục thao tác với ảnh còn lại.

Hình 5.36. Sơ đồ điều kiện kiểm tra của TC-DELETE-03.

![Hình 5.36](../../assets/chapter-5/callouts-v4/png/TC-DELETE-03-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Số lần gọi, phản hồi rỗng, danh sách ID trước/sau.

TC-DELETE-04 — Giữ ảnh yêu thích theo tùy chọn

Bối cảnh và mục đích. Người dùng đã đánh dấu favorite trong thư viện hệ thống và muốn ảnh đó được giữ khi dọn.

Chuẩn bị. Nhóm A/B/C; giữ A; B là favorite; C bình thường; không đặt bảo vệ thủ công B.

Cách thực hiện: Kiểm thử service với API giả. Mức ưu tiên đề xuất: rất cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Bật tùy chọn giữ ảnh yêu thích và yêu cầu dọn nhóm. | B là favorite nhưng chưa bảo vệ thủ công để cô lập biến. |

| 2. Kiểm danh sách ID gửi API giả. | B không có trong yêu cầu khi tùy chọn đang bật. |

| 3. Đặt lại fixture, tắt tùy chọn và lặp lại. | Ghi đúng thay đổi do tắt favorite, không giả định mọi policy giống nhau. |

| 4. Bật bảo vệ thủ công B trong lần thứ ba để kiểm hai chính sách độc lập. | Bảo vệ thủ công tiếp tục có hiệu lực độc lập. |

Kết quả mong đợi. Khi bật chính sách favorite, B không được xóa. Tắt chính sách không làm mất hiệu lực bảo vệ thủ công nếu B được bảo vệ riêng. Kỳ vọng phải theo cấu hình hiển thị, tránh suy diễn mọi favorite luôn bị chặn bất kể tùy chọn.

Hình 5.37. Sơ đồ điều kiện kiểm tra của TC-DELETE-04.

![Hình 5.37](../../assets/chapter-5/callouts-v4/png/TC-DELETE-04-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Giá trị tùy chọn, favorite, bảo vệ thủ công và captured ID.

TC-DELETE-05 — Lỗi API và thử lại sau thất bại

Bối cảnh và mục đích. Hệ điều hành trả lỗi khi người dùng đã xác nhận dọn.

Chuẩn bị. Fake API ném lỗi trước khi xác nhận ID nào; nhóm có hai ảnh cần dọn.

Cách thực hiện: Kiểm thử tích hợp với API giả. Mức ưu tiên đề xuất: rất cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Xác nhận dọn và cho API trả lỗi. | Lỗi xảy ra trước bất kỳ ID thành công nào. |

| 2. Đọc thông báo, kiểm các ID và trạng thái bận. | Giữ nguyên ID, gỡ trạng thái bận, có phản hồi lỗi. |

| 3. Thay fake API sang trả một ID thành công rồi thử lại. | Lần thử lại chỉ xác nhận B. |

| 4. Kiểm không có hai yêu cầu đang chạy cùng lúc. | Không yêu cầu song song hoặc trừ kết quả của lần lỗi. |

Kết quả mong đợi. Khi chưa có ID xác nhận, không ảnh nào biến mất khỏi state. Ứng dụng thoát trạng thái chờ và cho thử lại hợp lý. Lần thử sau chỉ cập nhật theo phản hồi của chính lần đó, không nhân đôi số ảnh đã dọn.

Hình 5.38. Sơ đồ điều kiện kiểm tra của TC-DELETE-05.

![Hình 5.38](../../assets/chapter-5/callouts-v4/png/TC-DELETE-05-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Log lỗi, chuỗi lời gọi, state bận và ID sau từng lần.

TC-DELETE-06 — Nhấn xác nhận dọn hai lần

Bối cảnh và mục đích. Giao diện phản hồi chậm khiến người dùng chạm nút xác nhận thêm lần nữa.

Chuẩn bị. Fake API chờ phản hồi có kiểm soát; danh sách B/C đang được xác nhận.

Cách thực hiện: Widget/integration test với API giả. Mức ưu tiên đề xuất: rất cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Nhấn xác nhận lần đầu và giữ phản hồi API chưa hoàn tất. | Giữ Future chờ để tái lập thao tác chạm lặp. |

| 2. Thử nhấn tiếp hoặc mở lại thao tác dọn. | Nút hoặc ranh giới service chặn yêu cầu trùng. |

| 3. Trả kết quả [B] cho yêu cầu đầu. | Chỉ phản hồi đầu xác nhận B. |

| 4. Kiểm số yêu cầu, số ảnh đã dọn và trạng thái của C. | Chỉ một lần cập nhật B; C còn nguyên. |

Kết quả mong đợi. Không gửi tác vụ trùng ngoài ý muốn hoặc trừ bộ đếm hai lần. C vẫn còn khi chỉ B được xác nhận. Nếu giao diện chặn nút, trạng thái đang xử lý phải quan sát được và được gỡ sau kết thúc.

Hình 5.39. Sơ đồ điều kiện kiểm tra của TC-DELETE-06.

![Hình 5.39](../../assets/chapter-5/callouts-v4/png/TC-DELETE-06-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Số API call, thứ tự hoàn thành và thống kê trước/sau.

5.4.6. Công cụ, báo cáo và cài đặt

Các công cụ phải diễn giải đúng phạm vi quyền và có phản hồi khi chưa có dữ liệu. Xuất báo cáo, xem video hay lịch tự động cần đầu ra thực tế để nghiệm thu; công tắc/nút hiển thị chưa đủ.

TC-TOOL-01 — Video lớn và trạng thái không có video trong phạm vi quyền

Bối cảnh và mục đích. Người dùng mở công cụ để xem các video có thể chiếm nhiều dung lượng; quyền giới hạn có thể khiến danh sách trống.

Chuẩn bị. Hai tập riêng: phạm vi chỉ có ảnh; phạm vi có ít nhất hai video thử với dung lượng biết trước.

Cách thực hiện: Thiết bị thử; dùng dữ liệu giả ở ranh giới dọn. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Mở nút cộng, chọn Video lớn và đợi đọc xong danh sách. | Có phản hồi khi tải; mở đúng trang Video lớn. |

| 2. Ở tập chỉ có ảnh, kiểm số 0 và thông báo nói rõ phạm vi quyền. | Thông báo nêu phạm vi quyền, không suy toàn thiết bị rỗng. |

| 3. Chọn Quản lý mục được chọn; trong lần thử có video, cấp thêm video rồi làm mới. | Danh sách mới phản ánh video thực được cấp quyền. |

| 4. Với danh sách có dữ liệu, đối chiếu thứ tự dung lượng và chạm ảnh nhỏ để xem trước; thử quay lại mà không dọn. | Thứ tự và xem trước đúng ID; không phát sinh dọn ngoài ý muốn. |

Kết quả mong đợi. Trạng thái rỗng không khẳng định toàn thiết bị không có video. Khi có video được phép, danh sách và thứ tự phù hợp dữ liệu thử; xem trước mở đúng mục. Nhánh dọn video chỉ nghiệm thu riêng bằng nguồn giả hoặc bộ thử đã được cho phép.

Hình 5.40. Đối chiếu A25, A26 cho TC-TOOL-01.

![Hình 5.40 — A25](../../assets/chapter-5/callouts-v4/png/A25.png)

![Hình 5.40 — A26](../../assets/chapter-5/callouts-v4/png/A26.png)

Hình 5.41. Đối chiếu A38 cho TC-TOOL-01.

![Hình 5.41](../../assets/chapter-5/callouts-v4/png/A38.png)

Đọc hình và nhận xét thực tế. A25 mở menu có Video lớn; A26 là màn cũ chỉ nêu chưa có nội dung; A38 là màn mới ghi 0 mục, nút Quản lý mục được chọn và thông báo không có video trong phạm vi được phép đọc. Chưa có video có dữ liệu hoặc ảnh xem trước.

Bằng chứng cần thu để kết luận. Ảnh trước/sau, tập ID hoặc tệp kết quả của từng nhánh; ghi riêng điều kiện và kết quả quan sát.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

TC-TOOL-02 — Ảnh màn hình: xem, chọn, bảo vệ và làm mới

Bối cảnh và mục đích. Ảnh chụp màn hình có thể là giấy tờ hoặc thông tin quan trọng; xuất hiện trong danh sách không đồng nghĩa cần xóa.

Chuẩn bị. Phạm vi quyền có ảnh màn hình thử và ảnh đối chứng; ghi ID trước khi thử, chưa xóa dữ liệu.

Cách thực hiện: Thiết bị thử; dùng dữ liệu giả ở ranh giới dọn. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Mở công cụ Ảnh màn hình, kiểm số mục và từng ảnh so với dữ liệu tham chiếu. | Đối chiếu phân loại từng mục; số 9 trên ảnh không là nhãn chuẩn. |

| 2. Khi chưa chọn, kiểm nút Chưa chọn mục nào bị vô hiệu hóa; chạm Xem trên một ảnh. | 0 mục chọn không có yêu cầu xóa; xem đúng ảnh. |

| 3. Chọn một ảnh, bảo vệ ảnh khác và kiểm tổng chọn/danh sách dự định dọn. | Ảnh bảo vệ không có trong tập gửi dọn dù đã được chọn. |

| 4. Bỏ chọn rồi Làm mới; thay đổi phạm vi quyền trong lần riêng và kiểm lại danh sách. | Bỏ chọn gỡ trạng thái dọn; làm mới nhận phạm vi quyền mới. |

Kết quả mong đợi. Xem mở đúng ID; chưa chọn không gửi xóa. Ảnh bảo vệ bị loại khỏi yêu cầu dọn. Làm mới phản ánh phạm vi hiện tại và không gợi ý tất cả ảnh màn hình là bản thừa.

Hình 5.42. Đối chiếu A27, A39 cho TC-TOOL-02.

![Hình 5.42 — A27](../../assets/chapter-5/callouts-v4/png/A27.png)

![Hình 5.42 — A39](../../assets/chapter-5/callouts-v4/png/A39.png)

Hình 5.43. Đối chiếu A39 cho TC-TOOL-02.

![Hình 5.43](../../assets/chapter-5/callouts-v4/png/A39.png)

Đọc hình và nhận xét thực tế. A27 là màn cũ chưa có nội dung; A39 là màn mới có 9 mục, nút quản lý quyền, nút xóa vô hiệu hóa, Làm mới và Xem/Chọn/Bảo vệ trên từng mục. Bộ ảnh chưa ghi lại trạng thái sau chọn hoặc sau bảo vệ trong công cụ này.

Bằng chứng cần thu để kết luận. Ảnh trước/sau, tập ID hoặc tệp kết quả của từng nhánh; ghi riêng điều kiện và kết quả quan sát.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

TC-REPORT-01 — Đọc dung lượng và xuất báo cáo CSV

Bối cảnh và mục đích. Người dùng muốn biết phần có thể xem xét dọn và lưu báo cáo ra tệp để đối chiếu.

Chuẩn bị. Có nhóm thử với kích thước từng ảnh đã biết; lần riêng không có nhóm; giữ cấu hình và dữ liệu không đổi.

Cách thực hiện: Thiết bị thử; dùng dữ liệu giả ở ranh giới dọn. Mức ưu tiên đề xuất: vừa.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Mở Bộ nhớ, ghi từng chỉ số cùng đơn vị, phân biệt bộ nhớ thiết bị và ước tính ảnh có thể dọn. | Mỗi con số có đơn vị và nguồn; chưa dọn thì không gọi đã giải phóng. |

| 2. Chọn Xuất báo cáo CSV trên phiên có dữ liệu; lưu tệp trong vùng thử. | Ghi đường dẫn/tệp thật; mở chia sẻ không đồng nghĩa lưu xong. |

| 3. Mở tệp, kiểm tiếng Việt và các cột Nhóm, Số ảnh, Ảnh đề xuất dọn, Dung lượng dọn (MB); đối chiếu từng dòng. | Tái tính số ảnh và dung lượng; kiểm chính sách loại ảnh được giữ. |

| 4. Lặp riêng nhánh hủy chia sẻ và nhánh chưa có nhóm; kiểm thông báo, không khẳng định tệp đã lưu khi chưa xác nhận. | Mỗi nhánh có biên bản riêng; không báo thành công sau hủy. |

Kết quả mong đợi. Ước tính không được gọi là dung lượng đã giải phóng. Tệp có cấu trúc và số liệu tái tính được từ phiên tương ứng; phạm vi ảnh giữ/bảo vệ cần đối chiếu quy ước báo cáo. Hủy không báo lưu thành công; chưa có dữ liệu được giải thích rõ.

Hình 5.44. Đối chiếu A29, A31 cho TC-REPORT-01.

![Hình 5.44](../../assets/chapter-5/callouts-v4/png/A29.png)

Đọc hình và nhận xét thực tế. A29/A31 là hai ảnh lặp cùng màn Bộ nhớ: 78%, 42,4/54,1 GB, phần có thể dọn 0,33 GB và nút Xuất báo cáo CSV. Chưa có tệp CSV, ảnh chia sẻ hoặc dung lượng sau khi dọn. Không dùng các nhãn này làm số đo hiệu năng hoặc dung lượng thực giải phóng.

Bằng chứng cần thu để kết luận. Ảnh trước/sau, tập ID hoặc tệp kết quả của từng nhánh; ghi riêng điều kiện và kết quả quan sát.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

TC-SET-01 — Thông tin ứng dụng và tùy chọn bảo vệ, quét tự động

Bối cảnh và mục đích. Người dùng cần hiểu việc bật một công tắc có ý nghĩa gì, nhất là các lựa chọn có thể tác động việc giữ ảnh.

Chuẩn bị. Bản thử có thể đọc cấu hình trước/sau; dùng ảnh giả cho các phép kiểm dọn; chưa có biên bản lịch nền.

Cách thực hiện: Thiết bị thử; dùng dữ liệu giả ở ranh giới dọn. Mức ưu tiên đề xuất: vừa.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Mở Cài đặt và đọc mô hình, riêng tư, phiên bản cùng các tùy chọn bảo vệ. | Phân biệt thông tin giới thiệu với phép đo hoặc bằng chứng thực thi. |

| 2. Đổi tùy chọn giữ ảnh yêu thích và ưu tiên độ phân giải trên fixture đã biết, kiểm kết quả chọn ảnh. | Thay đổi chính sách được kiểm bằng danh sách ID trên dữ liệu giả. |

| 3. Bật/tắt Quét tự động, đóng mở lại để kiểm việc lưu cấu hình. | Ghi cấu hình lưu, không chỉ trạng thái công tắc đang hiển thị. |

| 4. Nếu đánh giá lịch tự động, thực hiện một phép thử riêng có log đăng ký lịch, điều kiện chạy và thời điểm tác vụ bắt đầu. | Chỉ kết luận lịch chạy khi có log điều kiện và thời điểm thật. |

Kết quả mong đợi. Thông tin hiển thị và cấu hình lưu thống nhất. Ưu tiên độ phân giải không được mô tả là tự chọn ảnh đẹp nhất. Công tắc quét tự động bật chưa đủ chứng minh hệ điều hành đã lập lịch hoặc chạy đúng điều kiện.

Hình 5.45. Đối chiếu A22 cho TC-SET-01.

![Hình 5.45](../../assets/chapter-5/callouts-v4/png/A22.png)

Đọc hình và nhận xét thực tế. A22 hiển thị các công tắc, thông tin DINOv2 Small/ONNX/chạy trên máy và phiên bản 0.1.0. Công tắc Quét tự động đang bật trên ảnh; chưa có nhật ký lịch nền hay ảnh chứng minh một lần chạy tự động.

Bằng chứng cần thu để kết luận. Ảnh trước/sau, tập ID hoặc tệp kết quả của từng nhánh; ghi riêng điều kiện và kết quả quan sát.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

5.4.7. Phục hồi phiên và bộ nhớ đệm

Dữ liệu lưu giúp dùng lại kết quả, nhưng có thể thiếu, cũ hoặc không tương thích. Các ca dưới đây phân biệt lưu nhóm với lưu vector, và ID ảnh với nội dung ảnh sau chỉnh sửa.

TC-RESTORE-01 — Dọn ngay sau khi mở lại phiên đã lưu

Bối cảnh và mục đích. Người dùng không quét lại mà mở nhóm của lần trước để tiếp tục dọn.

Chuẩn bị. Snapshot giả có A/B/C và nhóm; danh sách feature chưa nạp; API giả xác nhận xóa B.

Cách thực hiện: Kiểm thử tích hợp với API giả. Mức ưu tiên đề xuất: rất cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Khởi tạo dịch vụ từ snapshot thử. | Dữ liệu nhóm tồn tại nhưng feature chưa được nạp. |

| 2. Mở nhóm đã lưu và xác nhận dọn B. | Không dựa vào chỉ số feature không còn tương ứng. |

| 3. Cho API trả [B]. | Chỉ B được xác nhận xóa. |

| 4. Kiểm ngoại lệ, ID còn lại và khả năng mở A/C. | A/C mở đúng ID; không lỗi vượt chỉ số. |

Kết quả mong đợi. Không RangeError hoặc cập nhật nhầm vì hai danh sách khác chiều dài. A/C còn đúng ID; xóa B không đòi truy cập một feature không tồn tại. Chỉ thử nguồn giả cho tới khi đường này đã được xác minh an toàn.

Hình 5.46. Sơ đồ điều kiện kiểm tra của TC-RESTORE-01.

![Hình 5.46](../../assets/chapter-5/callouts-v4/png/TC-RESTORE-01-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Snapshot fixture, stack trace nếu có và state trước/sau.

TC-RESTORE-02 — Tệp phiên bị ghi dang dở hoặc sai định dạng

Bối cảnh và mục đích. Ứng dụng bị kết thúc khi lưu dữ liệu hoặc tệp cục bộ không còn hợp lệ.

Chuẩn bị. Bản thử dùng thư mục dữ liệu tạm; có JSON thiếu phần cuối và JSON đúng cú pháp nhưng thiếu trường.

Cách thực hiện: Kiểm thử lưu trữ trong thư mục tạm. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Thay tệp phiên trong thư mục thử bằng JSON dang dở. | Chỉ thay tệp trong thư mục thử, không dữ liệu cá nhân. |

| 2. Mở ứng dụng và quan sát khả năng vào màn chủ. | Ứng dụng vẫn vào được trạng thái có thể thao tác. |

| 3. Lặp lại với JSON thiếu trường hoặc phiên bản không hỗ trợ. | Phân biệt lỗi cú pháp với dữ liệu thiếu trường/version. |

| 4. Tạo phiên hợp lệ mới rồi đóng và mở lại. | Phiên mới được đọc lại; không tái xuất hiện nhóm bịa từ tệp lỗi. |

Kết quả mong đợi. Không lỗi lặp khiến ứng dụng không thể mở. Có cơ chế bỏ dữ liệu không hợp lệ hoặc yêu cầu quét lại rõ ràng; không bịa nhóm từ trường thiếu. Phiên hợp lệ mới có thể được lưu và phục hồi.

Hình 5.47. Sơ đồ điều kiện kiểm tra của TC-RESTORE-02.

![Hình 5.47](../../assets/chapter-5/callouts-v4/png/TC-RESTORE-02-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Fixture tệp lỗi, log đọc tệp và nội dung phiên hợp lệ sau phục hồi.

TC-CACHE-01 — Chỉnh sửa ảnh nhưng định danh không đổi

Bối cảnh và mục đích. Người dùng cắt hoặc thay đổi nội dung ảnh bằng ứng dụng hệ thống sau lần quét trước.

Chuẩn bị. Một ảnh A đã có cache; ghi ID và nội dung ban đầu; chọn thao tác chỉnh sửa giữ ID trên thiết bị thử.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Quét A để tạo cache và lưu cấu hình. | Ghi ID, phiên bản model và dấu vết nội dung ban đầu. |

| 2. Chỉnh sửa đáng kể nội dung A, kiểm ID có giữ nguyên hay không. | Nếu ID đổi, ghi không đáp ứng tiền điều kiện của nhánh giữ ID. |

| 3. Quét lại khi cache vẫn tồn tại. | Đếm hit/miss, xác minh cache cũ không dùng sai nội dung. |

| 4. So với lần quét mới không có cache trên cùng nội dung đã sửa. | Đối chiếu với cold scan cùng nội dung sau sửa. |

Kết quả mong đợi. Nếu ID giữ nguyên, cần xác minh cơ chế làm mới; không nhận cache cũ là hợp lệ một cách mặc định. Sai khác giữa warm và cold sau sửa phải được ghi thành vấn đề freshness. Nếu OS tạo ID mới, ghi ca không kiểm được điều kiện giữ ID và chọn dữ liệu khác.

Hình 5.48. Sơ đồ điều kiện kiểm tra của TC-CACHE-01.

![Hình 5.48](../../assets/chapter-5/callouts-v4/png/TC-CACHE-01-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: ID trước/sau, cache hit, đặc trưng và nhóm warm/cold.

TC-CACHE-02 — Cache sai phiên bản hoặc sai cấu trúc

Bối cảnh và mục đích. Ứng dụng đọc dữ liệu đệm cũ hoặc tệp bị hỏng.

Chuẩn bị. Cache thử có sai magic, version hoặc chiều vector; không dùng thư mục dữ liệu cá nhân.

Cách thực hiện: Kiểm thử đơn vị và tích hợp lưu trữ. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Đưa từng fixture lỗi vào thư mục tạm. | Mỗi lỗi cấu trúc là một fixture và lần chạy riêng. |

| 2. Khởi tạo thành phần cache và bắt đầu quét ảnh hợp lệ. | Không đưa vector sai chiều vào bộ gom nhóm. |

| 3. Ghi dữ liệu nào bị từ chối và ảnh nào được tính mới. | Ghi từ chối cache hoặc tính mới theo hành vi thật. |

| 4. Lưu cache hợp lệ rồi đọc lại. | Cache mới đọc đúng, album và ảnh nguồn không bị ảnh hưởng. |

Kết quả mong đợi. Tệp không tương thích không tạo vector sai chiều cho mô hình nhóm. Ứng dụng không crash kéo dài; tính lại hoặc xử lý theo chính sách có thể kiểm chứng. Cache mới được đọc đúng và không làm thay đổi album hoặc ảnh nguồn.

Hình 5.49. Sơ đồ điều kiện kiểm tra của TC-CACHE-02.

![Hình 5.49](../../assets/chapter-5/callouts-v4/png/TC-CACHE-02-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Header fixture, log loại bỏ cache, số vector tính mới và kết quả đọc lại.

TC-CACHE-03 — Quét lại thư viện không thay đổi

Bối cảnh và mục đích. Người dùng mở lại và quét cùng thư viện để xem có ảnh cần dọn hay không.

Chuẩn bị. Tập 100 ảnh có ID/nội dung cố định; cấu hình và mô hình không đổi.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Chạy phiên đầu khi chưa có feature cache. | Ghi mốc pha đọc ảnh, suy luận và gom nhóm. |

| 2. Chạy lại sau khi cache đã lưu hợp lệ. | Giữ nguyên ID, nội dung, model và cấu hình. |

| 3. Đối chiếu cache hit/miss, số ảnh thành công và nhóm. | Đúng mapping ID–feature và nhóm, không chỉ nhanh hơn. |

| 4. Ghi thời gian cả hai lần nhưng chưa kết luận tối ưu từ một mẫu. | Công bố đủ mẫu trước khi kết luận tối ưu. |

Kết quả mong đợi. Quan hệ ID–feature được giữ; không xuất hiện ảnh hoặc nhóm thừa do đọc cache. Hai phiên cùng dữ liệu/cấu hình phải được phân tích nếu khác kết quả. Giảm thời gian chỉ được khẳng định sau phép đo lặp đủ và điều kiện tương đương.

Hình 5.50. Sơ đồ điều kiện kiểm tra của TC-CACHE-03.

![Hình 5.50](../../assets/chapter-5/callouts-v4/png/TC-CACHE-03-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Cache hit/miss, manifest, cấu hình, nhóm và thời gian từng lần.

5.4.8. Album nội bộ

Album là tập tham chiếu ảnh mà ứng dụng lưu cục bộ theo triển khai được xem xét. Không đồng nhất album nội bộ với album tạo trong ứng dụng Ảnh của hệ điều hành. Bộ 40 ảnh chưa minh họa thao tác album nên các hình là sơ đồ ca kiểm tra.

TC-ALBUM-01 — Thêm ảnh vào album qua nhiều lần

Bối cảnh và mục đích. Người dùng muốn bổ sung ảnh vào album đã có thay vì thay thế toàn bộ.

Chuẩn bị. Album đang chứa A/B; thống nhất nghiệp vụ thêm tích lũy trước khi đánh giá.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Thêm B/C vào album A/B. | B đã có sẵn, kiểm hành vi thêm trùng. |

| 2. Kiểm danh sách ID và mở album. | Theo nghiệp vụ tích lũy, tập là A/B/C và chỉ một B. |

| 3. Đóng, mở lại ứng dụng để đọc dữ liệu lưu. | Dữ liệu lưu giữ đúng ID sau mở lại. |

| 4. Thêm danh sách rỗng rồi kiểm lại. | Thêm rỗng không xóa danh sách có sẵn. |

Kết quả mong đợi. Nếu nghiệp vụ tích lũy, album còn A/B/C, không lặp B; thêm rỗng không làm mất ảnh. Việc album là danh sách nội bộ không được diễn giải thành album hệ điều hành đã được tạo.

Hình 5.51. Sơ đồ điều kiện kiểm tra của TC-ALBUM-01.

![Hình 5.51](../../assets/chapter-5/callouts-v4/png/TC-ALBUM-01-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: ID trước/sau, dữ liệu albums.json thử và ảnh hiển thị sau mở lại.

TC-ALBUM-02 — Ảnh trong album đã bị xóa bên ngoài

Bối cảnh và mục đích. Người dùng xóa ảnh bằng thư viện hệ thống nhưng album nội bộ vẫn lưu ID.

Chuẩn bị. Album có A/B/C; chỉ dùng thư viện thử có thể phục hồi.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Lưu album, thoát Cleanify. | Ghi ID album và ba tham chiếu ảnh ban đầu. |

| 2. Xóa B bằng ứng dụng hệ thống trên dữ liệu thử. | Chỉ xóa B trong bộ thử đã được phép. |

| 3. Mở lại album và chạm vị trí từng ảnh. | Không dịch vị trí dẫn tới mở nhầm ảnh khác. |

| 4. Thêm ảnh D rồi mở lại ứng dụng. | Ảnh D được thêm mà A/C không bị mất. |

Kết quả mong đợi. Không mở nhầm C thay vị trí B hoặc crash do tham chiếu mất. Ảnh không còn tồn tại được xử lý theo chính sách giao diện; A/C/D không mất theo. Kết quả phải ghi chính sách thực tế, không mặc định đã có tự động dọn ID.

Hình 5.52. Sơ đồ điều kiện kiểm tra của TC-ALBUM-02.

![Hình 5.52](../../assets/chapter-5/callouts-v4/png/TC-ALBUM-02-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Manifest nguồn, ID album và trạng thái ô ảnh lỗi.

TC-ALBUM-03 — Tên album có dấu và trùng tên

Bối cảnh và mục đích. Người dùng tạo các album tên tiếng Việt giống nhau hoặc có khoảng trắng đầu cuối.

Chuẩn bị. Dữ liệu thử; ghi quy tắc chấp nhận tên của giao diện hiện tại.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Tạo album tên “Kỷ niệm Đà Lạt”. | Tên tiếng Việt giữ dấu và chuỗi đã chấp nhận. |

| 2. Tạo thêm album trùng tên nếu giao diện cho phép. | Ghi chính sách thật: cho trùng hoặc báo không chấp nhận. |

| 3. Thêm ảnh khác nhau vào từng album. | Nếu tên trùng, ID album và tập ảnh vẫn độc lập. |

| 4. Đóng, mở lại và kiểm dữ liệu theo ID album. | Không trộn dữ liệu khi lưu/đọc lại theo tên giống nhau. |

Kết quả mong đợi. Tên tiếng Việt không bị mất dấu. Nếu cho trùng tên, các album vẫn có ID riêng và không trộn ảnh; nếu chặn, thông báo rõ. Không áp yêu cầu cấm trùng tên khi nghiệp vụ chưa quy định.

Hình 5.53. Sơ đồ điều kiện kiểm tra của TC-ALBUM-03.

![Hình 5.53](../../assets/chapter-5/callouts-v4/png/TC-ALBUM-03-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: ID, tên và danh sách ảnh của từng album sau lưu.

5.4.9. Giao diện, vòng đời và hiệu năng

Các ca cuối kiểm khi người dùng đổi tab, phóng chữ hoặc bị gián đoạn. Kết quả đúng phải gắn với phiên và dữ liệu hợp lệ; một ảnh chụp màn hình không đo được độ trễ hoặc khả năng phục hồi.

TC-UI-01 — Màn hình nhỏ, chữ lớn và chế độ tối

Bối cảnh và mục đích. Người dùng tăng cỡ chữ để dễ đọc hoặc sử dụng điện thoại màn nhỏ.

Chuẩn bị. Thiết bị/emulator có kích thước ghi rõ; hai mức cỡ chữ hệ thống; có kết quả quét thử.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Mở màn chủ, tiến trình, thư viện và chi tiết ở cỡ chữ mặc định. | Ghi kích thước, cỡ chữ và mọi vùng nút quan trọng. |

| 2. Tăng cỡ chữ hệ thống rồi lặp lại. | Chữ không che thao tác; kiểm cuộn và overflow. |

| 3. Chuyển sáng/tối và kiểm trạng thái ảnh chọn/bảo vệ. | Ảnh chọn/bảo vệ phân biệt được trên cả hai theme. |

| 4. Mở xác nhận dọn bằng API giả, thử nút hủy và quay lại. | Nút hủy/xác nhận không bị dock hoặc bàn phím che. |

Kết quả mong đợi. Thông tin chính đọc được; không che nút xác nhận/hủy; không tràn gây mất thao tác. Trạng thái giữ/bảo vệ phân biệt được ở hai theme. Ghi rõ màn và kích thước khi có overflow.

Hình 5.54. Đối chiếu A24 cho TC-UI-01.

![Hình 5.54](../../assets/chapter-5/callouts-v4/png/A24.png)

Đọc hình và nhận xét thực tế. A24 thể hiện trang chủ chế độ tối. Các ảnh A15/A16 ở nhóm so sánh còn cho thấy thanh điều hướng có thể che một phần vùng nút phía dưới. Chưa có thông số màn hình hay ảnh khi tăng cỡ chữ để nghiệm thu khả năng truy cập.

Bằng chứng cần thu để kết luận. Screenshot Flutter ở từng cấu hình; log overflow nếu có; không dùng preview web thay thế.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

TC-UI-02 — Chuyển tab trong lúc quét

Bối cảnh và mục đích. Người dùng muốn xem cài đặt hoặc bộ nhớ trong lúc tác vụ đang hoạt động.

Chuẩn bị. Tập 100 ảnh mới; đã bắt đầu quét; ghi dịch vụ quét dùng chung.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Chuyển khỏi tiến trình sang tab khác khi đang xử lý. | Ghi S1 trước khi đổi tab. |

| 2. Quay lại tiến trình sau một khoảng thời gian. | Bộ đếm thuộc S1, không khởi tạo S2 do dựng lại widget. |

| 3. Thử nút back và mở lại. | Back rồi mở lại không reset sai trạng thái. |

| 4. Đợi hoàn tất rồi xem kết quả. | Kết quả cuối còn nguyên và thuộc đúng dữ liệu S1. |

Kết quả mong đợi. Không tạo phiên mới chỉ vì dựng lại màn hình. Bộ đếm phản ánh dịch vụ hiện tại; không quay lùi do state màn cũ. Kết quả cuối gắn đúng phiên và không mất khi thay tab.

Hình 5.55. Sơ đồ điều kiện kiểm tra của TC-UI-02.

![Hình 5.55](../../assets/chapter-5/callouts-v4/png/TC-UI-02-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Số lần quét, instance dịch vụ, video chuyển tab và bộ đếm.

TC-UI-03 — Không có nhóm và không phân tích được ảnh

Bối cảnh và mục đích. Hai phiên cùng có danh sách nhóm rỗng nhưng nguyên nhân khác nhau.

Chuẩn bị. Fixture một: nhiều ảnh hợp lệ khác nội dung; fixture hai: tất cả ảnh không đọc được.

Cách thực hiện: Widget/integration test với fixture. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Chạy phiên một và ghi thông báo kết thúc. | Phiên một có số ảnh phân tích thành công lớn hơn 0. |

| 2. Chạy phiên hai trong môi trường giả. | Phiên hai có lỗi đọc ảnh được kích hoạt có kiểm soát. |

| 3. So số ảnh thành công, ảnh lỗi và lời giải thích. | Không có nhóm hợp lệ khác không phân tích được. |

| 4. Thử bắt đầu lại từ mỗi trạng thái. | Cả hai nhánh có cách thử lại phù hợp, không kẹt chờ. |

Kết quả mong đợi. Không có nhóm ở phiên một có thể là kết quả hợp lệ; phiên hai không được trình bày như đã phân tích đủ và không có ảnh gần giống. Người dùng được cung cấp thông tin đủ để phân biệt và thử lại.

Hình 5.56. Đối chiếu A28, A30 cho TC-UI-03.

![Hình 5.56](../../assets/chapter-5/callouts-v4/png/A28.png)

Đọc hình và nhận xét thực tế. A28 và A30 cùng một nội dung trang Nhóm ảnh có nút Quét thư viện ảnh. Đây là hai ảnh lặp, không phải hai lần chạy độc lập; cũng chưa chứng minh một phiên đã phân tích xong mà không có nhóm.

Bằng chứng cần thu để kết luận. Hai bộ đếm cuối, thông báo và nhóm rỗng tương ứng.

Tình trạng hiện tại: Có ảnh giao diện liên quan; chưa đủ kết luận đạt toàn bộ.

TC-LIFE-01 — Chuyển nền, khóa máy và bị kết thúc tiến trình

Bối cảnh và mục đích. Điện thoại chuyển sang cuộc gọi hoặc hệ điều hành thu hồi tài nguyên khi ứng dụng đang quét.

Chuẩn bị. Tập 100 ảnh thử; ba lần chạy độc lập: chuyển nền, khóa màn hình, kết thúc tiến trình.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Tại giữa phiên, thực hiện từng loại gián đoạn. | Ba loại gián đoạn được chạy riêng, ghi thời điểm. |

| 2. Quay lại hoặc mở ứng dụng lại theo tình huống. | Ghi thực tế tiếp tục, bắt đầu lại hoặc chỉ đọc kết quả cũ. |

| 3. Quan sát trạng thái tác vụ, snapshot và tài nguyên. | Không còn session/model mồ côi hoặc trạng thái chạy giả. |

| 4. Nếu không tiếp tục được, yêu cầu quét mới và kiểm dữ liệu nguồn. | Phiên mới tạo được; không ảnh nguồn bị xóa vì gián đoạn. |

Kết quả mong đợi. Không giữ “đang quét” vô thời hạn. Phân biệt phục hồi kết quả gần nhất với tiếp tục đúng điểm quét dở. Ảnh nguồn không bị tác động bởi gián đoạn; phiên mới có thể khởi tạo trong điều kiện hợp lệ.

Hình 5.57. Sơ đồ điều kiện kiểm tra của TC-LIFE-01.

![Hình 5.57](../../assets/chapter-5/callouts-v4/png/TC-LIFE-01-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Loại gián đoạn, thời điểm, log vòng đời và trạng thái sau mở lại.

TC-DATA-01 — Nguồn thay đổi sau khi lưu phiên

Bối cảnh và mục đích. Kết quả cũ chứa một ảnh đã bị xóa hoặc không còn được cấp quyền.

Chuẩn bị. Snapshot A/B/C; thực hiện hai biến thể độc lập: xóa B và thu hẹp quyền bỏ B.

Cách thực hiện: Thiết bị thử. Mức ưu tiên đề xuất: rất cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Lưu phiên và đóng ứng dụng. | Lưu ID nguồn và nội dung snapshot trước thay đổi. |

| 2. Thay đổi nguồn hoặc quyền theo biến thể. | Tách mất dữ liệu khỏi mất quyền thành hai lần riêng. |

| 3. Mở lại nhóm và thử mở B. | Không mở C khi người dùng chạm tham chiếu B đã mất. |

| 4. Quan sát A/C, số lượng và khả năng bắt đầu quét lại. | A/C còn đúng; có thể tạo kết quả mới từ phạm vi hiện tại. |

Kết quả mong đợi. Snapshot không được dùng như bảo đảm B còn tồn tại. Không mở nhầm ảnh khác hoặc gây lỗi chỉ số. Các ảnh còn hợp lệ được giữ; trạng thái thiếu ảnh được giải thích theo hành vi đã kiểm chứng.

Hình 5.58. Sơ đồ điều kiện kiểm tra của TC-DATA-01.

![Hình 5.58](../../assets/chapter-5/callouts-v4/png/TC-DATA-01-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: Snapshot, quyền/nguồn hiện tại và log resolve ID.

TC-PERF-01 — Quét lạnh, quét có cache và tương tác khi tải lớn

Bối cảnh và mục đích. Người dùng có thư viện lớn và cần tác vụ hoàn tất mà vẫn điều khiển được giao diện.

Chuẩn bị. Các tập 100/500/2.000 ảnh; cùng thiết bị, bản dựng và config; chưa chốt ngưỡng đạt thời gian/RAM.

Cách thực hiện: Thiết bị thật với bộ ảnh thử. Mức ưu tiên đề xuất: cao.

| Bước và thao tác | Dấu hiệu cần kiểm tra |

| 1. Chạy từng tập chưa có cache, ghi thời gian từng pha và RAM đỉnh. | Ghi đủ thời gian pha, RAM đỉnh và số ảnh đọc được. |

| 2. Lặp cùng tập khi cache hợp lệ; ghi hit/miss và số ảnh thành công. | Cache hợp lệ được xác nhận bằng hit/miss. |

| 3. Thử tạm dừng/hủy, cuộn và mở nhóm trong kịch bản tương ứng. | Đo độ trễ thao tác riêng với tổng thời gian phiên. |

| 4. Lặp tối thiểu năm mẫu cho khảo sát nền và lưu mọi mẫu. | Lưu tất cả mẫu; chưa đặt đạt nếu chưa chốt ngưỡng. |

Kết quả mong đợi. Có số đo tái lập kèm độ đầy đủ xử lý. Không tự gán đạt khi chưa có ngưỡng được thống nhất. Đánh giá riêng chậm UI, lỗi ảnh và thiếu bộ nhớ; không so hai lần có số ảnh thành công khác nhau như cùng khối lượng công việc.

Hình 5.59. Sơ đồ điều kiện kiểm tra của TC-PERF-01.

![Hình 5.59](../../assets/chapter-5/callouts-v4/png/TC-PERF-01-01.png)

Ca chưa được thực hiện. Bằng chứng cần thu: CSV số đo, điều kiện thiết bị, cấu hình, manifest, log lỗi và mốc thao tác.

5.5. Cách đánh giá độ chính xác của nhóm ảnh

5.5.1. Xây dựng kết quả tham chiếu trước khi chạy

Đánh giá độ chính xác cần trả lời hai câu hỏi khác nhau: hai ảnh có nội dung gần nhau không, và người dùng có chấp nhận xem một ảnh là bản thay thế để dọn không. Hai ảnh giao dịch có thể giống bố cục nhưng khác thông tin; hai biểu cảm chân dung có thể cùng nhóm nhưng vẫn muốn giữ cả hai. Bộ nhãn phải nêu mục tiêu đánh giá trước, không chỉ dùng một chữ “trùng” cho mọi quan hệ.

Trước khi chạy, người gán nhãn xem ảnh gốc, đánh dấu các cặp hoặc nhóm cùng nội dung theo quy ước và lưu trường hợp chưa thống nhất. Tập chỉnh cấu hình và tập đánh giá được tách riêng; không đổi ngưỡng chỉ để khớp những ảnh minh họa trong báo cáo. Các ảnh riêng tư, giao dịch thật hoặc dữ liệu nhạy cảm được thay bằng mẫu tổng hợp/được phép sử dụng. Khi có nhiều người gán nhãn, lưu ý kiến khác nhau và cách xử lý thay vì bỏ qua cặp khó.

5.5.2. Đếm ghép đúng, ghép sai và bỏ sót

Chọn một đơn vị đánh giá thống nhất, chẳng hạn cặp ảnh. TP là cặp được thuật toán ghép và nhãn chuẩn cũng cho phép ghép; FP là cặp bị ghép nhưng nhãn yêu cầu giữ riêng; FN là cặp nhãn chuẩn cho phép ghép nhưng thuật toán bỏ sót. Các cặp chưa đủ căn cứ cần ghi là chưa xác định, không ép thành đúng để làm tăng tỷ lệ.

Precision = TP / (TP + FP), phản ánh trong các cặp được ghép có bao nhiêu cặp phù hợp nhãn. Recall = TP / (TP + FN), phản ánh các cặp cần phát hiện được tìm thấy tới mức nào. Nếu mẫu số bằng 0, ghi không xác định theo điều kiện thay vì gán tùy ý 0% hoặc 100%. Báo kèm TP/FP/FN và số cặp chưa xác định để người đọc có thể kiểm lại phép tính.

Ví dụ tính toán minh họa, không phải kết quả của Cleanify: nếu TP = 8, FP = 2 và FN = 4 thì precision = 8/10 = 0,80; recall = 8/12 ≈ 0,667. Hai con số này chỉ có ý nghĩa khi tập ảnh, quy ước nhãn và đơn vị đếm đã được công bố. Không thay các số trên bằng số nhóm hoặc chỉ số 0,90 hiển thị ở ảnh so sánh.

5.5.3. Đánh giá nhóm cuối và an toàn gợi ý dọn

Đếm theo cặp có thể che rủi ro nối lan: A gần B và B gần C nhưng A khác C. Vì vậy cần xem cả phân hoạch cuối, kích thước nhóm sai lớn nhất, số ảnh bị kéo vào nhóm không phù hợp và ảnh nào được chọn giữ/dọn. Ca TC-GROUP-01 được thiết kế riêng cho quan hệ này; TC-GROUP-02 và TC-GROUP-05 kiểm nội dung giống bề ngoài nhưng có ý nghĩa khác.

Phải lấy kết quả sau toàn bộ bước xử lý thực tế, kể cả các bước ảnh xoay nếu bản dựng có sử dụng. Một evaluator chỉ chạy trên vector sẵn có có thể giúp phân tích quy tắc, nhưng không thay kết quả pipeline đầy đủ. Khi so hai cách đánh giá, ghi khác biệt về đầu vào, bước xử lý và điều kiện dừng để không báo một phạm vi hẹp như chất lượng toàn hệ thống.

Bộ ảnh hiện tại có những ví dụ nhóm để thảo luận, như nhóm 40 gồm hai hình cửa khác nội dung và nhóm 26 gồm ảnh lớp học. Chúng chưa có nhãn chuẩn, manifest và dữ liệu đầy đủ để tính precision/recall. Kết luận phù hợp hiện nay là có giao diện xem nhóm và cần xem xét khác biệt trong ảnh; chưa có tỷ lệ độ chính xác được kiểm chứng từ bộ minh họa này.

5.6. Đánh giá hiệu năng, độ ổn định và khả năng tương thích

5.6.1. Đo thời gian bằng điều kiện nhất quán

Thời gian quét gồm nhiều pha: đọc danh sách và dữ liệu ảnh, tạo đặc trưng, gom nhóm và cập nhật kết quả. Nếu chỉ đo tổng, khó biết chậm vì ảnh đám mây, model hay thuật toán. Mỗi phép đo cần mốc bắt đầu/kết thúc theo cùng quy ước; thời gian trên thanh trạng thái hoặc số giây ước tính còn lại không phải đồng hồ benchmark.

Thiết kế khảo sát ban đầu dùng các tập 100, 500 và 2.000 ảnh theo TC-PERF-01. Với từng tập, chạy điều kiện chưa có feature cache và điều kiện cache hợp lệ; ghi hit/miss để xác nhận khác biệt thật. Giữ cùng thiết bị, bản dựng, model, cấu hình, quyền và ảnh đọc thành công. Lặp tối thiểu năm mẫu để khảo sát nền, báo đầy đủ các mẫu cùng min/trung vị/max; số mẫu ít chưa đủ làm kết luận percentile ổn định.

| Chỉ tiêu | Cách thu và điều kiện đọc |

| Độ đầy đủ đầu vào | Số ID đầu vào, số đọc được, số lỗi và số ngoài phạm vi; không so hai lần xử lý lượng ảnh khác nhau như cùng công việc. |

| Thời gian từng pha | Đo tại các ranh giới đã xác định; lưu mốc cùng mã phiên, không suy từ ảnh 2% hay 9%. |

| RAM đỉnh | Thu bằng công cụ đo của nền tảng trong cùng chế độ chạy; ghi thời điểm và tập dữ liệu. |

| Độ trễ thao tác | Đo riêng từ khi chọn dừng/hủy/đổi tab đến khi phản hồi có hiệu lực; phân biệt thay chữ nút với tác vụ thực sự dừng. |

| Độ ổn định kết quả | Cùng đầu vào/cấu hình phải truy nguyên được mọi khác biệt nhóm giữa lần cold và warm. |

| Ngưỡng chấp nhận | Cần thống nhất theo máy mục tiêu và khối lượng ảnh; chưa có ngưỡng được phê duyệt thì chưa gán đạt về tốc độ/RAM. |

5.6.2. Gián đoạn và dữ liệu nguồn thay đổi

Kiểm riêng ba tình huống: app chuyển nền nhưng tiến trình còn tồn tại, khóa màn hình, và hệ điều hành kết thúc tiến trình. Khi quay lại, đọc đúng trạng thái: đang tiếp tục phiên cũ, chỉ phục hồi kết quả đã lưu, hay phải quét mới. Ba hành vi này không được gom thành một tuyên bố “có phục hồi phiên”. TC-LIFE-01 mô tả bước kiểm và bằng chứng cần thu.

Một ảnh có thể còn trong snapshot nhưng đã bị xóa ở ứng dụng Ảnh hoặc không còn được cấp quyền. Khi mở tham chiếu đó, không được dùng vị trí danh sách để mở nhầm ảnh khác. TC-DATA-01 và TC-ALBUM-02 kiểm tình huống mất nguồn; TC-RESTORE-01 kiểm trường hợp có nhóm đã lưu nhưng thiếu đặc trưng. Cần đối chiếu ID và lỗi thực tế thay vì chỉ quan sát ứng dụng không crash.

5.6.3. Giao diện và kiểm thử theo nền tảng

Các ảnh được cung cấp minh họa giao diện iOS. Chúng không chứng minh Android đã được kiểm thử, kể cả khi dự án có cấu hình hỗ trợ hai nền tảng. Mỗi nền tảng cần chạy riêng các nhánh quyền, tải ảnh, xem trước, chia sẻ và xóa vì hộp hệ thống và khả năng API khác nhau. Ghi phiên bản OS và các trường hợp không áp dụng trong biên bản.

Về khả năng đọc và thao tác, cần kiểm cỡ chữ mặc định/lớn, sáng/tối, màn nhỏ, cuộn nội dung và hộp xác nhận. Các nút nguy hiểm và nút Hủy phải nhìn thấy, chạm được và phân biệt trạng thái bận/vô hiệu hóa. Vùng dock che nút trong A15/A16 là dấu hiệu cần tái hiện với kích thước thực, chưa đủ để kết luận lỗi trên mọi thiết bị nhưng không nên bỏ qua khi nghiệm thu.

5.7. Tổng hợp kết quả quan sát và giới hạn kiểm chứng

5.7.1. Những điều bộ ảnh thực sự thể hiện

| Nội dung | Có thể nhận xét | Chưa được chứng minh |

| Giới thiệu và quyền | Có các trang giới thiệu, hộp quyền và nút cấp quyền/mở cài đặt. | Toàn bộ chuyển tiếp, chặn suy luận khi từ chối và cấp lại không tạo phiên trùng. |

| Quyền giới hạn | Có dấu chọn trên Cài đặt và thông báo phạm vi trong thư viện/công cụ. | Mỗi ID kết quả đều nằm trong tập quyền và được làm mới sau mọi thay đổi. |

| Tiến trình quét | Có số ảnh, phần trăm, các công đoạn, nhóm đang xuất hiện và nút dừng/tiếp tục. | Thời gian, dừng có hiệu lực, hủy không cập nhật muộn và xử lý lỗi ảnh đúng ID. |

| Thư viện và bảo vệ | Có nhóm, thông tin so sánh, lựa chọn dọn và nhãn bảo vệ/giữ. | Mọi đường dọn lọc đúng ID, xóa một phần an toàn và bảo vệ được lưu qua mọi vòng đời. |

| Công cụ mới | A38 ghi video 0 mục trong phạm vi; A39 có danh sách 9 ảnh màn hình và nút thao tác. | Xem trước video có dữ liệu, phân loại mọi ảnh màn hình đúng, chọn/bảo vệ/xóa trong công cụ đạt toàn bộ. |

| Bộ nhớ và CSV | Có số liệu hiển thị và nút xuất báo cáo. | Dung lượng đã giải phóng, cấu trúc/nội dung tệp thực và các nhánh chia sẻ. |

| Chất lượng và hiệu năng | Có ví dụ ảnh nhóm để xây dựng ca và thảo luận. | Precision/recall, thời gian, RAM, chạy nền hoặc ngưỡng chất lượng đã nghiệm thu. |

5.7.2. Trạng thái của 50 ca trong chương

Có 50 ca được đặc tả, gồm 41 mã kỹ thuật được giữ từ bộ trước và chín ca bổ sung cho các luồng hiển thị trong ảnh. Trong đó 17 ca có ảnh chụp giao diện liên quan; 33 ca còn lại có sơ đồ điều kiện và điểm kiểm tra. Các ca có nhiều hình vẫn chỉ là một ca; hai ảnh lặp A28/A30 và A29/A31 không làm tăng số lần chạy.

Đây là số lượng nội dung kiểm thử đã được viết, không là số ca đã đạt. Chưa có biên bản chạy đầy đủ cho toàn bộ các ca để nghiệm thu, nên không tính tỷ lệ pass/fail hoặc phần trăm hoàn thành tính năng. Khi có kết quả thực thi, cập nhật cột thực tế, mã bằng chứng và kết luận theo từng lần chạy; không đổi kết quả mong đợi để khớp hành vi sai.

5.7.3. Ưu điểm, rủi ro và thứ tự kiểm tiếp

Ở mức giao diện quan sát được, Cleanify đã thể hiện một luồng dễ nhận biết: xin quyền, theo dõi quét, xem nhóm, chọn và bảo vệ. Những thông báo mới nêu phạm vi quyền giúp giảm hiểu nhầm rằng ứng dụng luôn nhìn thấy toàn thư viện. Thông tin so sánh theo nhóm tạo điều kiện cho người dùng xem nội dung trước khi quyết định.

Giới hạn chính của bằng chứng là ảnh rời không nối được hành động với kết quả và thiếu danh sách ID. Rủi ro cần ưu tiên nằm ở các thao tác ảnh hưởng dữ liệu: giữ/bảo vệ xuyên đường dọn, phản hồi xóa rỗng/một phần, xóa sau phục hồi phiên và thay quyền. Các ca này nên qua nguồn giả trước, sau đó mới kiểm bộ ảnh thật được cho phép. Tiếp theo là lỗi ảnh/cache, nhất quán phiên và chất lượng nhóm trên tập độc lập; hiệu năng và tương thích được đo trên máy mục tiêu khi baseline đã ổn định.

Đối với chức năng mới, cần thu thêm ảnh hoặc video của danh sách video có dữ liệu, xem trước đúng mục, trạng thái chọn/bảo vệ ảnh màn hình và tệp CSV mở được. Đối với quét tự động, cần log đăng ký lịch và thời điểm tác vụ theo điều kiện thật. Những việc này là yêu cầu thu bằng chứng để đánh giá, không phải xác nhận đã triển khai hoặc phê duyệt bổ sung kiến trúc.

5.8. Tổng kết chương

Chương đã nối cách dùng Cleanify với cách kiểm tính đúng: người dùng bắt đầu từ quyền truy cập, theo dõi một phiên quét, xem từng nhóm, giữ ảnh có giá trị và chỉ yêu cầu dọn sau khi đối chiếu lựa chọn. Những khái niệm như phạm vi giới hạn, ảnh giữ, bảo vệ, độ tương đồng, cache và kết quả xóa được giải thích để người chưa biết dự án vẫn có thể đọc test case và hiểu điều cần xác minh.

Bộ 50 ca có thao tác, điểm kiểm tra và hình tại chỗ giúp tổ chức thực nghiệm và ghi kết quả nhất quán. Ảnh chụp được giữ đúng nội dung, sơ đồ được tách rõ khỏi bằng chứng thực thi. Với dữ liệu hiện có chỉ có thể kết luận các trạng thái giao diện đã xuất hiện; độ chính xác, tốc độ, độ ổn định và an toàn xóa cần các lần chạy có kiểm soát được mô tả trong chương. Kết luận nghiệm thu chỉ được đưa ra khi có đầu ra kiểm thử đầy đủ theo từng ca.