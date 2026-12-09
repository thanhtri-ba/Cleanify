import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

/// Chế độ giao diện của trang chủ và màn quét: theo hệ thống, luôn sáng hoặc luôn tối.
/// Lưu bằng một file nhỏ trong thư mục dữ liệu app (không cần thêm thư viện mới).
///
/// Mặc định là SÁNG, không phải theo hệ thống: cả bộ màu giấy của app (nền
/// #F8F4EB, chữ #242522, ba tấm tranh màn chào) được vẽ cho nền sáng, nên máy
/// đang để chế độ tối mà mở app lần đầu là ra một giao diện chưa ai ngắm tới.
/// Người dùng vẫn đổi sang Tối hoặc Tự động được trong Cài đặt, và lựa chọn đó
/// ghi xuống file nên lần mở sau vẫn giữ.
class Appearance {
  Appearance._();
  static final ValueNotifier<ThemeMode> mode = ValueNotifier(ThemeMode.light);

  static Future<File?> _file() async {
    try {
      final d = await getApplicationSupportDirectory();
      return File('${d.path}/appearance.txt');
    } catch (_) {
      return null; // Môi trường test không có path_provider.
    }
  }

  static Future<void> load() async {
    try {
      final f = await _file();
      if (f == null || !await f.exists()) return;
      final v = (await f.readAsString()).trim();
      mode.value = ThemeMode.values.firstWhere(
        (m) => m.name == v,
        orElse: () => ThemeMode.light,
      );
    } catch (_) {}
  }

  static Future<void> set(ThemeMode m) async {
    mode.value = m;
    try {
      final f = await _file();
      await f?.writeAsString(m.name);
    } catch (_) {}
  }

  /// Tự động -> Sáng -> Tối -> Tự động.
  static ThemeMode next(ThemeMode m) => switch (m) {
    ThemeMode.system => ThemeMode.light,
    ThemeMode.light => ThemeMode.dark,
    ThemeMode.dark => ThemeMode.system,
  };

  static String label(ThemeMode m) => switch (m) {
    ThemeMode.system => 'Tự động',
    ThemeMode.light => 'Sáng',
    ThemeMode.dark => 'Tối',
  };
}
