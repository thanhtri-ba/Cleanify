import 'dart:io' show File, Platform;
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;

/// Bộ embedding cho bước AI. Đường đi đang dùng trong app là DINOv2 Small
/// (`assets/models/dinov2-small.onnx`, class token 384 chiều): main.dart tạo
/// `DinoEmbedder(useDinoV2: true)`.
///
/// Tiền xử lý: RGB [dinoSize]x[dinoSize], chia 255, trừ mean
/// [0.485, 0.456, 0.406], chia std [0.229, 0.224, 0.225]. [dinoPreprocess] co
/// ảnh về đúng kích thước đó nên ảnh không vuông sẽ bị méo tỉ lệ; main.dart vì
/// vậy yêu cầu PhotoKit trả thumbnail đã cắt giữa thành vuông
/// (`ResizeContentMode.fill`).
///
/// [dinoSize] để 168 chứ không phải 224. Đo trên 2.000 ảnh UKBench: 168 px
/// nhanh gấp 2,1 lần (84 ms so với 179 ms mỗi ảnh) mà điểm N-S chỉ giảm từ
/// 3,864 xuống 3,824, tức mất 1%. Xuống 126 px thì mất 5%, không đáng. File
/// ONNX nhận kích thước động và 168 chia hết cho 14 nên không phải xuất lại
/// model. Đổi lại, cosine của cùng một cặp ảnh thấp hơn khoảng 0,017 so với
/// 224 px, nên các ngưỡng trong GroupingConfig đã hạ 0,02 cho khớp.
///
/// Nhánh `useDinoV2: false` trỏ tới MobileNetV3-Large 960 chiều nhưng file
/// `assets/models/mobilenet.onnx` không có trong repo, nên nhánh đó sẽ lỗi khi
/// load. Các script `tool/export_mobilenet_onnx.py`, `tool/calibrate` và
/// `score_pairs` nói trong chú thích cũ cũng không còn trong repo; bộ đo hiện
/// có là `tool/eval_grouping.dart`.
const int dinoSize = 168;
const int dinoDim = 960;
const String dinoAsset = 'assets/models/mobilenet.onnx';
const String dinoV2Asset = 'assets/models/dinov2-small.onnx';
const int dinoV2Dim = 384;

const _mean = [0.485, 0.456, 0.406];
const _std = [0.229, 0.224, 0.225];

final List<Float32List> _lut = [
  for (var c = 0; c < 3; c++)
    Float32List.fromList([
      for (var v = 0; v < 256; v++) (v / 255.0 - _mean[c]) / _std[c],
    ]),
];

/// Ảnh JPEG/PNG bytes -> tensor NCHW (3*dinoSize*dinoSize), null nếu lỗi.
Float32List? dinoPreprocess(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  return dinoPreprocessImage(decoded);
}

/// Như [dinoPreprocess] nhưng nhận ảnh đã giải mã sẵn — để chỗ gọi kịp xoay
/// lại ảnh trước khi tính đặc trưng, và để không phải giải mã hai lần.
Float32List? dinoPreprocessImage(img.Image decoded) {
  final rgb = decoded.numChannels == 3
      ? decoded
      : decoded.convert(numChannels: 3);

  // Cắt giữa thành vuông TRƯỚC khi thu nhỏ.
  //
  // Trên iOS bước này không làm gì, vì PhotoKit đã trả ảnh vuông sẵn
  // (`resizeContentMode: fill`). Nhưng Android không có tùy chọn đó: thumbnail
  // giữ nguyên tỉ lệ gốc, và `copyResize` thẳng xuống 168x168 sẽ BÓP MÉO ảnh —
  // embedding lệch đi, và mọi ngưỡng cosine đã hiệu chỉnh thành vô nghĩa.
  // Cắt ở đây để hai nền cho cùng một tensor từ cùng một tấm ảnh.
  final canh = rgb.width < rgb.height ? rgb.width : rgb.height;
  final vuong = rgb.width == rgb.height
      ? rgb
      : img.copyCrop(
          rgb,
          x: (rgb.width - canh) ~/ 2,
          y: (rgb.height - canh) ~/ 2,
          width: canh,
          height: canh,
        );

  final small = (vuong.width == dinoSize && vuong.height == dinoSize)
      ? vuong
      : img.copyResize(
          vuong,
          width: dinoSize,
          height: dinoSize,
          interpolation: img.Interpolation.average,
        );
  const plane = dinoSize * dinoSize;
  final out = Float32List(3 * plane);
  // Đọc thẳng buffer byte RGB (không tạo Pixel cho từng điểm ảnh) + bảng tra
  // chuẩn hóa 256 giá trị/kênh: nhanh hơn nhiều so với getPixel + chia từng điểm.
  final rgbBytes = small.format == img.Format.uint8
      ? small.getBytes(order: img.ChannelOrder.rgb)
      : null;
  if (rgbBytes != null && rgbBytes.length == 3 * plane) {
    final lut = _lut;
    for (var i = 0, j = 0; i < plane; i++, j += 3) {
      out[i] = lut[0][rgbBytes[j]];
      out[plane + i] = lut[1][rgbBytes[j + 1]];
      out[2 * plane + i] = lut[2][rgbBytes[j + 2]];
    }
    return out;
  }
  for (var y = 0; y < dinoSize; y++) {
    for (var x = 0; x < dinoSize; x++) {
      final p = small.getPixel(x, y);
      final i = y * dinoSize + x;
      out[i] = (p.r / 255.0 - _mean[0]) / _std[0];
      out[plane + i] = (p.g / 255.0 - _mean[1]) / _std[1];
      out[2 * plane + i] = (p.b / 255.0 - _mean[2]) / _std[2];
    }
  }
  return out;
}

/// Dấu vân tay điểm ảnh 256 bit (dHash 16x17).
///
/// Cần cho ảnh chụp màn hình: hai ảnh màn hình khác nội dung vẫn cho cosine
/// DINOv2 tới 0,99 (đo trên 54 ảnh thật), nên cosine không phân biệt được.
/// dHash thì tách sạch: bản sao thật lệch 0 bit, ảnh khác nhau lệch từ 39 bit.
Uint8List dHashBits(img.Image source) {
  final small = img.copyResize(
    img.grayscale(source),
    width: 17,
    height: 16,
    interpolation: img.Interpolation.average,
  );
  final bits = Uint8List(32);
  var index = 0;
  for (var y = 0; y < 16; y++) {
    for (var x = 0; x < 16; x++) {
      if (small.getPixel(x + 1, y).r > small.getPixel(x, y).r) {
        bits[index >> 3] |= 1 << (index & 7);
      }
      index++;
    }
  }
  return bits;
}

/// Số bit 1 của từng giá trị byte. Bước gom so O(n²) cặp và giờ mỗi cặp xét
/// bốn góc xoay, nên đếm bằng tra bảng thay vì lặp từng bit.
final List<int> _soBit = [
  for (var v = 0; v < 256; v++)
    (v & 1) +
        ((v >> 1) & 1) +
        ((v >> 2) & 1) +
        ((v >> 3) & 1) +
        ((v >> 4) & 1) +
        ((v >> 5) & 1) +
        ((v >> 6) & 1) +
        ((v >> 7) & 1),
];

/// Số bit khác nhau giữa hai dấu vân tay; 256 nếu thiếu dữ liệu.
int hashDistance(List<int> a, List<int> b) {
  if (a.length != b.length || a.isEmpty) return 256;
  var total = 0;
  for (var i = 0; i < a.length; i++) {
    total += _soBit[(a[i] ^ b[i]) & 0xFF];
  }
  return total;
}

/// Tensor của ba góc xoay 90/180/270 cho MỘT ảnh, theo thứ tự đó.
///
/// Dùng để thử lại một tấm bị chụp xoay ngang: embedding của DINOv2 không bất
/// biến với xoay (cùng một cảnh xoay 90° chỉ cho cosine 0,3-0,6), nên cách duy
/// nhất để nhận ra là xoay ảnh về rồi tính lại. Đắt gấp ba, vì vậy chỉ gọi cho
/// những ảnh không vào được nhóm nào.
Future<List<Float32List?>> dinoPreprocessRotations(Uint8List bytes) =>
    Isolate.run<List<Float32List?>>(() {
      try {
        final decoded = img.decodeImage(bytes);
        if (decoded == null) return const [null, null, null];
        return [
          for (final goc in const [90, 180, 270])
            dinoPreprocessImage(img.copyRotate(decoded, angle: goc)),
        ];
      } catch (_) {
        return const [null, null, null];
      }
    });

/// Khổ thật của ảnh theo MediaStore/PhotoKit, kèm góc xoay cần áp.
///
/// [orientation] là `AssetEntity.orientation` (độ). Xem [_xoayLaiNeuLech].
typedef KhoAnh = ({int w, int h, int orientation});

/// Tiền xử lý cả batch trong isolate riêng, kèm dấu vân tay điểm ảnh.
///
/// [kho] nếu có thì phải cùng độ dài với [thumbs]; dùng để sửa lại những
/// thumbnail bị trả về chưa xoay (xem [_xoayLaiNeuLech]).
Future<List<({Float32List? input, Uint8List hash})>> dinoPreprocessBatch(
  List<Uint8List?> thumbs, {
  List<KhoAnh?>? kho,
}) => Isolate.run(
  () => [
    for (var i = 0; i < thumbs.length; i++)
      if (thumbs[i] == null)
        (input: null, hash: Uint8List(0))
      else
        _safePreprocess(thumbs[i]!, kho == null ? null : kho[i]),
  ],
);

/// Xoay lại ảnh khi thumbnail trả về chưa áp cờ xoay của hệ thống.
///
/// Trên Android, `thumbnailDataWithOption` có thể trả về điểm ảnh THEO FILE
/// GỐC, bỏ qua cột ORIENTATION của MediaStore — trong khi app Ảnh của máy thì
/// áp cờ đó nên hiện ảnh đứng. Hậu quả: một tấm chụp dọc vào đây thành ngang,
/// embedding lệch hẳn (cosine với bản đứng chỉ 0,3-0,6) nên không bao giờ gom
/// chung với chính loạt của nó.
///
/// Chỉ xoay khi có BẰNG CHỨNG lệch: khổ của asset là dọc mà ảnh giải mã ra
/// ngang, hoặc ngược lại. Nhờ vậy máy nào đã xoay sẵn thumbnail thì ở đây
/// không xoay thêm lần nữa.
img.Image _xoayLaiNeuLech(img.Image anh, KhoAnh? kho) {
  if (kho == null) return anh;
  final goc = kho.orientation % 360;
  if (goc % 180 == 0 || kho.w <= 0 || kho.h <= 0) return anh;
  if ((kho.w > kho.h) == (anh.width > anh.height)) return anh;
  return img.copyRotate(anh, angle: goc);
}

({Float32List? input, Uint8List hash}) _safePreprocess(
  Uint8List t,
  KhoAnh? kho,
) {
  try {
    final decoded = img.decodeImage(t);
    if (decoded == null) return (input: null, hash: Uint8List(0));
    final dung = _xoayLaiNeuLech(decoded, kho);
    return (input: dinoPreprocessImage(dung), hash: dHashBits(dung));
  } catch (_) {
    return (input: null, hash: Uint8List(0));
  }
}

/// Chép model từ asset ra thư mục dữ liệu app, trả về đường dẫn file.
///
/// Chỉ chép lần đầu: lần sau thấy file đã có và không rỗng thì dùng luôn, nên
/// không phải nạp 88 MB vào bộ nhớ nữa. `rootBundle` có đệm riêng và giữ lại
/// mọi thứ đã `load`, nên phải `evict` ngay sau khi ghi, không thì 88 MB đó
/// nằm lại trong bộ nhớ suốt phiên.
Future<String?> _chepModelRaDia(String asset) async {
  try {
    final thuMuc = await getApplicationSupportDirectory();
    final f = File('${thuMuc.path}/${asset.split('/').last}');
    if (await f.exists() && await f.length() > 1024 * 1024) return f.path;
    final data = await rootBundle.load(asset);
    await f.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
    rootBundle.evict(asset);
    return f.path;
  } catch (_) {
    return null;
  }
}

class DinoEmbedder {
  DinoEmbedder({this.useDinoV2 = true});

  final bool useDinoV2;
  OrtSession? _session;
  String _inName = '';
  String _outName = '';

  bool get loaded => _session != null;

  /// Nhánh tăng tốc đã dùng được: CORE_ML đẩy model sang Neural Engine.
  String get backend => _backend;
  String _backend = 'CPU';

  /// Ném lỗi nếu thiếu file model hoặc không khởi tạo được ONNX Runtime.
  ///
  /// Thử Core ML trước, hỏng thì quay lại CPU: không phải máy nào cũng dựng
  /// được Core ML cho model này, và hỏng ở đây thì cả bước quét hỏng theo.
  Future<void> load() async {
    final ort = OnnxRuntime();
    final asset = useDinoV2 ? dinoV2Asset : dinoAsset;
    OrtSession? s;
    // Core ML chỉ có trên iOS. Trên Android dùng thẳng phiên mặc định: ONNX
    // Runtime tự chọn nhân tốt nhất nó có. Chưa bật NNAPI ở đây vì chưa đo
    // được — NNAPI với model động kích thước hay rơi ngược về CPU mà còn tốn
    // thêm thời gian dựng đồ thị.
    if (Platform.isIOS) {
      try {
        s = await ort.createSessionFromAsset(
          asset,
          options: OrtSessionOptions(
            providers: [OrtProvider.CORE_ML, OrtProvider.CPU],
          ),
        );
        _backend = 'Core ML';
      } catch (_) {
        s = null;
      }
    }
    // Android: dựng phiên từ FILE trên đĩa, không từ asset.
    //
    // `createSessionFromAsset` đọc nguyên asset vào một mảng byte trên heap
    // Java rồi mới giao cho ORT. Model này là fp32 88,5 MB, trần heap mặc
    // định của máy thường 128-256 MB và Flutter đã chiếm một phần — một lần
    // cấp phát liền khối 88 MB là đủ ném OutOfMemoryError ngay lúc bấm quét.
    // Chép ra đĩa một lần rồi đưa đường dẫn thì ORT ánh xạ thẳng file, không
    // đi qua heap Java nữa, và lần mở sau không phải chép lại.
    //
    // Hỏng ở bất kỳ bước nào thì rơi về đường cũ, để máy nào chép không được
    // vẫn quét được như trước.
    if (s == null && Platform.isAndroid) {
      try {
        final duong = await _chepModelRaDia(asset);
        if (duong != null) {
          s = await ort.createSession(duong);
          _backend = 'CPU';
        }
      } catch (_) {
        s = null;
      }
    }
    if (s == null) {
      s = await ort.createSessionFromAsset(asset);
      _backend = 'CPU';
    }
    _session = s;
    _inName = s.inputNames.first;
    _outName = s.outputNames.first;
  }

  /// Embedding đã L2-normalize cho từng ảnh trong [inputs] (mỗi phần tử là
  /// tensor 3*224*224 từ [dinoPreprocess]).
  Future<List<Float32List>> embed(List<Float32List> inputs) async {
    final s = _session;
    if (s == null) throw StateError('DinoEmbedder chưa load()');
    final b = inputs.length;
    const per = 3 * dinoSize * dinoSize;
    final flat = Float32List(b * per);
    for (var i = 0; i < b; i++) {
      flat.setRange(i * per, (i + 1) * per, inputs[i]);
    }
    final tensor = await OrtValue.fromList(flat, [b, 3, dinoSize, dinoSize]);
    Map<String, OrtValue>? outs;
    try {
      outs = await s.run({_inName: tensor});
      final raw = await outs[_outName]!.asList();
      if (useDinoV2) {
        return dinoV2ClassEmbeddings(raw, b);
      }
      final values = <double>[];
      _flatten(raw, values);
      if (values.length != b * dinoDim) {
        throw StateError(
          'Đầu ra DINO có ${values.length} giá trị, '
          'kỳ vọng ${b * dinoDim} (batch $b x $dinoDim)',
        );
      }
      return [
        for (var i = 0; i < b; i++)
          _l2(
            Float32List.fromList(
              values.sublist(i * dinoDim, (i + 1) * dinoDim),
            ),
          ),
      ];
    } finally {
      await tensor.dispose();
      if (outs != null) {
        for (final o in outs.values) {
          await o.dispose();
        }
      }
    }
  }

  Future<void> close() async {
    final s = _session;
    _session = null;
    if (s != null) await s.close();
  }
}

/// Extracts the class token from each image's sequence of DINOv2 tokens.
List<Float32List> dinoV2ClassEmbeddings(dynamic raw, int batchSize) {
  if (raw is! List || raw.length != batchSize) {
    throw StateError('DINOv2 output has an unexpected batch shape');
  }
  final result = <Float32List>[];
  for (final sample in raw) {
    if (sample is! List || sample.isEmpty || sample.first is! List) {
      throw StateError('DINOv2 output has an unexpected token shape');
    }
    final token = sample.first as List;
    if (token.length != dinoV2Dim || token.any((x) => x is! num)) {
      throw StateError('DINOv2 class token has an unexpected dimension');
    }
    result.add(
      _l2(Float32List.fromList([for (final x in token) (x as num).toDouble()])),
    );
  }
  return result;
}

void _flatten(dynamic x, List<double> out) {
  if (x is List) {
    for (final e in x) {
      _flatten(e, out);
    }
  } else if (x is num) {
    out.add(x.toDouble());
  }
}

Float32List _l2(Float32List v) {
  var s = 0.0;
  for (final x in v) {
    s += x * x;
  }
  final n = math.sqrt(s);
  if (n == 0) return v;
  for (var i = 0; i < v.length; i++) {
    v[i] = v[i] / n;
  }
  return v;
}
