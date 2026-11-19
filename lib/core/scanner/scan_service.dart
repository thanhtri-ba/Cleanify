import 'dart:io' show Platform;
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:photo_manager/photo_manager.dart';

import '../dino_engine.dart';
import '../feature_cache.dart';
import '../grouping.dart';
import 'cosine_index.dart';
import 'scan_session.dart';

enum PhaQuet { chuaQuet, dangQuet, xong, loi }

/// Điều phối một lần quét và giữ kết quả.
///
/// Đây là phần từng nằm trong `_ScanPageState.scan()` của màn hình cũ: cùng
/// pipeline (PhotoKit -> bộ nhớ đệm -> DINOv2 -> gom nhóm), nhưng tách khỏi
/// widget nên giao diện nào cũng dùng được, và gom nhóm vẫn chạy dần trong lúc
/// còn đang đọc ảnh.
class ScanService extends ChangeNotifier {
  static const _kenh = MethodChannel('cleanify_new/vision');

  /// Bước so tất cả các cặp là O(n²), nên bản thử nghiệm chặn ở đây.
  static const gioiHanAnh = 2000;

  PhaQuet pha = PhaQuet.chuaQuet;
  String? loi;

  int tongAnh = 0;
  int daQuet = 0;

  /// 0 đọc thư viện · 1 tính đặc trưng · 2 gom nhóm.
  int buoc = 0;

  /// Nhánh tăng tốc model đang dùng ("Core ML" hoặc "CPU").
  String? backend;

  int taiSuDung = 0;
  int khongDocDuoc = 0;
  int thieuVision = 0;

  /// Quyền ảnh HẠN CHẾ: người dùng chỉ cho app thấy một tập ảnh đã chọn
  /// (iOS "Selected Photos", Android 14+ "Chọn ảnh"). Mọi con số của lần quét
  /// này — [tongAnh], số nhóm, byte thu hồi được — chỉ nói về tập đó, không
  /// phải cả thư viện, nên giao diện phải nói rõ ra.
  ///
  /// Trên Android chỉ đọc được cờ này khi manifest có khai
  /// READ_MEDIA_VISUAL_USER_SELECTED; thiếu nó thì hệ thống báo là đã cấp đủ
  /// quyền và ở đây không thấy gì bất thường.
  bool quyenHanChe = false;

  List<DuplicateGroup> nhom = const [];
  ScanReport? baoCao;
  DateTime? lanQuetGanNhat;

  /// Ngưỡng nối chuỗi. Đổi nó là gom lại trên đặc trưng đã có, không quét lại.
  ///
  /// Lấy từ [SimilarLevel.normal] chứ không từ `GroupingConfig.sessionCosine`:
  /// app luôn truyền cấu hình riêng nên mặc định của thư viện không bao giờ
  /// tới được đây, và để hai nơi cùng một con số thì chỉ sửa một chỗ.
  double nguong = SimilarLevel.normal.cosine;

  bool tamDung = false;
  bool _huy = false;

  /// Ảnh đánh dấu yêu thích không bao giờ bị xóa, kể cả khi nằm trong nhóm.
  /// Lọc ngay trong [xoa] nên mọi đường xóa đều đi qua đây.
  bool baoVeYeuThich = true;

  /// Số ảnh bị giữ lại ở lần xóa gần nhất vì được đánh dấu yêu thích.
  int yeuThichDaGiu = 0;

  void doiBaoVeYeuThich(bool v) {
    baoVeYeuThich = v;
    notifyListeners();
  }

  final List<PhotoFeatures> _dacTrung = [];
  final List<AssetEntity> _anh = [];
  final Map<String, int> _kichThuoc = {};

  bool _dangGom = false;
  int _daApDung = 0;

  GroupingConfig get cauHinh => nguongMoi(const GroupingConfig(), nguong);

  bool get dangChay => pha == PhaQuet.dangQuet;

  DateTime? _batDau;

  /// Thời gian quét còn lại, ước từ tốc độ thật của chính máy này.
  ///
  /// Không đoán theo hằng số: tốc độ mỗi ảnh đổi theo Core ML có dựng được hay
  /// không, theo ảnh đã nằm sẵn trong đệm, và theo máy. Null khi chưa đủ dữ
  /// liệu để ước (dưới 12 ảnh thì số nhảy loạn, thà không hiện).
  Duration? get conLai {
    final bd = _batDau;
    if (bd == null || pha != PhaQuet.dangQuet) return null;
    if (daQuet < 12 || tongAnh <= 0 || daQuet >= tongAnh) return null;
    final troi = DateTime.now().difference(bd).inMilliseconds;
    if (troi <= 0) return null;
    final moiAnh = troi / daQuet;
    return Duration(milliseconds: (moiAnh * (tongAnh - daQuet)).round());
  }

  /// Số ảnh nằm trong một nhóm nào đó.
  int get anhTrongNhom =>
      nhom.fold(0, (n, g) => n + g.items.length);

  /// Số ảnh xóa được nếu mỗi nhóm giữ lại một ảnh.
  int get anhXoaDuoc => nhom.fold(0, (n, g) => n + g.items.length - 1);

  /// Byte thu hồi được. 0 khi chưa đọc được kích thước (máy ảo, Android).
  int get byteXoaDuoc {
    var tong = 0;
    for (final g in nhom) {
      for (var i = 1; i < g.items.length; i++) {
        tong += _kichThuoc[g.items[i].asset.id] ?? 0;
      }
    }
    return tong;
  }

  /// Dung lượng một ảnh (byte), null khi chưa đọc được.
  int? kichThuoc(String id) => _kichThuoc[id];

  /// Byte thu hồi được riêng từ nhóm trùng từng byte.
  int get byteTrungTuyetDoi {
    var tong = 0;
    for (final g in nhomTrungTuyetDoi) {
      for (var i = 1; i < g.items.length; i++) {
        tong += _kichThuoc[g.items[i].asset.id] ?? 0;
      }
    }
    return tong;
  }

  /// Nhóm mà mọi ảnh đều trùng từng byte với ảnh đại diện.
  List<DuplicateGroup> get nhomTrungTuyetDoi =>
      [for (final g in nhom) if (g.allExact) g];

  void huy() {
    _huy = true;
    tamDung = false;
    notifyListeners();
  }

  void doiTamDung() {
    tamDung = !tamDung;
    notifyListeners();
  }

  Future<void> quet() async {
    if (pha == PhaQuet.dangQuet) return;
    pha = PhaQuet.dangQuet;
    loi = null;
    _huy = false;
    tamDung = false;
    daQuet = 0;
    tongAnh = 0;
    buoc = 0;
    taiSuDung = 0;
    khongDocDuoc = 0;
    thieuVision = 0;
    quyenHanChe = false;
    nhom = const [];
    baoCao = null;
    _daApDung = 0;
    _dacTrung.clear();
    _anh.clear();
    _kichThuoc.clear();
    _batDau = DateTime.now();
    notifyListeners();

    DinoEmbedder? model;
    try {
      final quyen = await PhotoManager.requestPermissionExtend();
      if (!quyen.hasAccess) {
        throw StateError('Cần cấp quyền đọc ảnh trong phần Cài đặt.');
      }
      // `hasAccess` đúng cho cả `limited`, nên quét vẫn chạy — chỉ là chạy trên
      // tập ảnh đã chọn. Gắn cờ ngay tại đây, trước khi đọc số lượng.
      quyenHanChe = quyen == PermissionState.limited;
      final album = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        onlyAll: true,
      );
      if (album.isEmpty) throw StateError('Không tìm thấy ảnh nào.');

      final soLuong = await album.first.assetCountAsync;
      if (soLuong > gioiHanAnh) {
        throw StateError(
          'Thư viện có $soLuong ảnh. Bản thử nghiệm hiện xử lý tối đa '
          '$gioiHanAnh ảnh.',
        );
      }
      final assets =
          await album.first.getAssetListRange(start: 0, end: soLuong);
      tongAnh = assets.length;
      buoc = 1;
      notifyListeners();

      model = DinoEmbedder(useDinoV2: true);
      await model.load();
      final daTai = model;
      backend = daTai.backend;
      notifyListeners();

      final cache = await FeatureCache.open();
      const coLo = 4;
      for (var dau = 0; dau < assets.length; dau += coLo) {
        if (_huy) break;
        while (tamDung && !_huy) {
          await Future<void>.delayed(const Duration(milliseconds: 120));
        }
        if (_huy) break;

        final lo = assets.skip(dau).take(coLo).toList();
        final chuaCoTrongDem = <AssetEntity>[];
        for (final a in lo) {
          final daCo = cache.get(a.id);
          if (daCo == null) {
            chuaCoTrongDem.add(a);
            continue;
          }
          _anh.add(a);
          _dacTrung.add(daCo);
          taiSuDung++;
        }

        if (chuaCoTrongDem.isNotEmpty) {
          // Feature print là API của Apple Vision, Android không có. Thiếu nó
          // thì gom bằng cosine + thời gian như thường: `useVisionGate` chỉ
          // chặn khi cả hai ảnh ĐỀU có vector này.
          final visionTho = Platform.isIOS
              ? await _vision(chuaCoTrongDem)
              : const <String, Uint8List>{};
          // Cắt giữa thành vuông (fill) thay vì co méo tỉ lệ, và lấy bản chất
          // lượng cao thay vì bản tạm của opportunistic.
          final bytes = await Future.wait(
            chuaCoTrongDem.map(
              (a) => a.thumbnailDataWithOption(_tuyChonAnhNho()),
            ),
          );
          final dauVao = await dinoPreprocessBatch(bytes);
          final hopLe = <int>[
            for (var i = 0; i < chuaCoTrongDem.length; i++)
              if (dauVao[i].input != null) i,
          ];
          if (hopLe.isNotEmpty) {
            final vectors =
                await model.embed([for (final i in hopLe) dauVao[i].input!]);
            for (var k = 0; k < hopLe.length; k++) {
              final i = hopLe[k];
              final a = chuaCoTrongDem[i];
              final data = visionTho[a.id];
              var visual = Float32List(0);
              if (data != null && data.lengthInBytes % 4 == 0) {
                final view = ByteData.sublistView(data);
                visual = Float32List(data.lengthInBytes ~/ 4);
                for (var j = 0; j < visual.length; j++) {
                  visual[j] = view.getFloat32(j * 4, Endian.little);
                }
              } else {
                thieuVision++;
              }
              final item = PhotoFeatures(
                id: a.id,
                embedding: vectors[k],
                visual: visual,
                taken: a.createDateTime,
                screenshot: isScreenshotAsset(a),
                perceptualHash: dauVao[i].hash,
              );
              _anh.add(a);
              _dacTrung.add(item);
              cache.put(item);
            }
          }
        }

        daQuet = dau + lo.length;
        khongDocDuoc = daQuet - _anh.length;
        if (daQuet > assets.length * 0.86) buoc = 2;
        notifyListeners();
        _lenLichGom();
      }

      cache.retain(assets.map((a) => a.id).toSet());
      await cache.save();

      if (_huy) {
        pha = PhaQuet.chuaQuet;
        nhom = const [];
        notifyListeners();
        return;
      }

      buoc = 2;
      notifyListeners();
      _daApDung = 0;
      await _gomLai();
      await _docKichThuoc();

      khongDocDuoc = assets.length - _anh.length;
      lanQuetGanNhat = DateTime.now();
      pha = PhaQuet.xong;
    } catch (e) {
      loi = e.toString().replaceFirst('Bad state: ', '');
      pha = PhaQuet.loi;
    } finally {
      await model?.close();
      notifyListeners();
    }
  }

  /// Ảnh vào mô hình.
  ///
  /// iOS cắt giữa thành vuông ngay trong PhotoKit (`resizeContentMode: fill`)
  /// và lấy bản chất lượng cao thay vì bản tạm của opportunistic. Android
  /// không có hai tùy chọn đó: thumbnail giữ nguyên tỉ lệ gốc, nên việc cắt
  /// giữa do [dinoPreprocess] làm, cho ra đúng cùng một tensor.
  static ThumbnailOption _tuyChonAnhNho() {
    if (Platform.isIOS) {
      return ThumbnailOption.ios(
        size: const ThumbnailSize(dinoSize, dinoSize),
        quality: 100,
        deliveryMode: DeliveryMode.highQualityFormat,
        resizeMode: ResizeMode.exact,
        resizeContentMode: ResizeContentMode.fill,
      );
    }
    // Xin cạnh dài hơn để sau khi cắt giữa vẫn còn đủ điểm ảnh cho 168x168.
    return ThumbnailOption(
      size: const ThumbnailSize(dinoSize * 2, dinoSize * 2),
      quality: 100,
    );
  }

  Future<Map<String, Uint8List>> _vision(List<AssetEntity> ds) async {
    try {
      return await _kenh.invokeMapMethod<String, Uint8List>(
            'featurePrints',
            ds.map((a) => a.id).toList(),
          ) ??
          const {};
    } on PlatformException {
      return const {};
    } on MissingPluginException {
      return const {};
    }
  }

  /// Gom lại trên số ảnh đã đọc tới lúc này, song song với việc đọc tiếp. Mỗi
  /// lúc chỉ có một lần gom nên bước quét không bị dồn việc.
  void _lenLichGom() {
    if (_dangGom || _dacTrung.length < 2) return;
    if (_dacTrung.length <= _daApDung) return;
    _dangGom = true;
    _gomLai()
        .catchError((Object _) {})
        .whenComplete(() => _dangGom = false);
  }

  Future<void> _gomLai() async {
    final anhChup = List.of(_dacTrung);
    final nguon = List.of(_anh);
    final cauHinhNay = cauHinh;
    // Isolate chỉ nhận dữ liệu thuần: PhotoFeatures gửi được, AssetEntity thì
    // không, nên isolate trả về phân hoạch theo chỉ số rồi ghép lại ở đây.
    final kq = await Isolate.run(
      () => groupPhotosWithReport(anhChup, config: cauHinhNay),
    );
    if (anhChup.length < _daApDung) return;
    _daApDung = anhChup.length;
    nhom = dungNhom(nguon, anhChup, kq.groups);
    baoCao = kq.report;
    notifyListeners();
  }

  /// Gom lại với ngưỡng mới, không quét lại.
  Future<void> datNguong(double v) async {
    if ((v - nguong).abs() < 0.001) return;
    nguong = v;
    notifyListeners();
    if (_dacTrung.length < 2 || _dangGom) return;
    _dangGom = true;
    try {
      _daApDung = 0;
      await _gomLai();
    } finally {
      _dangGom = false;
    }
  }

  Future<void> _docKichThuoc() async {
    final ids = <String>{};
    for (final g in nhom) {
      for (final e in g.items) {
        ids.add(e.asset.id);
      }
    }
    if (ids.isEmpty) return;
    try {
      final r = await _kenh.invokeMapMethod<String, int>(
        'fileSizes',
        ids.toList(),
      );
      if (r != null) _kichThuoc.addAll(r);
    } on PlatformException {
      // Không có kích thước thì giao diện chỉ hiện số ảnh.
    } on MissingPluginException {
      // Chạy trên Android hoặc máy ảo.
    }
    notifyListeners();
  }

  /// Mở lại bảng chọn ảnh của hệ thống rồi quét lại trên tập mới.
  ///
  /// iOS: bảng "Selected Photos" của PhotoKit. Android 14+: bảng chọn lại của
  /// hệ thống, chỉ mở được khi manifest có READ_MEDIA_VISUAL_USER_SELECTED.
  /// Không tự xin lại quyền đầy đủ: người dùng đã cố ý giới hạn.
  Future<void> chonThemAnh() async {
    await PhotoManager.presentLimited();
    final quyen = await PhotoManager.getPermissionState(
      requestOption: const PermissionRequestOption(),
    );
    quyenHanChe = quyen == PermissionState.limited;
    notifyListeners();
    if (quyen.hasAccess) await quet();
  }

  /// Kích thước file đệm và phần dành cho Apple Vision (byte).
  Future<({int tong, int vision, int soAnh})> doDem() async {
    final cache = await FeatureCache.open();
    return (
      tong: cache.kichThuoc,
      vision: cache.byteVision,
      soAnh: cache.length,
    );
  }

  /// Bỏ bộ nhớ đệm đặc trưng: lần quét sau chạy model lại từ đầu.
  ///
  /// Cần khi đổi kích thước đầu vào model hoặc nghi đệm bị hỏng — embedding
  /// tính ở kích thước khác thì không so sánh được với nhau.
  Future<void> xoaDem() async {
    final cache = await FeatureCache.open();
    cache.retain(const <String>{});
    await cache.save();
    taiSuDung = 0;
    notifyListeners();
  }

  /// Xóa thật khỏi thư viện. Chỉ gọi sau khi người dùng đã xác nhận.
  Future<int> xoa(List<AssetEntity> ds) async {
    yeuThichDaGiu = 0;
    if (baoVeYeuThich) {
      final truoc = ds.length;
      ds = [for (final a in ds) if (!a.isFavorite) a];
      yeuThichDaGiu = truoc - ds.length;
    }
    if (ds.isEmpty) {
      notifyListeners();
      return 0;
    }
    final daXoa = await PhotoManager.editor.deleteWithIds(
      ds.map((a) => a.id).toList(),
    );
    if (daXoa.isEmpty) return 0;
    final bo = daXoa.toSet();
    for (var i = _anh.length - 1; i >= 0; i--) {
      if (bo.contains(_anh[i].id)) {
        _anh.removeAt(i);
        _dacTrung.removeAt(i);
      }
    }
    for (final id in bo) {
      _kichThuoc.remove(id);
    }
    _daApDung = 0;
    if (_dacTrung.length >= 2) {
      await _gomLai();
    } else {
      nhom = const [];
      notifyListeners();
    }
    return daXoa.length;
  }
}
