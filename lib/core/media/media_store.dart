import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:photo_manager/photo_manager.dart';

import '../platform/screenshot_flags.dart';
import '../scanner/scan_session.dart' show isScreenshotAsset;

/// Giai đoạn của một lần đọc danh sách.
///
/// `chuaTai` và `trong` là hai chuyện khác nhau: danh sách rỗng chỉ được nói ra
/// SAU khi đã thực sự đọc xong, không dùng câu trống cố định thay cho kết quả
/// đọc dữ liệu.
enum PhaDanhSach { chuaTai, dangTai, xong, chuaCapQuyen, loi }

/// Đọc một danh sách media trong phạm vi quyền đã được cấp, kèm dung lượng.
///
/// Dùng cho các màn công cụ (Video lớn, Ảnh màn hình): ở đây không có đặc
/// trưng, không gom nhóm, chỉ liệt kê — nên lớp này tách hẳn khỏi pipeline
/// quét và không giữ gì của `ScanService`.
///
/// Xóa KHÔNG đi qua lớp này. Mọi yêu cầu xóa đi qua `ScanService.xoa()` để cả
/// app dùng chung một chốt bảo vệ duy nhất, rồi chỗ gọi báo lại bằng [boDaXoa]
/// với đúng id hệ điều hành đã xác nhận.
class MediaStore extends ChangeNotifier {
  MediaStore({required this.loai, this.locThem, this.gioiHan = 2000});

  /// Loại asset cần đọc (ảnh hoặc video).
  final RequestType loai;

  /// Lọc thêm sau khi đọc, ví dụ chỉ giữ ảnh chụp màn hình. Bất đồng bộ vì có
  /// nhánh phải hỏi hệ điều hành. Null nghĩa là giữ tất cả.
  final Future<List<AssetEntity>> Function(List<AssetEntity> vao)? locThem;

  /// Chặn số mục đọc một lần. Màn này còn đọc dung lượng từng mục nên không để
  /// danh sách phình vô hạn; phần vượt được nói rõ qua [conChuaDoc].
  final int gioiHan;

  static const _kenh = MethodChannel('cleanify_new/vision');

  PhaDanhSach pha = PhaDanhSach.chuaTai;

  /// Lỗi của lần đọc gần nhất, để giao diện hiện kèm nút thử lại.
  String? loi;

  /// Chỉ được phép đọc một phần thư viện (iOS "Selected Photos", Android 14+).
  bool quyenHanChe = false;

  /// Các mục đọc được, sắp theo dung lượng giảm dần.
  List<AssetEntity> muc = const [];

  /// Số mục hệ điều hành báo có nhưng vượt [gioiHan] nên lần này chưa đọc.
  int conChuaDoc = 0;

  /// Số mục trong [muc] không đọc được dung lượng. Không phải lỗi, nhưng giao
  /// diện phải nói rõ là chưa đọc được chứ không hiện 0 byte.
  int khongDocKichThuoc = 0;

  final Map<String, int> _co = {};

  /// Id người dùng đang chọn để dọn.
  final Set<String> chon = <String>{};

  int? kichThuoc(String id) => _co[id];

  bool get trong => pha == PhaDanhSach.xong && muc.isEmpty;

  /// Tổng dung lượng các mục đang chọn mà đọc được dung lượng. Là số ƯỚC TÍNH
  /// của phần có thể dọn, không phải dung lượng đã giải phóng.
  int get byteChon {
    var t = 0;
    for (final id in chon) {
      t += _co[id] ?? 0;
    }
    return t;
  }

  void doiChon(String id) {
    if (!chon.remove(id)) chon.add(id);
    notifyListeners();
  }

  void boChonHet() {
    if (chon.isEmpty) return;
    chon.clear();
    notifyListeners();
  }

  void chonTatCa(Iterable<String> ids) {
    chon.addAll(ids);
    notifyListeners();
  }

  /// Đọc lại danh sách.
  ///
  /// [xinQuyen] true thì được phép bật hộp thoại quyền của hệ điều hành — chỉ
  /// đặt true khi chính người dùng vừa yêu cầu. Lần kiểm lại lúc quay về app
  /// phải để false, nếu không mỗi lần mở app đều hiện hộp thoại.
  Future<void> tai({bool xinQuyen = false}) async {
    if (pha == PhaDanhSach.dangTai) return;
    pha = PhaDanhSach.dangTai;
    loi = null;
    notifyListeners();
    try {
      final quyen = xinQuyen
          ? await PhotoManager.requestPermissionExtend()
          : await PhotoManager.getPermissionState(
              requestOption: const PermissionRequestOption(),
            );
      if (!quyen.hasAccess) {
        muc = const [];
        chon.clear();
        conChuaDoc = 0;
        khongDocKichThuoc = 0;
        pha = PhaDanhSach.chuaCapQuyen;
        notifyListeners();
        return;
      }
      // `hasAccess` đúng cả với `limited`: đọc được nhưng chỉ trong tập người
      // dùng đã chọn, nên phải nói rõ phạm vi thay vì coi là đầy đủ.
      quyenHanChe = quyen == PermissionState.limited;
      final album = await PhotoManager.getAssetPathList(
        type: loai,
        onlyAll: true,
        // PHẢI khai orders: `FilterOptionGroup.orders` mặc định rỗng và phía
        // Android của photo_manager vẫn ghép "ORDER BY" vào trước LIMIT, sinh
        // ra câu SQL lỗi. Xem ghi chú dài trong ScanService.quet().
        filterOption: FilterOptionGroup(
          orders: [
            const OrderOption(type: OrderOptionType.createDate, asc: false),
          ],
        ),
      );
      if (album.isEmpty) {
        conChuaDoc = 0;
        _datKetQua(const []);
        return;
      }
      final so = await album.first.assetCountAsync;
      conChuaDoc = so > gioiHan ? so - gioiHan : 0;
      final doc = await album.first.getAssetListRange(
        start: 0,
        end: so > gioiHan ? gioiHan : so,
      );
      final sau = locThem == null ? doc : await locThem!(doc);
      await _docKichThuoc(sau);
      _datKetQua(sau);
    } catch (e) {
      loi = '$e';
      pha = PhaDanhSach.loi;
      notifyListeners();
    }
  }

  /// Mở bảng chọn ảnh của hệ thống để người dùng sửa phạm vi được phép đọc.
  ///
  /// Chỉ có trên iOS và Android 14+ (và Android còn cần manifest khai
  /// READ_MEDIA_VISUAL_USER_SELECTED). Trả về false khi không mở được — khi đó
  /// giao diện phải chỉ sang trang Cài đặt của hệ thống.
  Future<bool> moBangChon() async {
    var moDuoc = true;
    try {
      await PhotoManager.presentLimited();
    } catch (e) {
      moDuoc = false;
      debugPrint('[media] presentLimited lỗi: $e');
    }
    await tai();
    return moDuoc;
  }

  /// Bỏ khỏi danh sách đúng những id hệ điều hành đã xác nhận xóa.
  ///
  /// Không đọc lại cả thư viện ở đây: đã biết chính xác mục nào mất, còn mục
  /// chưa xóa PHẢI ở lại danh sách để người dùng thử lại.
  void boDaXoa(Set<String> ids) {
    if (ids.isEmpty) return;
    muc = [
      for (final a in muc)
        if (!ids.contains(a.id)) a,
    ];
    for (final id in ids) {
      _co.remove(id);
    }
    chon.removeAll(ids);
    khongDocKichThuoc = _demThieuKichThuoc(muc);
    notifyListeners();
  }

  Future<void> _docKichThuoc(List<AssetEntity> ds) async {
    if (ds.isEmpty) return;
    try {
      final r = await _kenh.invokeMapMethod<String, int>('fileSizes', [
        for (final a in ds) a.id,
      ]);
      if (r != null) _co.addAll(r);
    } on PlatformException {
      // Không đọc được dung lượng thì danh sách vẫn dùng được, chỉ thiếu số.
    } on MissingPluginException {
      // Máy ảo, hoặc host chưa có handler cho kênh này.
    }
  }

  void _datKetQua(List<AssetEntity> ds) {
    final sx = List<AssetEntity>.of(ds);
    // Dung lượng giảm dần. Mục chưa đọc được dung lượng xuống cuối, sắp theo
    // ngày tạo: để chúng ở giữa danh sách thì trông như mục 0 byte.
    sx.sort((a, b) {
      final x = _co[a.id];
      final y = _co[b.id];
      if (x == null && y == null) {
        return b.createDateTime.compareTo(a.createDateTime);
      }
      if (x == null) return 1;
      if (y == null) return -1;
      return y.compareTo(x);
    });
    muc = sx;
    khongDocKichThuoc = _demThieuKichThuoc(sx);
    final conLai = {for (final a in sx) a.id};
    chon.removeWhere((id) => !conLai.contains(id));
    pha = PhaDanhSach.xong;
    notifyListeners();
  }

  int _demThieuKichThuoc(List<AssetEntity> ds) {
    var n = 0;
    for (final a in ds) {
      if (_co[a.id] == null) n++;
    }
    return n;
  }
}

/// Giữ lại những ảnh là ảnh CHỤP MÀN HÌNH.
///
/// Android: cờ suy ra ở phía Kotlin trong một câu query MediaStore (thư mục,
/// EXIF máy ảnh, cỡ màn hình) — xem [coPhaiAnhManHinh]. iOS: bit subtype của
/// PHAsset, [isScreenshotAsset] đọc thẳng.
///
/// Kênh trả rỗng (iOS, máy ảo, host chưa có handler) thì rơi về
/// [isScreenshotAsset] cho từng ảnh, không bỏ trắng cả danh sách.
Future<List<AssetEntity>> locAnhManHinh(List<AssetEntity> vao) async {
  if (vao.isEmpty) return vao;
  final co = await coPhaiAnhManHinh([for (final a in vao) a.id]);
  return [
    for (final a in vao)
      if (co[a.id] ?? isScreenshotAsset(a)) a,
  ];
}
