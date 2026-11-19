import 'dart:io' show Platform;

import 'package:flutter/services.dart';

/// Cờ "ảnh này là ảnh chụp màn hình" cho Android, suy ra từ MediaStore.
///
/// iOS không cần hàm này: PHAsset có bit subtype riêng
/// (PHAssetMediaSubtypePhotoScreenshot), `isScreenshotAsset` đọc thẳng.
/// Android không có cột nào tương đương — `MediaStore.MediaColumns` chỉ có
/// IS_DOWNLOAD / IS_DRM / IS_FAVORITE / IS_PENDING / IS_TRASHED — nên phía
/// Kotlin phải suy từ ba tín hiệu (thư mục, EXIF máy ảnh, cỡ màn hình).
///
/// Chỉ đoán theo đường dẫn là không đủ: ảnh chụp màn hình tải lại từ mạng nằm
/// trong `Download/` nên mất dấu, rồi bị so bằng cosine — mà hai ảnh màn hình
/// khác nội dung vẫn cho cosine 0,99 và gom nhầm vào một nhóm.
///
/// Trả về map id -> bool, chỉ chứa những id đọc được. Rỗng trên iOS, trên máy
/// ảo, hoặc khi kênh lỗi; chỗ gọi phải rơi về `isScreenshotAsset`.
Future<Map<String, bool>> coPhaiAnhManHinh(List<String> ids) async {
  if (!Platform.isAndroid || ids.isEmpty) return const {};
  try {
    return await _kenh.invokeMapMethod<String, bool>('screenshotFlags', ids) ??
        const {};
  } on PlatformException {
    return const {};
  } on MissingPluginException {
    return const {};
  }
}

const _kenh = MethodChannel('cleanify_new/vision');
