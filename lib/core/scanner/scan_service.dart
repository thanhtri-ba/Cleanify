import 'dart:convert';
import 'dart:io' show File, Platform;
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';

import '../dino_engine.dart';
import '../feature_cache.dart';
import '../grouping.dart';
import 'cosine_index.dart';
import 'scan_session.dart';

enum PhaQuet { chuaQuet, dangQuet, xong, loi }

/// Quyền đọc thư viện, theo lần kiểm gần nhất của app.
///
/// `chuaBiet` là chưa kiểm lần nào — KHÁC với `chuaCap`. Giao diện không được
/// coi hai cái là một: lúc chưa biết thì chưa có gì để nói với người dùng.
///
/// `chuaHoi` (notDetermined) cũng KHÁC `chuaCap` (đã từ chối), và khác ở chỗ
/// quan trọng: khi app chưa từng hỏi quyền ảnh, iOS CHƯA tạo mục "Ảnh" trong
/// trang cài đặt của app, nên đẩy người dùng sang Cài đặt lúc đó là đẩy họ tới
/// một trang không có gì để bật. Lúc chưa hỏi thì đường duy nhất đúng là hỏi.
enum TrangThaiQuyen { chuaBiet, chuaHoi, daCap, hanChe, chuaCap }

/// Kết quả một lần gửi yêu cầu xóa tới hệ điều hành.
///
/// Giao diện PHẢI cập nhật theo [daXoa] chứ không theo danh sách đã gửi: người
/// dùng có thể hủy ở hộp thoại của hệ điều hành, hoặc hệ điều hành chỉ xóa được
/// một phần. Xem `docs/44-KNOWN-ISSUES.md` ISS-15.
class KetQuaDon {
  const KetQuaDon({
    required this.yeuCau,
    required this.daXoa,
    this.giuBaoVe = 0,
    this.giuYeuThich = 0,
    this.loi,
    this.trungLap = false,
  });

  /// Số mục thực sự được gửi đi, sau khi đã lọc ảnh được bảo vệ.
  final int yeuCau;

  /// Id hệ điều hành XÁC NHẬN đã xóa. Chỉ gồm id có trong danh sách đã gửi.
  final Set<String> daXoa;

  /// Số mục bị loại khỏi yêu cầu vì người dùng đánh dấu bảo vệ.
  final int giuBaoVe;

  /// Số mục bị loại khỏi yêu cầu vì là ảnh yêu thích và đang bật bảo vệ.
  final int giuYeuThich;

  /// Lỗi khi gọi hệ điều hành; null nghĩa là gọi được (kể cả khi bị hủy).
  final Object? loi;

  /// Yêu cầu bị bỏ qua vì đang có một lần xóa khác chạy.
  final bool trungLap;

  int get soDaXoa => daXoa.length;
  int get soGiuLai => giuBaoVe + giuYeuThich;
  bool get loiGoi => loi != null;

  /// Không gửi gì tới hệ điều hành (danh sách rỗng, hoặc bị chặn hết).
  bool get khongGui => yeuCau == 0;

  /// Đã gửi nhưng không mục nào bị xóa: người dùng hủy ở hộp thoại hệ thống.
  bool get biHuy => !loiGoi && yeuCau > 0 && daXoa.isEmpty;

  /// Xóa được một phần danh sách đã gửi.
  bool get motPhan => daXoa.isNotEmpty && daXoa.length < yeuCau;

  /// Số mục đã gửi mà hệ điều hành không xóa.
  int get conLai => yeuCau - daXoa.length;
}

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

  /// Bật lại [_suaAnhChupXoay]: thử xoay 90/180/270 cho ảnh không vào nhóm
  /// nào, và THAY embedding nếu một góc đạt cosine ≥ anyTimeCosine.
  ///
  /// BẬT. Đo trên máy thật 19/11/2026: một tấm chụp xoay ngang có cosine
  /// 0,5651 với loạt của nó, xoay lại thì lên 0,9838 và vào đúng nhóm.
  ///
  /// Đây là thứ duy nhất trong lần quét ghi đè đặc trưng của một ảnh, nên khi
  /// nghi gom sai thì đổi thành false là loại được một biến.
  static const bool thuXoayAnhLe = true;

  /// Ngưỡng nhận một góc xoay trong [_suaAnhChupXoay].
  ///
  /// Thấp hơn [GroupingConfig.anyTimeCosine] có chủ ý. Đo trên máy thật
  /// (21/11/2026), cosine cao nhất sau khi xoay:
  ///
  ///   khớp thật      0,9985 · 0,8873
  ///   không khớp     0,7357 · 0,6975 · 0,6037 · 0,5802 · 0,1495 · 0,1134
  ///
  /// Giữa 0,89 và 0,74 là một khoảng trống rộng, nên 0,85 tách sạch hai bên.
  /// Mức 0,94 cũ bỏ sót tấm 0,8873 — một ảnh chụp ngang cùng loạt.
  ///
  /// Nới ở đây ít rủi ro: chỉ áp cho ảnh ĐANG KHÔNG thuộc nhóm nào, và chỉ
  /// nhét nó vào nhóm của đúng tấm nó khớp.
  static const double nguongXoay = 0.85;

  PhaQuet pha = PhaQuet.chuaQuet;
  String? loi;

  int tongAnh = 0;
  int daQuet = 0;

  /// Tiến độ 0..1 theo CÔNG VIỆC, không theo số ảnh đã đi qua.
  ///
  /// [daQuet] đếm ảnh đã đi qua vòng lặp, mà hai đường trong vòng lặp lệch nhau
  /// cả trăm lần: ảnh có sẵn trong đệm chỉ tốn một lần tra map trong RAM, ảnh
  /// mới phải lấy thumbnail, giải mã rồi chạy DINOv2. Chia theo số ảnh thì một
  /// thư viện từng quét dở sẽ thấy thanh bay lên đúng chỗ lần trước dừng — phần
  /// đệm chạy hết trong một giây — rồi đứng bò từ đó.
  double tienDo = 0;

  /// Chi phí tương đối của một ảnh phải chạy model so với một ảnh lấy từ đệm.
  ///
  /// DINOv2 ở 168 px đo được ~84 ms mỗi ảnh, cộng thumbnail và giải mã là
  /// khoảng 90-120 ms; một lần tra map thì dưới 1 ms. Con số chính xác không
  /// quan trọng: dù đặt bao nhiêu thì tiến độ vẫn bắt đầu ở 0 và kết thúc ở 1,
  /// nó chỉ quyết định phần giữa chia ra sao. Để 90 là phía an toàn (nói nhẹ
  /// hơn thực tế) nên thanh không giật.
  static const double _giaAnhMoi = 90;
  static const double _giaAnhDem = 1;

  double _congViecTong = 0;
  double _congViecXong = 0;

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

  /// Quyền đọc thư viện theo lần kiểm gần nhất, để giao diện biết nên hiện thẻ
  /// xin quyền, ghi chú phạm vi giới hạn, hay không hiện gì.
  TrangThaiQuyen trangThaiQuyen = TrangThaiQuyen.chuaBiet;

  bool get coQuyen =>
      trangThaiQuyen == TrangThaiQuyen.daCap ||
      trangThaiQuyen == TrangThaiQuyen.hanChe;

  /// Đọc trạng thái quyền hiện tại, KHÔNG bật hộp thoại hệ thống.
  ///
  /// Gọi khi mở app và mỗi lần quay lại app: người dùng có thể vừa đổi quyền
  /// trong Cài đặt, nên không được tin trạng thái đã ghi từ lần trước.
  Future<TrangThaiQuyen> kiemQuyen() async {
    try {
      _datQuyen(
        await PhotoManager.getPermissionState(
          requestOption: const PermissionRequestOption(),
        ),
      );
    } catch (e) {
      // Không đọc được thì giữ nguyên trạng thái đã biết, không kết luận là
      // mất quyền: kết luận sai sẽ ẩn hết ảnh của người dùng.
      debugPrint('[quyen] không đọc được trạng thái: $e');
    }
    return trangThaiQuyen;
  }

  /// Xin quyền, CÓ bật hộp thoại hệ thống. Chỉ gọi khi người dùng vừa yêu cầu.
  Future<TrangThaiQuyen> xinQuyen() async {
    try {
      _datQuyen(await PhotoManager.requestPermissionExtend());
    } catch (e) {
      debugPrint('[quyen] xin quyền lỗi: $e');
    }
    return trangThaiQuyen;
  }

  /// Một chỗ duy nhất quy đổi [PermissionState] sang trạng thái của app, để
  /// `quyenHanChe` và [trangThaiQuyen] không bao giờ lệch nhau.
  void _datQuyen(PermissionState q) {
    quyenHanChe = q == PermissionState.limited;
    trangThaiQuyen = switch (q) {
      PermissionState.authorized => TrangThaiQuyen.daCap,
      PermissionState.limited => TrangThaiQuyen.hanChe,
      PermissionState.notDetermined => TrangThaiQuyen.chuaHoi,
      // denied và restricted: hệ thống sẽ không hỏi lại trên iOS.
      _ => TrangThaiQuyen.chuaCap,
    };
    notifyListeners();
  }

  /// Chưa đọc được thư viện, vì chưa hỏi hoặc đã bị từ chối. Giao diện dùng
  /// getter này để quyết định có hiện thẻ xin quyền hay không; còn hiện NÚT nào
  /// trong thẻ thì phải phân biệt tiếp hai trạng thái đó.
  bool get thieuQuyen =>
      trangThaiQuyen == TrangThaiQuyen.chuaHoi ||
      trangThaiQuyen == TrangThaiQuyen.chuaCap;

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

  /// Phiên quét gần nhất dừng do người dùng hủy, không phải chạy hết.
  bool daHuyLanQuet = false;

  /// Số ảnh vượt [gioiHanAnh] nên lần quét gần nhất chưa đụng tới.
  int anhChuaQuet = 0;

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

  /// Phanh chống nối lan, KHÁC NHAU theo nền.
  ///
  /// iOS có hai tín hiệu độc lập: cosine của DINOv2 và feature print của Apple
  /// Vision ([GroupingConfig.useVisionGate], `visionLimit` 1,10). Android chỉ
  /// có cosine — `_vision()` trả rỗng nên `visionOk` luôn cho qua. Cùng ngưỡng
  /// 0,90, iOS gom đúng còn Android gom lan thành một nhóm 23 ảnh (đo
  /// 19/11/2026).
  ///
  /// Bù cho Android bằng [GroupingConfig.meanGuard] thay vì nâng ngưỡng
  /// cosine. Nhóm 23 ảnh đó hình thành vì MỘT cặp may mắn kéo hai cụm vào
  /// nhau; `meanGuard` bắt cosine TRUNG BÌNH của mọi cặp chéo giữa hai nhóm
  /// phải đạt mức này, nên một cặp lẻ không kéo nổi cả cụm. Loạt chụp thật thì
  /// trung bình 0,9+ nên không bị chặn.
  ///
  /// Đã thử dHash làm tín hiệu thứ hai và bỏ: cặp ĐÁNG gom trong log lệch 105
  /// bit, cặp đáng ngờ lệch 121 bit — hai mức nằm sát nhau, không tách được.
  ///
  /// KẾT LUẬN sau một tối dò (19-20/11/2026): trên Android, với chỉ một tín
  /// hiệu, KHÔNG có ngưỡng nào vừa ý cả hai chiều.
  ///
  ///   0,90 -> gom lan, một nhóm 23 ảnh, kể cả khi siết meanGuard lên 0,78
  ///   0,94 -> mấy loạt chụp đáng lẽ chung nhóm thì bị tách
  ///
  /// Chọn 0,94 vì hai lỗi KHÔNG ngang giá nhau trong một app dọn ảnh: gom
  /// thừa dẫn tới xóa nhầm ảnh không phải bản sao, còn gom thiếu chỉ là bỏ sót
  /// — khó chịu nhưng không mất gì.
  ///
  /// Muốn Android bằng iOS thì phải thêm một tín hiệu độc lập với embedding,
  /// không phải chỉnh số. dHash đã thử và không dùng được: cặp đáng gom lệch
  /// 105 bit, cặp đáng ngờ lệch 121 bit.
  /// iOS hạ ngưỡng cặp đôi xuống 0,90 được vì còn feature print của Apple
  /// Vision canh ([GroupingConfig.useVisionGate]); Android chỉ có cosine nên
  /// giữ nguyên bộ mặc định.
  ///
  /// ĐỪNG siết meanGuard / memberFloor cho Android để chống gom lan. Đã thử
  /// 0,78 và 0,80 ngày 20/11/2026: chúng chặn luôn ẢNH CHỤP XOAY mà
  /// [_suaAnhChupXoay] vừa cứu được. Một tấm xoay khớp 0,98 với đúng một tấm
  /// trong nhóm và chỉ 0,6-0,8 với các tấm còn lại, nên cosine TRUNG BÌNH của
  /// nó tụt dưới meanGuard và lần nhập bị từ chối; `_prune` với memberFloor
  /// cao thì đá nốt nó ra. Hai phanh đó không phân biệt được "ảnh lạ" với
  /// "ảnh đúng nhưng chỉ giống một thành viên".
  ///
  /// Muốn chống gom lan trên Android thì phải thêm tín hiệu thứ hai, không
  /// phải siết phanh — xem ghi chú ở cuối file.
  static GroupingConfig get _nenTang => Platform.isIOS
      ? const GroupingConfig(anyTimeCosine: 0.90)
      : const GroupingConfig();

  GroupingConfig get cauHinh => nguongMoi(_nenTang, nguong);

  bool get dangChay => pha == PhaQuet.dangQuet;

  /// Ảnh người dùng tự đánh dấu bảo vệ: không bao giờ bị dọn, kể cả khi bấm
  /// "xóa tất cả ảnh còn lại". Sống theo phiên, không ghi ra đĩa.
  final Set<String> anhBaoVe = <String>{};

  bool duocBaoVe(String id) => anhBaoVe.contains(id);

  /// Ảnh KHÔNG được phép đưa vào yêu cầu xóa: người dùng đã đánh dấu bảo vệ,
  /// hoặc đang bật [baoVeYeuThich] và ảnh là ảnh yêu thích.
  ///
  /// Mọi nhãn nút, số liệu dung lượng và danh sách gửi đi phải dùng chung hàm
  /// này để ba chỗ không nói ba số khác nhau. [xoa] lọc lại lần nữa ngay trước
  /// khi gọi hệ điều hành, nên một đường dọn quên lọc cũng không xóa mất ảnh.
  bool biChanXoa(AssetEntity a) =>
      duocBaoVe(a.id) || (baoVeYeuThich && a.isFavorite);

  /// Số ảnh bị giữ lại ở lần xóa gần nhất vì người dùng đánh dấu bảo vệ.
  int baoVeDaGiu = 0;

  bool _dangXoa = false;

  /// Đang gửi một yêu cầu xóa: giao diện vô hiệu hóa nút để không gửi lặp khi
  /// người dùng nhấn nhiều lần.
  bool get dangXoa => _dangXoa;

  void doiBaoVe(String id) {
    if (!anhBaoVe.remove(id)) anhBaoVe.add(id);
    notifyListeners();
  }

  /// Ảnh vừa đọc xong. Màn quét lấy nó làm ảnh xem trước, để người dùng thấy
  /// máy đang thực sự đọc ảnh của mình chứ không chỉ thấy một con số nhảy.
  AssetEntity? get anhVuaQuet => _anh.isEmpty ? null : _anh.last;
  List<AssetEntity> get tatCaAnh => List.unmodifiable(_anh);

  DateTime? _batDau;

  /// Thời gian quét còn lại, ước từ tốc độ thật của chính máy này.
  ///
  /// Không đoán theo hằng số: tốc độ mỗi ảnh đổi theo Core ML có dựng được hay
  /// không, theo ảnh đã nằm sẵn trong đệm, và theo máy. Null khi chưa đủ dữ
  /// liệu để ước (dưới 12 ảnh thì số nhảy loạn, thà không hiện).
  Duration? get conLai {
    final bd = _batDau;
    if (bd == null || pha != PhaQuet.dangQuet) return null;
    // Ước theo CÔNG VIỆC chứ không theo số ảnh. 1.000 ảnh lấy từ đệm và 1.000
    // ảnh phải chạy model chênh nhau cả trăm lần, nên trung bình trên số ảnh sẽ
    // hứa "còn 2 giây" ngay sau khi đốt xong phần đệm rồi chạy thêm mười phút.
    if (daQuet < 12 || _congViecTong <= 0 || _congViecXong <= 0) return null;
    final conViec = _congViecTong - _congViecXong;
    if (conViec <= 0) return null;
    final troi = DateTime.now().difference(bd).inMilliseconds;
    if (troi <= 0) return null;
    final moiViec = troi / _congViecXong;
    return Duration(milliseconds: (moiViec * conViec).round());
  }

  /// Số ảnh nằm trong một nhóm nào đó.
  int get anhTrongNhom => nhom.fold(0, (n, g) => n + g.items.length);

  /// Bản thừa của mọi nhóm (mỗi nhóm giữ ảnh đầu), ĐÃ loại ảnh được bảo vệ.
  ///
  /// Đây là tập "đủ điều kiện dọn": số nhóm, số ảnh, dung lượng ước tính và
  /// nhãn nút xóa phải lấy từ cùng một chỗ, nếu không màn Trang chủ, Thư viện
  /// và Bộ nhớ sẽ hiện ba số khác nhau trên cùng một dữ liệu.
  List<DuplicateItem> get banThuaDuocDon => [
    for (final g in nhom)
      for (final e in g.items.skip(1))
        if (!biChanXoa(e.asset)) e,
  ];

  /// Số ảnh xóa được nếu mỗi nhóm giữ lại một ảnh, trừ ảnh được bảo vệ.
  int get anhXoaDuoc => banThuaDuocDon.length;

  /// Byte thu hồi được. 0 khi chưa đọc được kích thước (máy ảo, Android).
  ///
  /// Là dung lượng ƯỚC TÍNH của phần đủ điều kiện dọn, không phải dung lượng
  /// đã giải phóng: chỉ sau khi hệ điều hành xác nhận xóa mới có số thật.
  int get byteXoaDuoc {
    var tong = 0;
    for (final e in banThuaDuocDon) {
      tong += _kichThuoc[e.asset.id] ?? 0;
    }
    return tong;
  }

  /// Dung lượng một ảnh (byte), null khi chưa đọc được.
  int? kichThuoc(String id) => _kichThuoc[id];

  /// Byte thu hồi được riêng từ nhóm trùng từng byte, trừ ảnh được bảo vệ.
  int get byteTrungTuyetDoi {
    var tong = 0;
    for (final g in nhomTrungTuyetDoi) {
      for (final e in g.items.skip(1)) {
        if (biChanXoa(e.asset)) continue;
        tong += _kichThuoc[e.asset.id] ?? 0;
      }
    }
    return tong;
  }

  /// Nhóm mà mọi ảnh đều trùng từng byte với ảnh đại diện.
  List<DuplicateGroup> get nhomTrungTuyetDoi => [
    for (final g in nhom)
      if (g.allExact) g,
  ];

  void huy() {
    _huy = true;
    tamDung = false;
    notifyListeners();
  }

  void doiTamDung() {
    tamDung = !tamDung;
    notifyListeners();
  }

  /// Ảnh, nhóm và dung lượng của lần quét hiện tại, dưới dạng dữ liệu JSON.
  /// Dùng để lưu xuống máy; [khoiPhuc] nạp lại đúng những thứ này.
  Map<String, dynamic> anhChup() => {
    'tong': tongAnh,
    'anh': [
      for (final a in _anh)
        {'id': a.id, 'w': a.width, 'h': a.height, 't': a.typeInt},
    ],
    'nhom': [
      for (final g in nhom)
        {
          'kind': g.kind.name,
          'items': [
            for (final e in g.items)
              {
                'id': e.asset.id,
                'exact': e.exact,
                'sim': e.similarity,
                'model': e.byModel,
                'goc': e.viaOriginal,
                'cos': e.modelCosine,
                'ham': e.pdqHamming,
              },
          ],
        },
    ],
    'kichThuoc': _kichThuoc,
    'baoVe': anhBaoVe.toList(),
  };

  /// Nạp lại một lần quét đã lưu, để thư viện hiện ảnh sau khi mở app lại.
  /// Trả về false nếu dữ liệu không dùng được; khi đó app vẫn ở trạng thái chưa quét.
  bool khoiPhuc(Map<String, dynamic> s) {
    if (pha == PhaQuet.dangQuet) return false;
    try {
      final theoId = <String, AssetEntity>{};
      final anh = <AssetEntity>[];
      for (final m in (s['anh'] as List).cast<Map>()) {
        final a = AssetEntity(
          id: m['id'] as String,
          typeInt: m['t'] as int,
          width: m['w'] as int,
          height: m['h'] as int,
        );
        theoId[a.id] = a;
        anh.add(a);
      }
      final gs = <DuplicateGroup>[];
      for (final g in (s['nhom'] as List).cast<Map>()) {
        final items = <DuplicateItem>[];
        for (final e in (g['items'] as List).cast<Map>()) {
          final a = theoId[e['id']];
          if (a == null) continue; // Ảnh không còn trong dữ liệu đã lưu.
          items.add(
            DuplicateItem(
              a,
              exact: e['exact'] as bool,
              similarity: (e['sim'] as num?)?.toDouble(),
              byModel: e['model'] as bool,
              viaOriginal: e['goc'] as bool,
              modelCosine: (e['cos'] as num?)?.toDouble(),
              pdqHamming: e['ham'] as int?,
            ),
          );
        }
        if (items.length >= 2) {
          gs.add(
            DuplicateGroup(
              items,
              kind: GroupKind.values.byName(g['kind'] as String),
            ),
          );
        }
      }
      if (anh.isEmpty) return false;
      _anh
        ..clear()
        ..addAll(anh);
      _kichThuoc
        ..clear()
        ..addAll({
          for (final e in (s['kichThuoc'] as Map).entries)
            e.key as String: (e.value as num).toInt(),
        });
      anhBaoVe
        ..clear()
        ..addAll((s['baoVe'] as List).cast<String>());
      nhom = gs;
      tongAnh = s['tong'] as int;
      daQuet = tongAnh;
      tienDo = 1;
      khongDocDuoc = 0;
      loi = null;
      pha = PhaQuet.xong;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Đối chiếu phiên vừa [khoiPhuc] với quyền và thư viện thật của máy.
  ///
  /// [khoiPhuc] dựng `AssetEntity` từ dữ liệu đã lưu, nên chúng chỉ có id và
  /// khổ ảnh: không có ngày chụp và KHÔNG có cờ yêu thích, vì vậy "không xóa
  /// ảnh yêu thích" sẽ không chặn được gì nếu cứ dùng bản dựng đó để xóa. Ảnh
  /// cũng có thể đã bị xóa hoặc không còn được phép đọc từ lần mở trước.
  ///
  /// Hàm này đọc thư viện MỘT lần, thay bản dựng bằng asset thật và bỏ những
  /// ảnh không còn thấy. Không xin quyền: chỉ đọc trạng thái hiện tại, để mở
  /// app không bật hộp thoại hệ thống. Mất quyền thì bỏ phiên đã lưu thay vì
  /// hiện tiếp dữ liệu cũ.
  Future<void> doiChieuPhien() async {
    if (pha != PhaQuet.xong || _anh.isEmpty) return;
    final PermissionState quyen;
    try {
      quyen = await PhotoManager.getPermissionState(
        requestOption: const PermissionRequestOption(),
      );
    } catch (e) {
      // Không đọc được trạng thái quyền thì không kết luận gì: giữ nguyên
      // phiên, lần quét sau sẽ xin quyền và báo lỗi đúng chỗ.
      debugPrint('[khoiPhuc] không đọc được quyền: $e');
      return;
    }
    _datQuyen(quyen);
    if (!quyen.hasAccess) {
      _boPhien();
      return;
    }
    List<AssetEntity> hienCo;
    try {
      final album = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        onlyAll: true,
        // Phải khai orders, xem ghi chú ở [quet].
        filterOption: FilterOptionGroup(
          orders: [
            const OrderOption(type: OrderOptionType.createDate, asc: false),
          ],
        ),
      );
      if (album.isEmpty) {
        _boPhien();
        return;
      }
      final so = await album.first.assetCountAsync;
      hienCo = await album.first.getAssetListRange(
        start: 0,
        end: so > gioiHanAnh ? gioiHanAnh : so,
      );
    } catch (e) {
      // Đọc không được thì GIỮ NGUYÊN phiên đã lưu: chưa có bằng chứng nào
      // cho thấy ảnh đã mất, và xóa kết quả ở đây là tự làm mất trạng thái.
      debugPrint('[khoiPhuc] không đọc được thư viện: $e');
      return;
    }
    // Người dùng đã bấm quét lại trong lúc đọc: để lần quét đó quyết định.
    if (pha != PhaQuet.xong) return;
    final that = {for (final a in hienCo) a.id: a};
    final giuLai = <AssetEntity>[];
    for (final a in _anh) {
      final m = that[a.id];
      if (m != null) giuLai.add(m);
    }
    anhMatSauKhoiPhuc = _anh.length - giuLai.length;
    if (giuLai.isEmpty) {
      _boPhien();
      return;
    }
    _anh
      ..clear()
      ..addAll(giuLai);
    final con = {for (final a in giuLai) a.id};
    // Giữ _dacTrung khớp _anh theo chỉ số: _gomLai ghép hai danh sách theo
    // cùng chỉ số, bỏ ảnh ở một bên mà không bỏ ở bên kia là lệch nhóm. Phiên
    // khôi phục từ đĩa thì _dacTrung rỗng nên dòng này không làm gì.
    _dacTrung.removeWhere((f) => !con.contains(f.id));
    _kichThuoc.removeWhere((id, _) => !con.contains(id));
    anhBaoVe.removeWhere((id) => !con.contains(id));
    nhom = [for (final g in nhom) ?_thayAsset(g, that)];
    tongAnh = _anh.length;
    daQuet = tongAnh;
    notifyListeners();
  }

  /// Số ảnh của phiên đã lưu không còn đọc được sau khi [doiChieuPhien].
  int anhMatSauKhoiPhuc = 0;

  /// Thay asset dựng-từ-dữ-liệu-lưu trong một nhóm bằng asset thật; bỏ ảnh
  /// không còn thấy. Null khi nhóm còn dưới 2 ảnh.
  DuplicateGroup? _thayAsset(DuplicateGroup g, Map<String, AssetEntity> that) {
    final items = <DuplicateItem>[];
    for (final e in g.items) {
      final a = that[e.asset.id];
      if (a == null) continue;
      items.add(
        DuplicateItem(
          a,
          exact: e.exact,
          similarity: e.similarity,
          byModel: e.byModel,
          viaOriginal: e.viaOriginal,
          modelCosine: e.modelCosine,
          pdqHamming: e.pdqHamming,
        ),
      );
    }
    return items.length >= 2 ? DuplicateGroup(items, kind: g.kind) : null;
  }

  /// Bỏ phiên đã khôi phục: dữ liệu lưu không còn khớp quyền hoặc thư viện
  /// hiện tại, nên app trở về trạng thái chưa quét thay vì hiện ảnh cũ.
  void _boPhien() {
    _anh.clear();
    _dacTrung.clear();
    _kichThuoc.clear();
    anhBaoVe.clear();
    nhom = const [];
    tongAnh = 0;
    daQuet = 0;
    tienDo = 0;
    pha = PhaQuet.chuaQuet;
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
    tienDo = 0;
    _congViecTong = 0;
    _congViecXong = 0;
    buoc = 0;
    taiSuDung = 0;
    khongDocDuoc = 0;
    thieuVision = 0;
    quyenHanChe = false;
    daHuyLanQuet = false;
    anhChuaQuet = 0;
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
      // Ghi trạng thái TRƯỚC khi ném lỗi: giao diện cần biết là thiếu quyền để
      // hiện thẻ xin quyền, chứ một dòng chữ lỗi thì người dùng không làm gì
      // được với nó.
      //
      // `hasAccess` đúng cho cả `limited`, nên quét vẫn chạy — chỉ là chạy trên
      // tập ảnh đã chọn.
      _datQuyen(quyen);
      if (!quyen.hasAccess) {
        throw StateError('Cần cấp quyền đọc ảnh. Mở tab Cài đặt để cấp quyền.');
      }
      final album = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        onlyAll: true,
        // PHẢI khai thứ tự, dù mình không quan tâm sắp xếp thế nào.
        //
        // `FilterOptionGroup.orders` mặc định là danh sách RỖNG. Phía Android
        // của photo_manager vẫn ghép chuỗi "ORDER BY" vào câu truy vấn rồi mới
        // nối LIMIT/OFFSET, nên khi orders rỗng nó sinh ra
        //     ... ORDER BY LIMIT 332 OFFSET 0
        // SQLite từ chối ngay: near "LIMIT": syntax error. Máy nào dính thì
        // getAssetListRange ném PlatformException và lần quét chết từ đầu.
        // Bản vá upstream chưa ra, 3.12.0 vẫn còn lỗi, nên tự khai ở đây.
        filterOption: FilterOptionGroup(
          orders: [
            const OrderOption(type: OrderOptionType.createDate, asc: false),
          ],
        ),
      );
      if (album.isEmpty) throw StateError('Không tìm thấy ảnh nào.');

      final soLuong = await album.first.assetCountAsync;
      // Vượt giới hạn thì quét PHẦN ĐƯỢC HỖ TRỢ rồi nói rõ còn bao nhiêu chưa
      // quét, thay vì từ chối quét và trả về một dòng lỗi. Người dùng có thư
      // viện lớn vẫn dùng được app, và con số còn lại không bị giấu đi.
      anhChuaQuet = soLuong > gioiHanAnh ? soLuong - gioiHanAnh : 0;
      final assets = await album.first.getAssetListRange(
        start: 0,
        end: soLuong > gioiHanAnh ? gioiHanAnh : soLuong,
      );
      tongAnh = assets.length;
      buoc = 1;
      notifyListeners();

      model = DinoEmbedder(useDinoV2: true);
      await model.load();
      final daTai = model;
      backend = daTai.backend;
      notifyListeners();

      final cache = await FeatureCache.open();

      // Biết TRƯỚC ảnh nào đã có trong đệm, để cân tiến độ theo công việc thật.
      // Chỉ là `assets.length` lần tra map trong RAM — với 30.000 ảnh mất chưa
      // tới một phần nghìn giây, nên không đáng tiếc so với việc có một con số
      // phần trăm nói đúng.
      var viec = 0.0;
      for (final a in assets) {
        viec += cache.get(a.id) == null ? _giaAnhMoi : _giaAnhDem;
      }
      _congViecTong = viec;
      _congViecXong = 0;
      tienDo = 0;
      notifyListeners();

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
          // Vẫn không tin cờ lưu trong đệm — đệm cũ có thể mang cờ của một
          // luật khác, mà `grouping` tách camera với ảnh màn hình thành hai
          // danh sách không so chéo nên lệch cờ là không bao giờ gom được.
          final co = isScreenshotAsset(a);
          final dung = (co == daCo.screenshot)
              ? daCo
              : PhotoFeatures(
                  id: daCo.id,
                  embedding: daCo.embedding,
                  visual: daCo.visual,
                  taken: daCo.taken,
                  screenshot: co,
                  perceptualHash: daCo.perceptualHash,
                  contentHash: daCo.contentHash,
                );
          if (dung != daCo) cache.put(dung);
          _anh.add(a);
          _dacTrung.add(dung);
          taiSuDung++;
        }

        // Một lô hỏng thì BỎ LÔ ĐÓ, không để chết cả lần quét.
        //
        // Rời app giữa lúc quét là chuyện bình thường, và khi đó iOS treo tiến
        // trình: PhotoKit trả null hoặc ném lỗi, phiên Core ML có thể bị thu
        // hồi, `Isolate.run` bị cắt ngang. Trước đây mọi lỗi đó rơi thẳng vào
        // catch ngoài cùng, nên quay lại app là thấy màn báo lỗi và mất sạch
        // kết quả của mấy trăm ảnh đã xử lý xong.
        try {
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
            final dauVao = await dinoPreprocessBatch(
              bytes,
              kho: [
                for (final a in chuaCoTrongDem)
                  (w: a.width, h: a.height, orientation: a.orientation),
              ],
            );
            final hopLe = <int>[
              for (var i = 0; i < chuaCoTrongDem.length; i++)
                if (dauVao[i].input != null) i,
            ];
            if (hopLe.isNotEmpty) {
              final vectors = await model.embed([
                for (final i in hopLe) dauVao[i].input!,
              ]);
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
        } catch (e) {
          // Giữ nguyên những ảnh đã xong, bỏ qua lô này.
          debugPrint('[quet] bỏ lô ${dau ~/ coLo}: $e');
        }

        daQuet = dau + lo.length;
        // Ảnh phải chạy model nặng hơn ảnh lấy từ đệm, nên cộng theo giá của
        // từng loại. `chuaCoTrongDem` là phần của lô này KHÔNG có trong đệm,
        // tức phần đã phải chạy model — cùng một phép thử với lúc đếm tổng ở
        // trên, nên cộng hết các lô lại đúng bằng `_congViecTong`, tiến độ chạm
        // 1,0 không lệch.
        //
        // Lô ném lỗi (dòng catch bên dưới) cũng cộng đủ giá dù nó hỏng sớm và
        // chưa chạy model. Cố tình: có vậy tiến độ mới về đúng 100% khi quét
        // xong, thay vì dừng ở 85% vì mấy trăm ảnh iCloud chưa tải. Cái giá là
        // một thư viện nhiều ảnh đọc không được vẫn thấy tiến độ nhảy — số ảnh
        // hỏng nằm ở `khongDocDuoc`, nhưng chưa màn nào hiện nó ra.
        _congViecXong +=
            chuaCoTrongDem.length * _giaAnhMoi +
            (lo.length - chuaCoTrongDem.length) * _giaAnhDem;
        tienDo = _congViecTong <= 0
            ? 0
            : (_congViecXong / _congViecTong).clamp(0.0, 1.0).toDouble();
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
      if (thuXoayAnhLe) await _suaAnhChupXoay(daTai);
      await _docKichThuoc();

      khongDocDuoc = assets.length - _anh.length;
      _inChanDoanGom(assets);
      lanQuetGanNhat = DateTime.now();
      // Ghi lại việc phiên này dừng giữa chừng: kết quả hiển thị chỉ gồm phần
      // đã xử lý xong, và giao diện phải nói ra điều đó.
      daHuyLanQuet = _huy;
      pha = PhaQuet.xong;
    } catch (e) {
      // Đã có đủ đặc trưng để gom thì CỨU lấy kết quả thay vì báo lỗi trắng:
      // lỗi ở đoạn cuối (đọc kích thước, sửa ảnh xoay, hoặc app bị treo lúc
      // rời đi) không làm hỏng những gì đã tính xong.
      if (_dacTrung.length >= 2) {
        debugPrint('[quet] lỗi ở đoạn cuối, vẫn trả kết quả đã có: $e');
        try {
          _daApDung = 0;
          await _gomLai();
        } catch (_) {
          // Gom cũng hỏng nốt thì mới chịu thua.
        }
        if (nhom.isNotEmpty) {
          loi = null;
          lanQuetGanNhat = DateTime.now();
          pha = PhaQuet.xong;
        } else {
          loi = e.toString().replaceFirst('Bad state: ', '');
          pha = PhaQuet.loi;
        }
      } else {
        loi = e.toString().replaceFirst('Bad state: ', '');
        pha = PhaQuet.loi;
      }
    } finally {
      await model?.close();
      // photo_manager tự lưu file ảnh/thumbnail của từng asset vào thư mục cache
      // của app và không xóa; trên Android nó chiếm vài trăm KB mỗi ảnh. Đặc
      // trưng đã nằm trong FeatureCache nên xóa đệm này không làm chậm lần quét sau.
      if (Platform.isAndroid) {
        try {
          await PhotoManager.clearFileCache();
        } catch (_) {
          // Không xóa được thì thôi, lần sau thử lại.
        }
      }
      notifyListeners();
    }
  }

  /// TẠM (19/11/2026) — in ra console lý do một ảnh không vào được nhóm.
  ///
  /// Dựng để tìm vì sao ảnh thêm vào SAU một lần quét không nối được vào nhóm
  /// cũ. Chỉ chạy trong bản debug, không ảnh hưởng bản release. Xóa khi xong.
  ///
  /// Đọc trong terminal đang chạy `flutter run`, lọc bằng `[gom]`:
  ///   · không thấy ảnh trong danh sách     -> ảnh bị rơi trước bước gom
  ///   · cos >= 0,99 mà "CHƯA vào nhóm"     -> lỗi ở join/_prune
  ///   · cos 0,94-0,99, dHash > 8, lệch > 1 giờ -> cửa sổ anyTimeWindow
  ///   · cos < 0,94                         -> tiền xử lý, không phải luật gom
  ///   · screenshot của hai ảnh khác nhau   -> lệch cờ, hai danh sách riêng
  void _inChanDoanGom(List<AssetEntity> assets) {
    if (!kDebugMode) return;
    final trongNhom = <String>{
      for (final g in nhom)
        for (final e in g.items) e.asset.id,
    };
    final daDoc = {for (final a in _anh) a.id};
    final roi = [
      for (final a in assets)
        if (!daDoc.contains(a.id)) a,
    ];
    debugPrint(
      '[gom] tổng ${assets.length} · đọc được ${_anh.length} · '
      'rơi ${roi.length} · nhóm ${nhom.length}',
    );
    _inViSaoKhongNhap();
    for (final a in roi.take(5)) {
      debugPrint(
        '[gom] RƠI trước khi gom (không đọc được): ${a.title ?? a.id}',
      );
    }
    final moiNhat = List.of(_anh)
      ..sort((x, y) => y.createDateTime.compareTo(x.createDateTime));
    final canXem = <String>{
      for (final a in moiNhat.take(3)) a.id,
      for (final a in _anh)
        if (!trongNhom.contains(a.id)) a.id,
    };
    for (final id in canXem.take(8)) {
      final i = _anh.indexWhere((a) => a.id == id);
      if (i < 0) continue;
      final f = _dacTrung[i];
      final gan = <({int j, double cos, int bit})>[];
      for (var j = 0; j < _dacTrung.length; j++) {
        if (j == i) continue;
        gan.add((
          j: j,
          cos: embeddingCosine(f.embedding, _dacTrung[j].embedding),
          bit: hashDistance(f.perceptualHash, _dacTrung[j].perceptualHash),
        ));
      }
      gan.sort((x, y) => y.cos.compareTo(x.cos));
      debugPrint(
        '[gom] ${_anh[i].title ?? id} · '
        '${trongNhom.contains(id) ? "ĐÃ vào nhóm" : "CHƯA vào nhóm"} · '
        'screenshot ${f.screenshot} · chụp ${f.taken} · '
        'asset ${_anh[i].width}x${_anh[i].height} · '
        'orientation ${_anh[i].orientation}',
      );
      for (final g in gan.take(3)) {
        final khac = _dacTrung[g.j];
        debugPrint(
          '[gom]    ↔ ${_anh[g.j].title ?? khac.id} · '
          'cos ${g.cos.toStringAsFixed(4)} · dHash ${g.bit} bit · '
          'screenshot ${khac.screenshot} · '
          'lệch ${f.taken.difference(khac.taken).abs().inMinutes} phút',
        );
      }
    }
  }

  /// Ảnh bị CHỤP XOAY so với loạt của nó: thử lại ở 90/180/270 độ.
  ///
  /// Embedding của DINOv2 không bất biến với xoay — cùng một cảnh xoay 90° chỉ
  /// cho cosine 0,3-0,6, dưới mọi ngưỡng gom. Đo trên máy thật: một tấm tự
  /// sướng chụp xoay ngang cho cosine 0,5651 với chính loạt của nó. Không
  /// ngưỡng nào chạm tới được, và dHash cũng vô dụng vì đây không phải bản sao
  /// mà là một kiểu chụp khác.
  ///
  /// Nên: quét xong bình thường, rồi CHỈ những ảnh không vào nhóm nào mới chạy
  /// lại model ở ba góc còn lại. Thường chỉ vài tấm nên gần như không tốn thêm
  /// thời gian; chặn ở 40 ảnh để thư viện toàn ảnh lẻ không kéo dài vô hạn.
  ///
  /// Chỉ nhận góc xoay nào đạt ít nhất [GroupingConfig.anyTimeCosine] với một
  /// ảnh ĐÃ nằm trong nhóm — tức có bằng chứng rõ là cùng cảnh. Sau đó chỉ
  /// thay embedding rồi gom lại như thường, KHÔNG mở thêm đường nối nào: mọi
  /// luật thời gian, meanGuard và _prune vẫn quyết như cũ.
  Future<void> _suaAnhChupXoay(DinoEmbedder model) async {
    final trongNhom = <String>{
      for (final g in nhom)
        for (final e in g.items) e.asset.id,
    };
    if (trongNhom.isEmpty) {
      debugPrint('[xoay] bỏ qua: chưa có nhóm nào để đối chiếu');
      return;
    }
    final le = <int>[
      for (var i = 0; i < _anh.length; i++)
        if (!trongNhom.contains(_anh[i].id)) i,
    ];
    debugPrint('[xoay] ${le.length} ảnh chưa vào nhóm nào');
    if (le.isEmpty) return;
    if (le.length > 40) {
      debugPrint('[xoay] bỏ qua: quá 40 ảnh lẻ, sẽ quá chậm');
      return;
    }

    final canNhap = <({int anh, int vao, double cos})>[];
    for (final i in le) {
      if (_huy) return;
      final bytes = await _anh[i].thumbnailDataWithOption(_tuyChonAnhNho());
      if (bytes == null) {
        debugPrint('[xoay] ${_anh[i].title}: không đọc được ảnh nhỏ');
        continue;
      }
      final quay = await dinoPreprocessRotations(bytes);
      final hopLe = [for (final t in quay) ?t];
      if (hopLe.isEmpty) continue;
      final vectors = await model.embed(hopLe);
      var tot = -1.0;
      var khop = -1;
      Float32List? thay;
      for (final v in vectors) {
        for (var j = 0; j < _dacTrung.length; j++) {
          if (!trongNhom.contains(_anh[j].id)) continue;
          final c = embeddingCosine(v, _dacTrung[j].embedding);
          if (c > tot) {
            tot = c;
            thay = v;
            khop = j;
          }
        }
      }
      if (thay == null || tot < nguongXoay) {
        // In cả khi KHÔNG đạt: con số này cho biết xoay về rồi còn thiếu bao
        // nhiêu, tức có phải chuyện xoay hay không.
        debugPrint(
          '[xoay] ${_anh[i].title ?? _dacTrung[i].id}: xoay rồi cos cao nhất '
          '${tot.toStringAsFixed(4)} < $nguongXoay — bỏ qua',
        );
        continue;
      }
      final cu = _dacTrung[i];
      _dacTrung[i] = PhotoFeatures(
        id: cu.id,
        embedding: thay,
        visual: cu.visual,
        taken: cu.taken,
        screenshot: cu.screenshot,
        perceptualHash: cu.perceptualHash,
        contentHash: cu.contentHash,
      );
      canNhap.add((anh: i, vao: khop, cos: tot));
      debugPrint(
        '[xoay] ${_anh[i].title ?? cu.id}: xoay lại thì cos lên '
        '${tot.toStringAsFixed(4)} với ${_anh[khop].title ?? _dacTrung[khop].id}',
      );
    }
    if (canNhap.isEmpty) return;
    _daApDung = 0;
    await _gomLai();

    // Gom lại xong mà vẫn lẻ thì NHÉT THẲNG vào nhóm của tấm nó khớp.
    //
    // Thay embedding rồi gom lại từ đầu là chưa đủ: tấm ảnh xoay khớp rất cao
    // với ĐÚNG MỘT tấm trong nhóm và thấp hơn hẳn với các tấm còn lại, nên nó
    // luôn chết ở `meanGuard` (cosine trung bình với cả nhóm) hoặc bị `_prune`
    // đá ra vì lệch tâm nhóm. Hai phanh đó không phân biệt được "ảnh lạ" với
    // "ảnh đúng nhưng chỉ giống một thành viên".
    //
    // Ở đây đã biết chắc nó khớp tấm nào và khớp bao nhiêu (≥ anyTimeCosine),
    // nên không cần suy lại nữa. Chỉ nhét ảnh ĐANG LẺ, không đụng vào nhóm
    // nào đã có, nên không thể làm hỏng kết quả sẵn có.
    final daCoNhom = <String>{
      for (final g in nhom)
        for (final e in g.items) e.asset.id,
    };
    var daNhet = 0;
    for (final c in canNhap) {
      final id = _anh[c.anh].id;
      if (daCoNhom.contains(id)) continue;
      final dich = _anh[c.vao].id;
      final g = nhom.indexWhere((x) => x.items.any((e) => e.asset.id == dich));
      if (g < 0) continue;
      nhom[g].items.add(
        DuplicateItem(
          _anh[c.anh],
          exact: false,
          similarity: c.cos * 100,
          byModel: true,
          modelCosine: c.cos,
        ),
      );
      daCoNhom.add(id);
      daNhet++;
      debugPrint('[xoay] nhét ${_anh[c.anh].title ?? id} vào Nhóm ${g + 1}');
    }
    if (daNhet > 0) notifyListeners();
  }

  /// TẠM — với từng cặp nhóm, in cặp ảnh GIỐNG NHẤT giữa hai nhóm và điều
  /// kiện nào đã chặn không cho nhập chúng lại.
  ///
  /// Dựng để trả lời đúng câu "vì sao Nhóm 7 không nằm trong Nhóm 2". Chỉ xét
  /// 8 nhóm đầu và chỉ in cặp có cosine từ 0,85 trở lên, tức những lần suýt
  /// nhập — hai nhóm khác hẳn nhau thì không cần nói tới.
  void _inViSaoKhongNhap() {
    final c = cauHinh;
    final viTri = {for (var i = 0; i < _anh.length; i++) _anh[i].id: i};
    final capNhom = <({int g, int h, double cos, int phut})>[];
    for (var g = 0; g < nhom.length && g < 8; g++) {
      for (var h = g + 1; h < nhom.length && h < 8; h++) {
        var tot = -1.0;
        var bi = -1;
        var bj = -1;
        for (final x in nhom[g].items) {
          final ix = viTri[x.asset.id];
          if (ix == null) continue;
          for (final y in nhom[h].items) {
            final iy = viTri[y.asset.id];
            if (iy == null) continue;
            final cos = embeddingCosine(
              _dacTrung[ix].embedding,
              _dacTrung[iy].embedding,
            );
            if (cos > tot) {
              tot = cos;
              bi = ix;
              bj = iy;
            }
          }
        }
        if (tot < 0.85 || bi < 0) continue;
        final a = _dacTrung[bi];
        final b = _dacTrung[bj];
        final phut = a.taken.difference(b.taken).abs().inMinutes;
        final String vi;
        if (a.screenshot != b.screenshot) {
          vi =
              'LỆCH CỜ screenshot (${a.screenshot}/${b.screenshot}) '
              '-> hai danh sách riêng, không bao giờ so chéo';
        } else if (tot < c.anyTimeCosine) {
          vi = 'cosine < anyTimeCosine ${c.anyTimeCosine}';
        } else if (tot < c.anyTimeStrongCosine &&
            phut > c.anyTimeWindow.inMinutes) {
          vi =
              'cosine < anyTimeStrongCosine ${c.anyTimeStrongCosine} '
              'mà lệch > anyTimeWindow ${c.anyTimeWindow.inMinutes} phút';
        } else {
          vi =
              'đủ điều kiện nối -> bị meanGuard ${c.meanGuard} '
              'hoặc _prune memberFloor ${c.memberFloor} cắt';
        }
        capNhom.add((g: g + 1, h: h + 1, cos: tot, phut: phut));
        debugPrint(
          '[gom] Nhóm ${g + 1} (${nhom[g].items.length}) ↔ '
          'Nhóm ${h + 1} (${nhom[h].items.length}): '
          'cos ${tot.toStringAsFixed(4)} · lệch $phut phút · '
          'dHash ${hashDistance(a.perceptualHash, b.perceptualHash)} bit · $vi',
        );
      }
    }
    _inBangThuNguong(capNhom, c);
  }

  /// Bảng "nếu hạ [GroupingConfig.anyTimeCosine] xuống X thì cặp nhóm nào
  /// nhập lại", dựng từ chính các cặp vừa đo ở trên.
  ///
  /// Chỉ XẤP XỈ, đủ để chọn ngưỡng chứ không thay được một lần quét thật: nó
  /// xét đúng điều kiện của `pairPass` (cosine, và cửa sổ thời gian khi cosine
  /// chưa tới anyTimeStrongCosine), nhưng không tính nối bắc cầu qua nhóm thứ
  /// ba, cũng không tính meanGuard hay _prune — ba thứ đó chỉ làm kết quả thật
  /// KHÁC đi, nên thấy mức nào hợp thì vẫn phải quét lại một lượt để chắc.
  void _inBangThuNguong(
    List<({int g, int h, double cos, int phut})> cap,
    GroupingConfig c,
  ) {
    if (cap.isEmpty) return;
    debugPrint('[gom] NẾU HẠ anyTimeCosine (đang ${c.anyTimeCosine}):');
    for (final muc in const [0.92, 0.90, 0.88, 0.85, 0.80]) {
      final nhap = [
        for (final x in cap)
          if (x.cos >= c.anyTimeStrongCosine ||
              (x.cos >= muc && x.phut <= c.anyTimeWindow.inMinutes))
            '${x.g}↔${x.h}',
      ];
      debugPrint(
        '[gom]   $muc → nhập ${nhap.isEmpty ? "(không cặp nào)" : nhap.join(", ")}',
      );
    }
    debugPrint(
      '[gom]   Cặp lệch quá ${c.anyTimeWindow.inMinutes} phút thì hạ ngưỡng '
      'KHÔNG giúp gì — phải nới anyTimeWindow mới nhập được.',
    );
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
    // Xin cạnh dài 224 px (4:3 vẫn còn cạnh ngắn ≥ 168 để cắt giữa). Bản cũ
    // 336 px chất lượng 100 nặng vài trăm KB mỗi ảnh, và thumbnail đó bị lưu
    // lại trên máy; mô hình chỉ dùng 168 px nên không cần lớn hơn.
    return ThumbnailOption(size: const ThumbnailSize(224, 224), quality: 85);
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
    _gomLai().catchError((Object _) {}).whenComplete(() => _dangGom = false);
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
  /// Trả về false khi không mở được bảng chọn — khi đó giao diện phải chỉ
  /// người dùng sang màn Cài đặt ([moCaiDatQuyen]).
  ///
  /// `presentLimited()` chỉ có trên iOS và Android 14+ (API 34), và trên
  /// Android còn cần manifest khai READ_MEDIA_VISUAL_USER_SELECTED. Thiếu một
  /// trong hai thì nó ném lỗi hoặc không làm gì cả — trước đây lỗi rơi vào
  /// khoảng không nên bấm nút thấy im ru.
  Future<bool> chonThemAnh() async {
    var moDuoc = true;
    try {
      await PhotoManager.presentLimited();
    } catch (e) {
      moDuoc = false;
      debugPrint('[quyen] presentLimited lỗi: $e');
    }
    final quyen = await PhotoManager.getPermissionState(
      requestOption: const PermissionRequestOption(),
    );
    final truoc = quyenHanChe;
    _datQuyen(quyen);
    if (quyen.hasAccess && (!quyenHanChe || truoc)) await quet();
    return moDuoc;
  }

  /// Mở thẳng trang của app trong Cài đặt hệ thống. Đường thoát khi hệ thống
  /// không hỏi quyền lại nữa, hoặc khi bảng chọn ảnh không mở được.
  ///
  /// Trả về false khi không mở được, để giao diện nói ra đường đi thủ công —
  /// trước đây lỗi ở đây ném thẳng ra ngoài và bấm nút trông như không có gì
  /// xảy ra.
  Future<bool> moCaiDatQuyen() async {
    try {
      await PhotoManager.openSetting();
      return true;
    } catch (e) {
      debugPrint('[quyen] không mở được Cài đặt: $e');
      return false;
    }
  }

  /// Ghi đặc trưng của lần quét vừa rồi ra `dump.json` để đo ngoài thiết bị.
  ///
  /// Đúng định dạng `tool/eval_grouping.dart` đọc (xem `tool/README.md`):
  /// mỗi ảnh một bản ghi id / taken / screenshot / hash / embedding / visual,
  /// kèm `reference` rỗng để bạn tự điền nhóm đúng bằng tay.
  ///
  /// `id` ghi kèm tên file cho dễ gán nhãn — `tool` chỉ dùng nó làm khóa nên
  /// đặt gì cũng được, miễn trùng khớp với `reference`.
  ///
  /// Trả về đường dẫn file. Trên Android nằm trong thư mục ngoài của app nên
  /// `adb pull` lấy được ngay, không cần quyền gì thêm.
  Future<String> xuatDump() async {
    if (_dacTrung.isEmpty) throw StateError('Chưa có dữ liệu, hãy quét trước.');
    final thuMuc = Platform.isAndroid
        ? (await getExternalStorageDirectory() ??
              await getApplicationDocumentsDirectory())
        : await getApplicationDocumentsDirectory();
    final file = File('${thuMuc.path}/dump.json');
    final anhs = <Map<String, Object?>>[];
    for (var i = 0; i < _dacTrung.length; i++) {
      final f = _dacTrung[i];
      anhs.add({
        'id': _anh[i].title ?? f.id,
        'taken': f.taken.toUtc().toIso8601String(),
        'screenshot': f.screenshot,
        'hash': f.contentHash,
        'embedding': f.embedding.toList(),
        'visual': f.visual.toList(),
      });
    }
    // `reference` để trống: đây là phần người dùng duyệt bằng tay. Kèm sẵn
    // cách gom hiện tại để có cái mà sửa thay vì gõ từ số không.
    final goiY = [
      for (final g in nhom)
        [for (final e in g.items) (e.asset.title ?? e.asset.id)],
    ];
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert({
        'photos': anhs,
        'reference': <List<String>>[],
        '_goiY_nhomHienTai': goiY,
      }),
    );
    return file.path;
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
  ///
  /// Mọi đường dọn (Thư viện, Nhóm ảnh, chi tiết nhóm, Dọn an toàn) đi qua đây,
  /// nên đây là chốt bảo vệ cuối: [biChanXoa] được áp LẠI ngay trước khi gọi hệ
  /// điều hành, vì lựa chọn trên giao diện có thể cũ hơn trạng thái bảo vệ hiện
  /// tại. Danh sách rỗng sau khi lọc thì KHÔNG gửi yêu cầu nào.
  ///
  /// Trả về [KetQuaDon] thay vì số đếm: chỗ gọi phải biết hệ điều hành xác nhận
  /// xóa những id NÀO. Dùng số đã gửi làm số đã xóa sẽ làm giao diện mất ảnh
  /// khi người dùng hủy hoặc khi chỉ xóa được một phần.
  Future<KetQuaDon> xoa(List<AssetEntity> ds) async {
    if (_dangXoa) {
      // Nhấn nhiều lần: bỏ qua yêu cầu sau, không gửi lặp xuống hệ điều hành.
      return const KetQuaDon(yeuCau: 0, daXoa: <String>{}, trungLap: true);
    }
    final gui = <String, AssetEntity>{};
    var giuBaoVe = 0;
    var giuYeuThich = 0;
    for (final a in ds) {
      if (duocBaoVe(a.id)) {
        giuBaoVe++;
        continue;
      }
      if (baoVeYeuThich && a.isFavorite) {
        giuYeuThich++;
        continue;
      }
      // Map theo id: cùng một ảnh lọt vào danh sách hai lần chỉ gửi một lần.
      gui[a.id] = a;
    }
    baoVeDaGiu = giuBaoVe;
    yeuThichDaGiu = giuYeuThich;
    if (gui.isEmpty) {
      notifyListeners();
      return KetQuaDon(
        yeuCau: 0,
        daXoa: const <String>{},
        giuBaoVe: giuBaoVe,
        giuYeuThich: giuYeuThich,
      );
    }
    _dangXoa = true;
    notifyListeners();
    List<String> traVe;
    try {
      traVe = await PhotoManager.editor.deleteWithIds(gui.keys.toList());
    } catch (e) {
      _dangXoa = false;
      notifyListeners();
      return KetQuaDon(
        yeuCau: gui.length,
        daXoa: const <String>{},
        giuBaoVe: giuBaoVe,
        giuYeuThich: giuYeuThich,
        loi: e,
      );
    }
    _dangXoa = false;
    // Chỉ nhận id vừa gửi: hệ điều hành trả về gì ngoài danh sách cũng không
    // được dùng để loại ảnh khỏi giao diện.
    final bo = <String>{
      for (final id in traVe)
        if (gui.containsKey(id)) id,
    };
    final kq = KetQuaDon(
      yeuCau: gui.length,
      daXoa: bo,
      giuBaoVe: giuBaoVe,
      giuYeuThich: giuYeuThich,
    );
    if (bo.isEmpty) {
      // Hủy hoặc không xóa được: giữ nguyên ảnh, nhóm và số liệu.
      notifyListeners();
      return kq;
    }
    // Xóa theo id, KHÔNG theo chỉ số: phiên khôi phục từ đĩa có `_anh` nhưng
    // `_dacTrung` rỗng, nên removeAt song song hai danh sách sẽ ném RangeError
    // ngay sau khi hệ điều hành đã xóa thật (ISS-16).
    final truocAnh = _anh.length;
    _anh.removeWhere((a) => bo.contains(a.id));
    _dacTrung.removeWhere((f) => bo.contains(f.id));
    for (final id in bo) {
      _kichThuoc.remove(id);
      anhBaoVe.remove(id);
    }
    if (_anh.length == truocAnh) {
      // Mục vừa xóa không thuộc phiên quét — ví dụ video dọn từ màn Video lớn.
      // Không có gì để gom lại, mà gom lại là chạy không một bước O(n²).
      notifyListeners();
      return kq;
    }
    _daApDung = 0;
    if (_dacTrung.length >= 2) {
      await _gomLai();
    } else {
      // Không còn đặc trưng để gom lại (phiên khôi phục từ đĩa): bỏ đúng những
      // ảnh đã xóa khỏi nhóm đang hiện, thay vì xóa sạch kết quả.
      nhom = _nhomBoAnh(bo);
      notifyListeners();
    }
    return kq;
  }

  /// Bỏ các id đã xóa khỏi nhóm hiện có; nhóm còn dưới 2 ảnh thì bỏ nhóm.
  List<DuplicateGroup> _nhomBoAnh(Set<String> bo) {
    final ra = <DuplicateGroup>[];
    for (final g in nhom) {
      final items = [
        for (final e in g.items)
          if (!bo.contains(e.asset.id)) e,
      ];
      if (items.length >= 2) ra.add(DuplicateGroup(items, kind: g.kind));
    }
    return ra;
  }
}
