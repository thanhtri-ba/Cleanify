#!/bin/bash
# Đóng gói bản iOS đã build thành file .ipa chưa ký.
#
# .ipa chỉ là một file zip chứa đúng một thư mục tên Payload, bên trong là
# Runner.app. Không có gì bí ẩn, nên không cần Xcode cho bước này.
#
# File ra KHÔNG có chữ ký. Người nhận tự ký bằng Apple ID của họ qua
# Sideloadly hoặc AltStore; mỗi lần ký dùng được 7 ngày, hết hạn thì ký lại
# chính file này, không phải build lại.
#
# Dùng:
#   flutter build ios --release --no-codesign
#   bash tool/dong_goi_ipa.sh
set -euo pipefail

GOC="$(cd "$(dirname "$0")/.." && pwd)"
APP="$GOC/build/ios/iphoneos/Runner.app"
RA="$GOC/build/ios/Cleanify.ipa"

if [ ! -d "$APP" ]; then
  echo "Chưa thấy $APP"
  echo "Chạy trước:  flutter build ios --release --no-codesign"
  exit 1
fi

TAM="$(mktemp -d)"
trap 'rm -rf "$TAM"' EXIT

mkdir -p "$TAM/Payload"
cp -R "$APP" "$TAM/Payload/"
rm -f "$RA"
( cd "$TAM" && zip -qry "$RA" Payload )

echo "Xong: $RA"
du -h "$RA" | cut -f1 | sed 's/^/Dung lượng: /'
