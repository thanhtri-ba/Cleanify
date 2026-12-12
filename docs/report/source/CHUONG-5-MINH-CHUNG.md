5.9. Minh chứng giao diện và đối chiếu các lần kiểm tra

Bộ minh chứng gồm 29 ảnh do người dùng cung cấp. Mã E01–E29 giữ thứ tự tệp gửi; thứ tự trình bày được sắp theo luồng sử dụng. Các khung chữ nhật đỏ chỉ vị trí thao tác hoặc vùng kết quả cần đọc, không khẳng định đã ghi nhận cú chạm. Ảnh gốc được giữ nguyên; chỉ thêm lớp đánh dấu, đường dẫn và ghi chú bên cạnh khi trình bày. Nguồn: ảnh chụp ứng dụng Cleanify do người dùng cung cấp; ngày chụp, mẫu thiết bị và phiên bản hệ điều hành chưa được xác nhận.

Phần này bổ sung bằng chứng giao diện cho bộ 41 ca ở mục 5.2.7. Các nhận định chưa có dữ liệu thực nghiệm ở những mục trước được hiểu theo phạm vi kiểm tra mã và thiết kế kịch bản. Ảnh chụp không thay thế biên bản chạy, log hệ thống, danh sách ảnh hoặc kiểm tra dữ liệu sau thao tác. Không tự chuyển trạng thái toàn bộ ca thành đạt chỉ vì có một màn hình phù hợp. Đối chiếu ca: E07/E12 hỗ trợ TC-PERM-01 và TC-PERM-03 ở mức trạng thái thiếu quyền; E08–E11 hỗ trợ TC-SCAN-04 ở mức giao diện; E17–E18 hỗ trợ TC-GROUP-03 ở mức đổi cấu hình; E19 hỗ trợ TC-DELETE-01 ở mức nhãn bảo vệ; E24–E29 hỗ trợ TC-UI-01 ở mức chế độ tối. Chưa có bằng chứng đầu vào rỗng để kết luận TC-SCAN-01 đạt.

Quy ước đọc hình: khung đỏ chỉ ô hoặc nút cần chú ý; đường dẫn nối đến ghi chú cùng số ở cột bên phải. Ghi chú phân biệt thao tác theo kịch bản với trạng thái nhìn thấy. Các mẫu thông báo bổ sung ở mục 5.9.11 là thiết kế đề xuất, không phải ảnh chạy thử.

5.9.1. Khởi động và giới thiệu

Thao tác theo kịch bản: mở ứng dụng; tại trang đầu chọn Tiếp tục, xem trang thứ hai rồi chọn Tiếp tục; tại trang cuối chọn Bắt đầu. Kết quả quan sát: E01–E02 là hai khung hình minh họa khởi động; E04, E03 và E05 lần lượt hiển thị ba trang giới thiệu. Có nút Bỏ qua và Quay lại để kiểm tra nhánh điều hướng. Chưa có cặp ảnh đủ chứng minh lần mở thứ hai tự bỏ qua giới thiệu.

Hình 5.8. E01 — Khởi động.

Hình 5.9. E02 — Chuyển cảnh.

Hình 5.10. E04 — Giới thiệu, bước 1.

Hình 5.11. E03 — Giới thiệu, bước 2.

Hình 5.12. E05 — Bắt đầu sử dụng.

5.9.2. Bắt đầu quét và quyền truy cập

Thao tác theo kịch bản: tại E06 chọn Quét ảnh. E07 hiển thị ba lựa chọn Chọn ảnh, Cho phép truy cập đầy đủ và Từ chối. Kết quả quan sát: hộp thoại hệ thống ghi 493 ảnh và 1 video; E12 hiển thị thông báo cần cấp quyền trong Cài đặt. Bộ ảnh không xác nhận chính xác lựa chọn nào dẫn đến E12, vì vậy đây là minh chứng trạng thái thiếu quyền. Cần kiểm riêng ba nhánh cấp đầy đủ, giới hạn và từ chối; số 0 ảnh đã nhập không có nghĩa thư viện thiết bị rỗng.

Hình 5.13. E06 — Bắt đầu quét.

Hình 5.14. E07 — Các nhánh cấp quyền.

Hình 5.15. E12 — Trạng thái thiếu quyền.

5.9.3. Tiến trình, tạm dừng và kết quả đang tìm

Thao tác theo kịch bản: sau khi cấp quyền, chờ quét; chọn Tạm dừng rồi chọn Tiếp tục để kiểm khả năng tiếp tục phiên. Kết quả quan sát: E08 hiển thị 0/494 và 0%; E09 hiển thị 8/494, 2% và 1 nhóm; E10 hiển thị 44/494, 9%, 7 nhóm và nút Tiếp tục; E11 hiển thị 9 nhóm khi cuộn danh sách. Nút Tiếp tục phù hợp trạng thái tạm dừng nhưng chưa đủ chứng minh tiến trình đã tiếp tục đúng từ vị trí cũ. Con số 209 giây là ước lượng còn lại, không phải thời gian quét thực đo. Chưa có ảnh hoàn tất 100% hoặc kết quả của thao tác Hủy.

Hình 5.16. E08 — Tiến trình ban đầu.

Hình 5.17. E09 — Kết quả trong lúc quét.

Hình 5.18. E10 — Tiếp tục phiên quét.

Hình 5.19. E11 — Danh sách nhóm đang tìm.

5.9.4. Thư viện và chọn các bản thừa

Thao tác theo kịch bản: mở Thư viện, chọn Chọn bản thừa; xem số ảnh được chọn và mở một nhóm để kiểm trước khi xóa. Kết quả quan sát: E13 hiển thị 499 ảnh đã quét và 235 bản trùng; E14 hiển thị nút Xóa 235 ảnh, nút Bỏ chọn và các thẻ Đã chọn. E21 bổ sung những nhóm ở phía dưới danh sách. Dòng 68 ảnh và 235 đã chọn cần kiểm lại ý nghĩa đơn vị trước khi sử dụng làm số liệu tổng hợp. Thư viện 499 ảnh khác số 494 trong ảnh tiến trình; chưa có manifest để khẳng định hai bộ ảnh hoàn toàn giống nhau. Không có bằng chứng 235 ảnh đã bị xóa.

Hình 5.20. E13 — Chọn bản thừa.

Hình 5.21. E14 — Danh sách đã chọn.

Hình 5.22. E21 — Nhóm ảnh đã chọn.

5.9.5. Chi tiết nhóm và ảnh giữ lại

Thao tác theo kịch bản: chọn Xem ảnh trùng ở một nhóm; chạm từng ảnh thu nhỏ để so sánh ảnh lớn, dung lượng, độ phân giải và độ giống. Kết quả quan sát: E15 là nhóm 41 có hai ảnh màn hình, E16 là nhóm 40 với hai hình cánh cửa khác nhau, E20 là nhóm 26 có ba ảnh lớp học. Nhãn Giữ lại chỉ ảnh đang được giữ trong từng trạng thái. Các điểm 0,69; 0,90; 0,93 là chỉ số tương đồng hiển thị, không phải xác suất trùng hoặc bằng chứng hai tệp giống từng byte. Thanh điều hướng nổi che một phần nút xóa ở phía dưới các màn chi tiết; đây là vấn đề bố cục nhìn thấy trực tiếp, cần kiểm thao tác trên thiết bị.

Hình 5.23. E15 — Chi tiết nhóm 41.

Hình 5.24. E16 — Chi tiết nhóm 40.

Hình 5.25. E20 — So sánh nhóm ba ảnh.

5.9.6. Thay mức gom nhóm và bảo vệ ảnh

Thao tác theo kịch bản: vào Cài đặt, chuyển độ giống từ Vừa sang Chặt; trở lại thư viện và chọn Bảo vệ trên ảnh cần giữ. Kết quả quan sát: E17 hiển thị Vừa 0,80, E18 hiển thị Chặt 0,90; E19 có nhãn Được bảo vệ và nút Đã bảo vệ trên ảnh đầu. Số bản trùng ở E19 là 188, khác 235 ở E13; chưa đủ dữ liệu để quy toàn bộ chênh lệch cho thay ngưỡng. Cần kiểm riêng ảnh đã bảo vệ có bị loại khỏi danh sách yêu cầu xóa hay không; nhãn giao diện chưa chứng minh chính sách xóa đã được thực thi.

Hình 5.26. E17 — Cấu hình mức vừa.

Hình 5.27. E18 — Cấu hình mức chặt.

Hình 5.28. E19 — Ảnh được bảo vệ.

5.9.7. Tìm kiếm, sắp xếp và thông tin ứng dụng

Thao tác theo kịch bản: mở tùy chọn thư viện, nhập tên ảnh; lần lượt lọc Tất cả, Ảnh trùng, Đã bảo vệ và đổi cách sắp xếp. Kết quả quan sát: E23 có các điều khiển tương ứng, với Tên ảnh A–Z đang được chọn. Chưa có màn kết quả sau tìm hoặc lọc nên chỉ ghi nhận giao diện hiện có. E22 hiển thị DINOv2 Small, ONNX, chạy trên máy và phiên bản 0.1.0. Công tắc Quét tự động bật không phải bằng chứng lịch chạy nền đã hoạt động; mô tả riêng tư trên màn hình cũng chưa thay thế kiểm tra mạng và lưu trữ.

Hình 5.29. E22 — Thông tin mô hình.

Hình 5.30. E23 — Tùy chọn thư viện.

5.9.8. Chế độ tối và công cụ bổ sung

Thao tác theo kịch bản: chọn chế độ tối; mở nút cộng, lần lượt chọn Video lớn và Ảnh màn hình; quay lại trang nhóm ảnh. Kết quả quan sát: E24 hiển thị giao diện tối với 499 ảnh, 235 bản trùng và 342 MB có thể dọn; E25 hiển thị menu công cụ; E26–E27 hiển thị thông báo chưa có nội dung. Đối chiếu lib/main.dart cho thấy hai công cụ hiện dùng _TrangTrong (ISS-10), vì vậy không kết luận rằng ứng dụng đã phân loại chính xác video hoặc ảnh màn hình. E28 là trạng thái trang nhóm ảnh có lời mời quét, chưa chứng minh dữ liệu đầu vào rỗng. Số 342 MB là ước tính có thể dọn, chưa phải dung lượng đã giải phóng.

Hình 5.31. E24 — Trang chủ chế độ tối.

Hình 5.32. E25 — Menu công cụ.

Hình 5.33. E26 — Video lớn.

Hình 5.34. E27 — Ảnh màn hình.

Hình 5.35. E28 — Trang nhóm ảnh.

5.9.9. Bộ nhớ và xuất báo cáo

Thao tác theo kịch bản: mở Bộ nhớ, đọc các chỉ số; chọn Dọn 0,33 GB ảnh trùng để xem bước tiếp theo hoặc chọn Xuất báo cáo CSV để xuất dữ liệu. Kết quả quan sát: E29 hiển thị 78%, 42,4/54,1 GB, phần dọn được 0,33 GB và hai nút chức năng. Không có tệp CSV hoặc ảnh sau thao tác nên chưa xác nhận xuất báo cáo, xóa thành công hay giải phóng dung lượng. Cần làm rõ nguồn và cách diễn giải số tổng thiết bị với chú thích dung lượng ảnh đã nhập trước khi dùng số liệu để đánh giá hiệu quả.

Hình 5.36. E29 — Bộ nhớ và báo cáo.

5.9.10. Kịch bản bổ sung chưa có bằng chứng

Cấp quyền giới hạn

Bước kiểm tra: Chọn Chọn ảnh; cấp một tập ảnh thử xác định; quét; thêm một ảnh vào phạm vi cho phép rồi quét lại.

Kết quả mong đợi và minh chứng: Ứng dụng chỉ đọc ảnh được phép, cập nhật phạm vi đúng và không coi quyền giới hạn là từ chối. Lưu ảnh bộ chọn và hai kết quả cùng manifest.

Hủy quét và quét lại

Bước kiểm tra: Bắt đầu quét bộ ảnh thử; chọn Hủy khi đã xử lý một phần; kiểm tra trạng thái; bắt đầu lần quét mới.

Kết quả mong đợi và minh chứng: Phiên cũ dừng, không cập nhật kết quả muộn; phiên mới có trạng thái nhất quán. Cần ảnh trước/sau Hủy và log phiên.

Xóa có xác nhận, hủy xác nhận và xóa một phần

Bước kiểm tra: Chỉ dùng bộ ảnh thử đã được cho phép; chọn một bản thừa; mở xác nhận rồi hủy; kiểm ảnh vẫn còn. Lần riêng cho phép xóa và đối chiếu danh sách hệ điều hành xác nhận.

Kết quả mong đợi và minh chứng: Hủy không làm mất ảnh. Chỉ ảnh được xác nhận xóa mới bị loại khỏi ứng dụng; giữ ảnh bảo vệ và ảnh chưa xóa. Chưa thực hiện thao tác xóa thật trong tác vụ này.

Duy trì bảo vệ và cấu hình

Bước kiểm tra: Bảo vệ ảnh thử, đổi ngưỡng và chế độ màu; đóng mở ứng dụng; kiểm nhãn, cấu hình và danh sách chọn dọn.

Kết quả mong đợi và minh chứng: Trạng thái được lưu đúng hợp đồng; không kết luận mất bảo vệ chỉ từ hai ảnh khác cấu hình. Cần đối chiếu ID cùng ảnh.

CSV và trường hợp không có kết quả tìm kiếm

Bước kiểm tra: Xuất CSV vào nơi lưu thử; mở tệp, kiểm cột và tổng số dòng; tìm tên không tồn tại; bỏ bộ lọc.

Kết quả mong đợi và minh chứng: CSV mở được, đơn vị và số liệu khớp phiên tương ứng; tìm không thấy có thông báo rõ và bỏ lọc khôi phục danh sách. Lưu tệp xuất thật, không tự tạo tệp giả làm bằng chứng.

Kết luận đối chiếu: bộ ảnh hỗ trợ mô tả giao diện và một số trạng thái chức năng. Chưa đủ cơ sở tính tỷ lệ ca đạt, độ chính xác gom nhóm, thời gian quét, mức tiêu thụ bộ nhớ hoặc hiệu quả giải phóng dung lượng. Các kịch bản bổ sung là kế hoạch kiểm tra thực tế, không phải những lần chạy đã xảy ra.

5.9.11. Thiết kế đề xuất cho các thông báo bổ sung

Bốn thông báo dưới đây được thiết kế bổ sung để làm rõ các nhánh chưa có ảnh thực tế. TB01 áp dụng khi ứng dụng chưa được cấp quyền đọc; TB02 chỉ xuất hiện khi phiên quét đã hoàn tất; TB03 là bước kiểm tra trước khi chuyển sang xác nhận xóa của hệ điều hành; TB04 chỉ áp dụng khi người dùng hủy trước khi gửi yêu cầu xóa. Nhãn minh họa được đặt ngay trên hình để không nhầm với kết quả thực thi.

Mẫu TB03 không thay thế hộp thoại xác nhận của hệ điều hành. Khi triển khai phải hiển thị đúng danh sách và số ảnh được phép xóa, kiểm lại ảnh bảo vệ, xử lý phản hồi rỗng hoặc xóa một phần. TB04 không dùng thông báo giữ nguyên ảnh nếu yêu cầu xóa đã được gửi nhưng chưa xác định kết quả. Các mẫu không bổ sung số lượng hay dung lượng giả.

Hình 5.37. Thiết kế đề xuất TB01 và TB02 cho quyền truy cập và hoàn tất quét.

Hình 5.38. Thiết kế đề xuất TB03 và TB04 cho xác nhận và hủy xóa.