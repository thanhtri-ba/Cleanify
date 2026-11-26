import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/scanner/scan_service.dart';

/// Số liệu của lần quét gần nhất. Lưu xuống máy để mở app lại vẫn thấy;
/// lần quét mới sẽ thay thế hoàn toàn.
class LanQuetData {
  const LanQuetData({
    required this.tong,
    required this.trong,
    required this.bytes,
    required this.baoVe,
    required this.thoiGian,
    this.phien,
  });

  final int tong, trong, bytes, baoVe;
  final DateTime thoiGian;

  /// Ảnh, nhóm và dung lượng của lần quét (xem ScanService.anhChup).
  /// Null với file lưu từ phiên bản cũ: khi đó chỉ còn số liệu.
  final Map<String, dynamic>? phien;

  Map<String, dynamic> toJson() => {
    'tong': tong,
    'trong': trong,
    'bytes': bytes,
    'baoVe': baoVe,
    'thoiGian': thoiGian.toIso8601String(),
    if (phien != null) 'phien': phien,
  };

  static LanQuetData? fromJson(Map<String, dynamic> j) {
    try {
      return LanQuetData(
        tong: j['tong'] as int,
        trong: j['trong'] as int,
        bytes: j['bytes'] as int,
        baoVe: j['baoVe'] as int,
        thoiGian: DateTime.parse(j['thoiGian'] as String),
        phien: (j['phien'] as Map?)?.cast<String, dynamic>(),
      );
    } catch (_) {
      return null;
    }
  }
}

class LanQuet {
  static final ValueNotifier<LanQuetData?> value = ValueNotifier(null);

  static Future<File?> _file() async {
    try {
      final d = await getApplicationSupportDirectory();
      return File('${d.path}/lan_quet.json');
    } catch (_) {
      return null; // Môi trường test không có path_provider.
    }
  }

  static Future<void> load() async {
    try {
      final f = await _file();
      if (f == null || !await f.exists()) return;
      final j = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      value.value = LanQuetData.fromJson(j);
    } catch (_) {}
  }

  static Future<void> save(ScanService s) async {
    final d = LanQuetData(
      tong: s.tongAnh,
      trong: s.anhXoaDuoc,
      bytes: s.byteXoaDuoc,
      baoVe: s.anhBaoVe.length,
      thoiGian: DateTime.now(),
      phien: s.anhChup(),
    );
    value.value = d;
    try {
      final f = await _file();
      await f?.writeAsString(jsonEncode(d.toJson()));
    } catch (_) {}
  }
}
