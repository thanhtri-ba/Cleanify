# tool/eval_grouping.dart

Đo hàm gom ảnh ngoài thiết bị, trên đặc trưng đã được trích sẵn.

```bash
dart run tool/eval_grouping.dart dump.json                   # so luật cũ với mặc định hiện tại
dart run tool/eval_grouping.dart dump.json --grid             # dò ngưỡng cho ảnh camera
dart run tool/eval_grouping.dart dump.json --grid-screenshots # dò ngưỡng cho ảnh màn hình
```

## Định dạng dump.json

```json
{
  "photos": [
    {
      "id": "ID ảnh trong PhotoKit hoặc tên file",
      "taken": "2026-01-02T03:04:05Z",
      "screenshot": false,
      "hash": null,
      "embedding": [384 số, class token DINOv2 đã L2-normalize],
      "visual": [N số, feature print của Apple Vision]
    }
  ],
  "reference": [["id1", "id2"], ["id3", "id4", "id5"]]
}
```

* `reference` là các nhóm đã duyệt bằng tay. Ảnh không nằm trong nhóm nào thì
  không cần liệt kê, chúng được coi là ảnh đứng riêng.
* `hash` là SHA-256 của file gốc nếu có; để `null` khi chưa tính.
* `visual` phải được trích cùng một cách với app (cùng độ phân giải ảnh đưa vào
  Vision và cùng `revision` của `VNGenerateImageFeaturePrintRequest`), nếu không
  thì ngưỡng dò được ở đây không dùng được trên máy.

## Cách đọc số đo

Số đo tính theo cặp ảnh, giống cách đã dùng cho bộ 153 ảnh:

* `đúng` là cặp cùng nhóm tham chiếu và được gom cùng nhóm.
* `bỏ sót` là cặp cùng nhóm tham chiếu nhưng không được gom.
* `thêm` là cặp được gom cùng nhóm nhưng không cùng nhóm tham chiếu.

Dò ngưỡng trên chính bộ ảnh đang đo luôn cho con số lạc quan hơn thực tế. Cần
một bộ ảnh thứ hai, không dùng để chọn ngưỡng, để biết kết quả thật.

## Xem README và Contributing bằng tab

```bash
python3 tool/preview_readme.py
```

Cần `markdown-it-py` trong môi trường Python. Mở `docs/assets/readme/preview.html`; chọn các tab README, Contributing, Code of Conduct, Security, Tài liệu, Roadmap, Changelog và Tiến độ. Có thể truyền `--output /đường/dẫn/preview.html`. Nội dung lấy trực tiếp từ các file Markdown nguồn được liệt kê trong `PAGES` của script, không sao chép thủ công. Bản preview có giao diện local; không thay đổi giao diện GitHub hoặc code ứng dụng.
