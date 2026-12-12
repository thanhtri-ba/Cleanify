import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Một album do người dùng tự tạo: tên, ngày tạo và danh sách id ảnh trong máy.
class Album {
  Album({
    required this.id,
    required this.ten,
    required this.tao,
    List<String>? ids,
  }) : ids = ids ?? <String>[];

  final String id;
  String ten;
  final DateTime tao;
  final List<String> ids;

  Map<String, dynamic> toJson() => {
    'id': id,
    'ten': ten,
    'tao': tao.toIso8601String(),
    'ids': ids,
  };

  static Album? fromJson(Map<String, dynamic> j) {
    try {
      return Album(
        id: j['id'] as String,
        ten: j['ten'] as String,
        tao: DateTime.parse(j['tao'] as String),
        ids: (j['ids'] as List).cast<String>(),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Kho album, lưu thành một file JSON trong thư mục hỗ trợ của app.
class Albums {
  Albums._();

  static final ValueNotifier<List<Album>> value = ValueNotifier(const []);

  static Future<File?> _file() async {
    try {
      final d = await getApplicationSupportDirectory();
      return File('${d.path}/albums.json');
    } catch (_) {
      return null;
    }
  }

  static Future<void> load() async {
    try {
      final f = await _file();
      if (f == null || !await f.exists()) return;
      final list = (jsonDecode(await f.readAsString()) as List)
          .cast<Map<String, dynamic>>();
      value.value = [for (final m in list) ?Album.fromJson(m)];
    } catch (_) {}
  }

  static Future<void> _luu() async {
    try {
      final f = await _file();
      await f?.writeAsString(
        jsonEncode([for (final a in value.value) a.toJson()]),
      );
    } catch (_) {}
  }

  static Future<Album> tao(String ten) async {
    final a = Album(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      ten: ten,
      tao: DateTime.now(),
    );
    value.value = [a, ...value.value];
    await _luu();
    return a;
  }

  static Future<void> themAnh(Album a, Iterable<String> ids) async {
    // Dựng tập hợp TRƯỚC khi xóa. Trong một cascade, `clear()` chạy xong rồi
    // mới tới `{...a.ids, ...ids}`, nên a.ids lúc đó đã rỗng và album mất hết
    // id cũ — thêm ảnh biến thành thay ảnh (ISS-04).
    final gop = <String>{...a.ids, ...ids};
    a.ids
      ..clear()
      ..addAll(gop);
    value.value = [...value.value];
    await _luu();
  }
}
