# Cleanify — Visual assets cho README

## Mục đích

Bộ hình phục vụ trang giới thiệu repository, cập nhật ngày 09/12/2026. Xem [README chính](../../../README.md). Lần thiết kế này không thay launcher icon, model hoặc giao diện native của ứng dụng.

## Danh mục và nguồn

| Tài nguyên | Nguồn / cách tạo |
| --- | --- |
| `cleanify-poster-v3.png` | Poster thương hiệu tạo bằng công cụ built-in imagegen; thiết kế minh họa, không phải ảnh sản phẩm thực tế |
| `poster-prompt.txt` | Prompt đầy đủ dùng tạo poster; chế độ built-in, không dùng CLI/API key |
| `cleanify-wordmark-light-v3.svg`, `cleanify-wordmark-dark-v3.svg` | Wordmark nền sáng/tối, monogram CF góc cạnh theo ảnh logo mới nhất người dùng chọn |
| `cleanify-app-icon-v3.svg` | Icon CF góc cạnh thống nhất theo lựa chọn mới nhất của người dùng |
| `badge-*.svg` | Badge local: version, Flutter, nền tảng, DINOv2, experimental; không phụ thuộc dịch vụ ảnh ngoài |
| `screens/*.png` | Chụp màn từ HTML web trong repository bằng Chrome headless; không phải screenshot Flutter native |
| `cleanify-ui-showcase.png` | Bố cục 4 màn trang chủ, thư viện, bộ nhớ, cài đặt |
| `cleanify-themes.png` | Bố cục sáng/tối từ hai screenshot trang chủ |
| `cleanify-models.png` | Minh họa các tín hiệu thực tế: DINOv2, Apple Vision, dHash/thời gian |
| `cleanify-brand-kit-v3.png` | Bảng nhận diện với icon, wordmark và màu sắc |
| Các file `.html` cùng tên | Nguồn bố cục chỉnh sửa được để xuất lại PNG |

SVG CF dùng mẫu góc cạnh theo ảnh người dùng chọn; poster được chỉnh đồng bộ biểu tượng. Màu biểu tượng trắng ngà trên đen than; chữ đen than cho bản nền ngà và chữ ngà cho bản nền tối. Mỗi wordmark có nền riêng để tránh chữ sáng mất tương phản khi mở trên trang trắng. Không dùng ảnh Immich hoặc logo của Immich trong bộ tài nguyên Cleanify.

## Quy cách thiết kế

- Nền giấy: `#F4ECDF`; màu chữ: `#252622`; đường chia: `#DED5C6`; điểm nhấn sage cho hình giới thiệu: `#879779`.
- Typography bảng hình: font hệ thống có hỗ trợ tiếng Việt, fallback Helvetica/Arial.
- Screens: viewport 390 × 844 ở device scale 2, PNG 780 × 1688.
- Showcase: 1600 × 1130; themes: 1600 × 980; models: 1600 × 1050; brand kit: 1600 × 900.
- Wordmark nền sáng có nền giấy ngà, wordmark nền tối có nền than; README chọn qua `<picture>`, cả hai vẫn đọc được khi mở độc lập.
- Các số trong screenshot là trạng thái preview lúc chụp. Không dùng chúng làm báo cáo hiệu năng/độ chính xác.

## Chụp và xuất lại

Nguồn màn là `sites/cleanify-web/dist/index.html`. Bản capture tạm đã bỏ toolbar ngoài điện thoại, tắt intro/animation và mở đúng màn qua biến điều hướng nội bộ trong bản sao tạm; không sửa file ứng dụng gốc. Bảy màn đã chụp: home light/dark, thư viện, bộ nhớ, cài đặt, cá nhân hóa và nhóm.

HTML board dùng đường dẫn tương đối tới SVG và screenshot bên cạnh. Mở trực tiếp bằng trình duyệt để kiểm bố cục. Khi xuất PNG, dùng viewport đúng kích thước trong bảng trên và device scale 1; đợi ảnh/font tải xong. Ví dụ trên macOS, từ gốc repository:

```bash
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --headless --disable-gpu --hide-scrollbars \
  --allow-file-access-from-files \
  --force-device-scale-factor=1 --window-size=1600,1130 \
  --virtual-time-budget=3000 \
  --screenshot="$PWD/docs/assets/readme/cleanify-ui-showcase.png" \
  "file://$PWD/docs/assets/readme/cleanify-ui-showcase.html"
```

Đối với screenshot native trong tương lai: chạy đúng build trên thiết bị, ghi platform/version và thay nhãn UI preview sau khi thay ảnh tương ứng. Không gắn store badge, trạng thái CI pass, Discord hoặc giấy phép nếu repository chưa có bằng chứng đó.

## Kiểm tra đã thực hiện

Đã mở xem poster và cả bốn board PNG; kiểm tra chữ tiếng Việt, tràn bố cục, nội dung hình và tham chiếu local. README có alt text, badge local và link tài liệu. Chưa kiểm hiển thị trên trang GitHub đã push; bộ hình và README mới chỉ nằm trong working tree.

## Chỉnh logo theo phản hồi

Theo yêu cầu mới nhất, dùng CF góc cạnh làm bản chuẩn và đồng bộ icon, wordmark, brand board, poster. Xem `cleanify-logo-preview-v3.png` và `cleanify-logo-preview.html` để so hai bảng màu. Chưa thay launcher icon native hoặc tài nguyên branding đang dùng trong app.

## Bản chuẩn mới nhất

Các file `*-v3.svg` và `*-v3.png` được README tham chiếu để tránh cache hình cũ. Logo chuẩn là CF góc cạnh, icon nền đen bo góc; màu chữ theo nền tương ứng. Poster được sửa bằng built-in imagegen, prompt sửa lưu tại `poster-logo-edit-prompt.txt`. Các file không hậu tố được giữ đồng bộ để liên kết cũ vẫn hoạt động.
