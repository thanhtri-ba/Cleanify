# Bộ sơ đồ Chương 1 — Tổng quan đề tài

Bộ hình minh họa khái niệm và thiết kế nghiên cứu theo nội dung đã trao đổi. Không mô tả giao diện hoặc kiến trúc triển khai của Cleanify; không chứa kết quả thực nghiệm giả định.

Mỗi hình có PNG 2120 × 950 pixel và SVG vector có chữ chỉnh sửa được. PNG có metadata 300 dpi; có thể chèn rộng 14–15 cm trong Word. SVG phù hợp khi cần giữ nét ở kích thước lớn. Các hình chỉ chứa nội dung sơ đồ; không có số hình, tiêu đề, mô tả, ghi chú hoặc đường kẻ ở đầu và cuối ảnh. Chú thích hình đặt riêng bằng Insert Caption trong Word.

| Hình | Mục đặt | Chú thích đề xuất |
| --- | --- | --- |
| 1.1 | 1.1, sau đoạn mô tả ảnh chụp liên tiếp, sao chép và chỉnh sửa | Bối cảnh hình thành nhu cầu rà soát thư viện ảnh |
| 1.2 | 1.1, sau đoạn phân biệt các dạng giống nhau | Phân biệt ảnh trùng dữ liệu, gần trùng thị giác và tương đồng ngữ nghĩa |
| 1.3 | 1.1, sau phần khảo sát các hướng kỹ thuật | Tổng quan các hướng tiếp cận phát hiện ảnh liên quan |
| 1.4 | 1.2, sau phần mô tả đầu vào và đầu ra | Mô hình tổng quát bài toán phát hiện ảnh tương đồng |
| 1.5 | 1.4, sau phần phạm vi chức năng | Ranh giới và phạm vi nghiên cứu của đề tài |
| 1.6 | 1.5, sau phần giới thiệu phương pháp | Quy trình nghiên cứu và đánh giá thực nghiệm |

Nguồn cho hình tự xây dựng: “Nguồn: Nhóm thực hiện, tổng hợp theo phạm vi nghiên cứu.” Chỉ dùng cách ghi này sau khi nhóm kiểm tra, tiếp nhận và thống nhất nội dung. Với Hình 1.3, bổ sung trích dẫn tài liệu kỹ thuật bên dưới hoặc trong đoạn dẫn.

## Tài liệu đối chiếu cho Hình 1.3

- [pHash — mô tả băm cảm nhận](https://phash.org/docs/howto.html).
- [CLIP — mục tiêu học ảnh và văn bản](https://openai.com/index/clip/).
- [DINOv2 — bài báo](https://arxiv.org/abs/2304.07193).
- [DINOv3 — trang nghiên cứu](https://ai.meta.com/research/dinov3/).

Các tên mô hình là ví dụ khảo sát, không phải tuyên bố đã thực nghiệm. Các nhánh trong Hình 1.2 là những cách phân biệt theo mục tiêu đánh giá và có thể giao nhau. Nén/cắt không phải lúc nào cũng được xem là gần trùng: cần xác định mức biến đổi trong tiêu chí dữ liệu. Hash tệp là công cụ kiểm tra bản sao; nếu cần xác nhận tuyệt đối có thể đối chiếu byte sau bước lọc hash.

## Chỉnh sửa và xuất lại

`build_diagrams.py` sinh đồng thời PNG và SVG từ cùng tọa độ, nội dung. Dùng Python có Pillow và font Arial trên macOS. Các hình phải được mở kiểm tra lại sau khi thay đổi nội dung.
