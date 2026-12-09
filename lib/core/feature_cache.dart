import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'dino_engine.dart' show dinoSize;
import 'grouping.dart';

/// Bộ nhớ đệm đặc trưng ảnh, lưu trên máy.
///
/// Trích đặc trưng là phần tốn thời gian nhất của một lần quét (khoảng 100 ms
/// mỗi ảnh), trong khi thư viện ảnh giữa hai lần quét gần như không đổi. Cache
/// theo id ảnh của PhotoKit nên lần quét thứ hai chỉ chạy model cho ảnh mới.
///
/// File tự bỏ đi khi [dinoSize] đổi, vì embedding tính ở kích thước khác thì
/// không so sánh được với nhau.
class FeatureCache {
  FeatureCache._(this._file, this._entries);

  static const int _magic = 0x434c4659; // 'CLFY'
  /// 2 (19/11/2026): cờ `screenshot` giờ do MediaStore suy ra trên Android,
  /// không còn đoán theo đường dẫn. Đệm của bản cũ mang cờ tính theo luật cũ,
  /// mà `grouping` tách camera với ảnh màn hình thành hai danh sách không so
  /// chéo — một cặp lệch cờ thì không bao giờ gom được, dù cosine bằng 1,0.
  /// Nâng version là `_read` bỏ file cũ, một lần quét chậm rồi cờ thống nhất.
  /// 4 (19/11/2026): gỡ dấu vân tay bốn chiều xoay, trở lại định dạng cũ.
  /// Nâng số để bỏ mọi file đệm của các bản thử chiều nay.
  /// 5 (19/11/2026): thumbnail bị xoay sai giờ được xoay lại trước khi tính
  /// đặc trưng, nên embedding của mấy ảnh đó khác hẳn bản đang nằm trong đệm.
  /// 6: thumbnail Android đổi sang 224 px / chất lượng 85, nên embedding và
  /// dấu vân tay tính lại khác bản cũ. Nâng số để bỏ đệm cũ.
  static const int _version = 6;

  /// Null khi không lấy được thư mục hỗ trợ: cache vẫn chạy trong bộ nhớ,
  /// chỉ không lưu ra đĩa.
  final File? _file;
  final Map<String, PhotoFeatures> _entries;
  bool _dirty = false;

  int get length => _entries.length;

  /// Kích thước file đệm trên đĩa (byte), 0 khi chưa ghi hoặc không có file.
  int get kichThuoc {
    final f = _file;
    try {
      return f != null && f.existsSync() ? f.lengthSync() : 0;
    } catch (_) {
      return 0;
    }
  }

  /// Bao nhiêu byte đang dành cho feature print của Apple Vision.
  ///
  /// Vision chiếm phần lớn file: 2048 số thực mỗi ảnh là 8 KB, so với 1,5 KB
  /// của embedding DINOv2. Tách riêng để thấy có đáng giữ không.
  int get byteVision {
    var n = 0;
    for (final e in _entries.values) {
      n += e.visual.length * 4;
    }
    return n;
  }

  static Future<FeatureCache> open() async {
    File? file;
    final entries = <String, PhotoFeatures>{};
    try {
      final dir = await getApplicationSupportDirectory();
      file = File('${dir.path}/dac_trung_v1.bin');
      if (file.existsSync()) {
        _read(file.readAsBytesSync(), entries);
      }
    } catch (_) {
      entries.clear();
    }
    return FeatureCache._(file, entries);
  }

  PhotoFeatures? get(String id) => _entries[id];

  void put(PhotoFeatures features) {
    _entries[features.id] = features;
    _dirty = true;
  }

  /// Bỏ những ảnh không còn trong thư viện, để file không phình mãi.
  void retain(Set<String> ids) {
    final gone = _entries.keys.where((id) => !ids.contains(id)).toList();
    if (gone.isEmpty) return;
    for (final id in gone) {
      _entries.remove(id);
    }
    _dirty = true;
  }

  Future<void> save() async {
    final file = _file;
    if (!_dirty || file == null) return;
    try {
      final out = BytesBuilder(copy: false);
      final head = ByteData(16)
        ..setUint32(0, _magic)
        ..setUint32(4, _version)
        ..setUint32(8, dinoSize)
        ..setUint32(12, _entries.length);
      out.add(head.buffer.asUint8List());
      for (final item in _entries.values) {
        out.add(_encode(item));
      }
      await file.writeAsBytes(out.takeBytes(), flush: true);
      _dirty = false;
    } catch (_) {
      // Hỏng cache thì bỏ qua, lần sau quét lại từ đầu.
    }
  }

  static Uint8List _encode(PhotoFeatures item) {
    final id = Uint8List.fromList(item.id.codeUnits);
    final size =
        2 +
        id.length +
        8 +
        1 +
        4 +
        item.embedding.length * 4 +
        4 +
        item.visual.length * 4 +
        2 +
        item.perceptualHash.length;
    final data = ByteData(size);
    var at = 0;
    data.setUint16(at, id.length);
    at += 2;
    for (var i = 0; i < id.length; i++) {
      data.setUint8(at + i, id[i]);
    }
    at += id.length;
    data.setInt64(at, item.taken.millisecondsSinceEpoch);
    at += 8;
    data.setUint8(at, item.screenshot ? 1 : 0);
    at += 1;
    at = _putFloats(data, at, item.embedding);
    at = _putFloats(data, at, item.visual);
    data.setUint16(at, item.perceptualHash.length);
    at += 2;
    for (var i = 0; i < item.perceptualHash.length; i++) {
      data.setUint8(at + i, item.perceptualHash[i]);
    }
    return data.buffer.asUint8List();
  }

  static int _putFloats(ByteData data, int at, List<double> values) {
    data.setUint32(at, values.length);
    at += 4;
    for (var i = 0; i < values.length; i++) {
      data.setFloat32(at + i * 4, values[i], Endian.little);
    }
    return at + values.length * 4;
  }

  static void _read(Uint8List bytes, Map<String, PhotoFeatures> into) {
    final data = ByteData.sublistView(bytes);
    if (data.lengthInBytes < 16) return;
    if (data.getUint32(0) != _magic) return;
    if (data.getUint32(4) != _version) return;
    if (data.getUint32(8) != dinoSize) return; // đổi kích thước thì bỏ cache
    final count = data.getUint32(12);
    var at = 16;
    for (var k = 0; k < count; k++) {
      if (at + 2 > data.lengthInBytes) return;
      final idLength = data.getUint16(at);
      at += 2;
      if (at + idLength + 13 > data.lengthInBytes) return;
      final id = String.fromCharCodes(bytes, at, at + idLength);
      at += idLength;
      final taken = DateTime.fromMillisecondsSinceEpoch(data.getInt64(at));
      at += 8;
      final screenshot = data.getUint8(at) == 1;
      at += 1;
      final embedding = _readFloats(data, at);
      at = embedding.next;
      final visual = _readFloats(data, at);
      at = visual.next;
      if (at + 2 > data.lengthInBytes) return;
      final hashLength = data.getUint16(at);
      at += 2;
      if (at + hashLength > data.lengthInBytes) return;
      final hash = Uint8List.sublistView(bytes, at, at + hashLength);
      at += hashLength;
      into[id] = PhotoFeatures(
        id: id,
        embedding: embedding.values,
        visual: visual.values,
        taken: taken,
        screenshot: screenshot,
        perceptualHash: hash,
      );
    }
  }

  static ({Float32List values, int next}) _readFloats(ByteData data, int at) {
    if (at + 4 > data.lengthInBytes) {
      return (values: Float32List(0), next: data.lengthInBytes);
    }
    final length = data.getUint32(at);
    at += 4;
    final end = at + length * 4;
    if (end > data.lengthInBytes) {
      return (values: Float32List(0), next: data.lengthInBytes);
    }
    final values = Float32List(length);
    for (var i = 0; i < length; i++) {
      values[i] = data.getFloat32(at + i * 4, Endian.little);
    }
    return (values: values, next: end);
  }
}
