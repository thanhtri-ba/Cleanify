import 'package:flutter/services.dart';

/// Dung lượng máy, hỏi qua kênh native đã có sẵn của app.
///
/// Phía Swift trả về `volumeTotalCapacity` và
/// `volumeAvailableCapacityForImportantUsage` — con số thứ hai là thứ iOS hiện
/// trong Cài đặt, luôn lớn hơn dung lượng trống "thô" vì nó tính cả phần hệ
/// thống sẽ tự dọn khi cần.
class DeviceStorage {
  const DeviceStorage._();

  static const _ch = MethodChannel('cleanify_new/vision');

  /// Null khi không hỏi được (máy ảo, Android, hoặc kênh chưa cài).
  static Future<({int total, int free})?> read() async {
    try {
      final r = await _ch.invokeMapMethod<String, int>('storage');
      final total = r?['total'];
      final free = r?['free'];
      if (total == null || free == null || total <= 0) return null;
      return (total: total, free: free);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
