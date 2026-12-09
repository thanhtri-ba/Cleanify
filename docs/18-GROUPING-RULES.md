# 18 — Quy tắc gom ảnh và dọn ảnh

## Mục đích và phạm vi

Ghi luật từ mã đang dùng, tách cấu hình thư viện, cấu hình dịch vụ và nhãn UI. Chưa xác nhận độ chính xác của thuật toán bằng một lần chạy mới.

## Thuật ngữ

- **Trùng hoàn toàn:** đề xuất chỉ dùng cho ảnh có nội dung file giống từng byte, được xác minh bằng content hash thích hợp.
- **Gần trùng / tương tự:** có bằng chứng hình ảnh hoặc thời gian; không đồng nghĩa được phép xóa tự động.
- **Cosine:** độ tương đồng vector, không phải xác suất hai ảnh là bản sao.
- **dHash:** perceptual hash trong `PhotoFeatures`; không đồng nhất với PDQ được nhắc trong một số comment cũ.

## Đường chạy đã truy vết

`ScanService.quet()` xin quyền, chặn khi số ảnh vượt 2.000, nạp `DinoEmbedder(useDinoV2: true)`, tái sử dụng cache, lấy thumbnail và Vision trên iOS, rồi tính đặc trưng ảnh chưa có cache. `_gomLai()` chạy `groupPhotosWithReport` trong isolate và dựng `DuplicateGroup` từ kết quả. Ảnh lỗi có thể bị bỏ theo lô; đọc kết quả cần xét số ảnh không đọc được.

Không thấy bước tính content SHA-256 trong `ScanService.quet()` đã đọc. Test `grouping_test.dart` có thể cung cấp `contentHash` trực tiếp, nên test hash của lõi không chứng minh ứng dụng đã tính hash trong luồng thực tế.

## Giá trị cấu hình hiện tại

| Tín hiệu | Mặc định `GroupingConfig` | Khác biệt / chú ý |
| --- | --- | --- |
| Nối ảnh camera liền thời gian | Gap 15 giây, cosine 0,65 | `ScanService.cauHinh` còn áp dụng `nguongMoi` theo mức đang chọn |
| Ảnh màn hình liền thời gian | Gap 30 giây, sàn cosine 0,50 | Không diễn giải là chỉ xét thời gian |
| Phanh trung bình | `meanGuard = 0,55` | Ngăn nối lan giữa cụm |
| Sàn thành viên | `memberFloor = 0,65` | Cắt theo tâm nhóm; ảnh màn hình có ngoại lệ trong `_prune` |
| So cặp ngoài loạt | `anyTimeCosine = 0,94`, cửa sổ 1 giờ | Nền iOS khởi tạo mức 0,90 trước điều chỉnh mức người dùng |
| So cặp rất mạnh | `anyTimeStrongCosine = 0,99` | Có nhánh không giới hạn thời gian; vẫn đọc các gate tại code |
| Giới hạn độ dài loạt | `maxSpan = 10 phút` | Áp dụng tùy nhánh join |
| dHash ảnh màn hình | Khoảng cách 20 bit | Còn có các điều kiện trong screenshotPass |
| Vision | Bật, giới hạn 1,10 | Không chặn theo tín hiệu này khi thiếu vector theo logic hiện tại |
| Số ảnh xét toàn cặp | `exhaustiveLimit = 2000` | Cùng mức chặn hiện tại của dịch vụ |

`SimilarLevel` khai báo Chặt 0,90, Vừa 0,80, Rộng 0,65; `kDefaultSimilarTol = 0,80`. Đây là ngưỡng/nhãn và đầu vào điều chỉnh, không thay thế toàn bộ cấu hình gom. `datNguong()` có thể gọi gom lại trên đặc trưng đã có, khác với chỉ lọc hiển thị như một số comment mô tả.

## Ảnh xoay

`thuXoayAnhLe = true`, `nguongXoay = 0,85`. Có bước thử góc xoay cho ảnh lẻ và có thể thêm ảnh trực tiếp vào nhóm khớp sau khi gom lại. Đây là ngoại lệ quan trọng đối với phanh nhóm; cần đánh giá hồi quy bằng ảnh xoay và ảnh khác cảnh, không khẳng định mọi thành viên luôn thỏa cùng luật join.

## An toàn xóa

`ScanService.xoa()` mặc định bỏ ảnh yêu thích khi `baoVeYeuThich` bật, gọi `PhotoManager.editor.deleteWithIds`, rồi cập nhật theo danh sách trả về. Hàm này chưa trực tiếp lọc `anhBaoVe` trong đoạn đã đọc; cần kiểm mọi caller/UI bảo đảm danh sách bảo vệ không bị gửi xuống. Không coi comment “không bao giờ bị xóa” là bằng chứng kiểm thử.

Các tiêu chí trước khi triển khai thay ngưỡng: tập nhãn tách biệt, số đo trước/sau theo nền tảng, tập ảnh màn hình/camera/xoay/chỉnh sửa và kiểm tra xóa độc lập. Xem [chất lượng](29-QUALITY-AND-ACCEPTANCE.md) và [issues](44-KNOWN-ISSUES.md).

## Phân tích thuật toán theo thứ tự thực thi

### G-01 — Đồng bộ dữ liệu đầu vào

`_anh[i]` phải tương ứng `_dacTrung[i]`; `dungNhom()` dùng cùng chỉ số cho asset và feature. Sai thứ tự có thể hiển thị hoặc xóa ảnh khác với ảnh đã được so sánh. Đây là invariant cần giữ khi sửa pipeline chạy song song.

Một `PhotoFeatures` gồm ID, thời gian, screenshot, embedding, visual, perceptualHash và contentHash tùy chọn. Embedding rỗng/khác chiều làm `embeddingCosine()` trả -1. Vision thiếu hoặc khác chiều được `visionOk()` cho qua, không coi đó là đã vượt kiểm tra Vision.

### G-02 — Ưu tiên hợp nhất theo contentHash

`_Run.group()` đọc các contentHash khác null/rỗng và hợp nhất ID có cùng chuỗi hash trước các bước khác. Nhánh này không dùng cửa sổ thời gian, cờ screenshot hoặc `join()` với meanGuard. Tuy nhiên nhóm tạo ra vẫn đi qua giai đoạn kết quả và `_prune`; không nên suy rằng mọi ảnh cùng hash luôn chắc chắn xuất hiện cùng nhóm cuối nếu đặc trưng đưa vào bất thường.

Ví dụ input thử có A/B cùng hash, A là camera và B là screenshot: nhánh hash có thể hợp nhất. Đây là khả năng của lõi nhận hash, chưa chứng minh scanner hiện tạo hash. Trường `contentHash` trong cache encoder hiện không được ghi nên không thể kỳ vọng cold/warm scan khôi phục hash từ file này.

### G-03 — Nối ảnh kề nhau theo thời gian

1. Sắp **toàn bộ** chỉ số theo `taken` tăng dần, tie-break theo chỉ số.
2. Chỉ xét hai phần tử kề nhau của danh sách này.
3. Nếu cờ screenshot khác nhau, bỏ cặp.
4. Camera: gap ≤ sessionGap, cosine ≥ sessionCosine, Vision đạt nếu áp dụng, rồi join có meanGuard và maxSpan.
5. Screenshot: gap ≤ screenshotGap, cosine ≥ screenshotSessionCosine, rồi join có maxSpan nhưng bỏ meanGuard.

Chi tiết quan trọng: chưa phải “tách camera rồi nối hai camera kề nhau”. Nếu A(camera), X(screenshot), B(camera) nằm xen về thời gian, vòng này xét A-X và X-B rồi bỏ cả hai. A-B có thể vẫn vào cùng nhóm bởi nhánh so cặp, nhưng không được coi đã qua luật chuỗi.

**Ví dụ số:** A ở 10:00:00, B ở 10:00:10, cosine 0,72. Với `GroupingConfig` mặc định 0,65, cặp có thể qua sàn; với dịch vụ mặc định `nguong = 0,80` được `nguongMoi` gán vào sessionCosine, cặp không qua sàn. Không dùng test trực tiếp default config để kết luận dịch vụ có cùng hành vi.

### G-04 — Phanh nhập cụm

Khi nhập cụm L và R, `join()` tính:

```text
mean_cross = sum(cos(x,y) for x in L for y in R) / (|L| * |R|)
```

Nếu bật checkMean và mean_cross < meanGuard thì không nhập. Khi limitSpan bật, khoảng từ ảnh sớm nhất đến muộn nhất của cụm hợp nhất không được vượt maxSpan. Một cặp rất giống chưa đủ chứng minh hai cụm được nhập.

Ví dụ L=[A,B], R=[C], cos(A,C)=0,20, cos(B,C)=0,80: mean_cross=0,50, thấp hơn 0,55 nên bị chặn dù B-C cao. Ví dụ này chỉ minh họa phép kiểm, không phải số đo ảnh thật.

### G-05 — So mọi cặp camera

`pairPass(camera, anyTimeCosine)` bỏ cả pass khi số camera vượt exhaustiveLimit. Với mỗi cặp: qua sàn cosine; nếu cosine dưới anyTimeStrongCosine thì phải trong anyTimeWindow; qua Vision; sau đó join có meanGuard nhưng **không kiểm maxSpan**.

| Cosine / thời gian minh họa | Android mặc định nền | iOS mặc định nền trước ngưỡng người dùng |
| --- | --- | --- |
| 0,92, lệch 20 phút | Không qua sàn 0,94 | Qua sàn 0,90; còn phải qua Vision/join |
| 0,96, lệch 2 giờ | Không qua cửa sổ 1 giờ | Không qua cửa sổ 1 giờ |
| 0,995, lệch 2 ngày | Có thể qua kiểm thời gian | Có thể qua kiểm thời gian; vẫn có Vision |

“Có thể” vì điều kiện cụm và prune còn áp dụng. Không diễn giải 0,995 thành xác suất 99,5% ảnh trùng.

### G-06 — So cặp screenshot và cứu cờ phân loại

Hai screenshot có dHash đều không rỗng: dùng khoảng cách bit ≤ 20, bỏ meanGuard, không giới hạn thời gian. Nếu thiếu hash một trong hai: dùng cosine ≥ 0,88 và giữ meanGuard. Nhánh này không gọi Vision gate trong code đã đọc.

Sau đó `nhapCheoCo()` xét cặp có cờ screenshot khác nhau khi tổng n không vượt exhaustiveLimit; yêu cầu cosine ≥ 0,99 và Vision đạt, rồi join có meanGuard, không giới hạn span. Vì có nhánh này, phát biểu “camera và screenshot không bao giờ chung nhóm” là sai với code hiện tại.

### G-07 — Cắt thành viên và sắp kết quả

`_prune()` với nhóm camera tính tâm vector từ các embedding, chuẩn hóa tâm, bỏ ảnh có dot với tâm < memberFloor. Lặp tối đa 3 lượt vì tâm thay đổi sau mỗi lần bỏ. Nếu cờ của phần tử đầu nhóm là screenshot thì bỏ qua prune. Nhóm dưới hai ảnh không được trả về.

Lõi sắp thành viên theo thời gian và nhóm theo số thành viên. `dungNhom()` lại sắp để chọn đại diện: diện tích pixel giảm dần, thời gian tăng dần. Vì vậy ảnh đầu nhóm trên UI không nhất thiết là ảnh đầu nhóm theo thời gian từ lõi.

### G-08 — Dựng metadata cho UI và điểm nghẽn exact

Trong `cosine_index.dart::dungNhom`:

- `similarity` là cosine với đại diện nhân 100; `byModel = true`.
- `modelCosine` giữ cosine, `pdqHamming = null`.
- `exact = (m != rep && hash != null && hash == repHash)`.
- Nhóm được tạo bằng `DuplicateGroup(items)` nên `kind` nhận mặc định `duplicate`, kể cả nhóm được tạo từ luật tương tự.

**Hệ quả có thể suy trực tiếp:** đại diện luôn `exact = false`. Trong khi `DuplicateGroup.allExact` yêu cầu mọi item exact. Vì vậy các nhóm dựng qua hàm này không đạt allExact, kể cả khi các thành viên còn lại có hash trùng. `ScanService.nhomTrungTuyetDoi` dựa vào allExact, nên cần xác minh/sửa hợp đồng này trước khi nghiệm thu “Dọn an toàn”. Đây là kết luận đọc biểu thức; chưa có lần chạy mới chứng minh UX trên thiết bị.

### G-09 — Sau gom còn có ngoại lệ ảnh xoay

Không coi kết quả `_Run.group()` là kết quả cuối cùng của dịch vụ. `_suaAnhChupXoay()` có thể thay embedding và thêm ảnh trực tiếp vào nhóm khớp. Mỗi báo cáo chất lượng phải ghi có bật `thuXoayAnhLe` không; evaluator dùng đặc trưng có sẵn không tự mô phỏng toàn bộ đường đọc ảnh và thử xoay trên thiết bị.

## Bộ tình huống hồi quy bắt buộc khi đổi luật

| ID | Dữ liệu dựng | Cần kiểm |
| --- | --- | --- |
| GR-01 | A-B mạnh, B-C mạnh, A-C yếu | Mean guard và prune ngăn nối lan theo đúng config |
| GR-02 | Camera/screenshot xen thời gian | Luật kề toàn danh sách và nhánh cứu chéo cờ |
| GR-03 | Screenshot dHash khớp nhưng cosine thấp | Đi nhánh hash; không vô tình ép meanGuard |
| GR-04 | Screenshot thiếu dHash | Dùng fallback cosine và meanGuard |
| GR-05 | Cosine ngay dưới/bằng/trên các sàn | So sánh biên `<` và `<=` đúng |
| GR-06 | Vision thiếu một bên, khác chiều, vượt limit | Phân biệt bỏ gate và gate thực sự đạt |
| GR-07 | Cùng contentHash nhưng đại diện exact=false | Kiểm mapping metadata và allExact |
| GR-08 | Ảnh xoay chỉ giống một thành viên | Kiểm tác động của thêm trực tiếp sau prune |
| GR-09 | Cùng input, default config và service normal | Không coi hai cấu hình là đồng nhất |

Đặc tả này mô tả code hiện tại; chưa thay các ngưỡng hoặc quyết định nhánh nào nên giữ. Kết luận thiết kế cần baseline và phê duyệt theo [kế hoạch](37-IMPLEMENTATION-PLAN.md).
