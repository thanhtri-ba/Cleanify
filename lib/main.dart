import 'package:flutter/material.dart';

import 'features/home/lan_quet.dart';
import 'features/album/album_store.dart';

import 'core/scanner/scan_service.dart';
import 'features/bonho/bo_nho_page.dart';
import 'features/caidat/cai_dat_page.dart';
import 'features/chandoan/man_chan_doan.dart';
import 'features/congcu/cong_cu_media.dart';
import 'features/home/home_gate.dart';
import 'features/onboarding/gioi_thieu.dart';
import 'features/shell/app_dock.dart';
import 'features/shell/app_toast.dart';
import 'features/shell/hop_thoai.dart';
import 'features/thuvien/thu_vien_page.dart';
import 'theme/app_icons.dart';
import 'theme/app_theme.dart';
import 'theme/appearance.dart';
import 'theme/paper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Ba thứ lưu trên đĩa quyết định giao diện lần mở này: chế độ sáng/tối,
  // khung cảnh của trang chủ và việc đã xem màn chào chưa.
  await Appearance.load();
  await Sceneries.load();
  await Onboarding.load();
  await LanQuet.load();
  await Albums.load();
  runApp(const CleanifyApp());
}

class CleanifyApp extends StatefulWidget {
  const CleanifyApp({super.key});

  @override
  State<CleanifyApp> createState() => _CleanifyAppState();
}

class _CleanifyAppState extends State<CleanifyApp> with WidgetsBindingObserver {
  /// Một dịch vụ quét cho cả app: kết quả sống qua lại giữa các tab.
  final ScanService _service = ScanService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _service.addListener(_theoDoiQuet);
    // Quyền đọc thư viện có thể đã đổi trong Cài đặt từ lần mở trước, nên đọc
    // trạng thái ngay (không bật hộp thoại) để giao diện biết nên hiện gì.
    _service.kiemQuyen();
    // Lần quét trước vẫn còn trên máy: nạp lại để thư viện có ảnh ngay.
    //
    // Dữ liệu lưu chỉ có id và khổ ảnh, nên phải đối chiếu lại với quyền và
    // thư viện thật: quyền có thể đã bị thu hồi, ảnh có thể đã bị xóa từ bên
    // ngoài, và bản dựng từ dữ liệu lưu không có cờ yêu thích nên "không xóa
    // ảnh yêu thích" sẽ không chặn được gì. Không await: màn hình dựng ngay,
    // số liệu tự cập nhật khi đối chiếu xong.
    final cu = LanQuet.value.value?.phien;
    if (cu != null && _service.khoiPhuc(cu)) _service.doiChieuPhien();
    AppDock.pageFor = (id) => switch (id) {
      'thuvien' => ThuVienPage(service: _service),
      'bonho' => BoNhoPage(service: _service),
      'caidat' => CaiDatPage(service: _service),
      'video' => VideoLonPage(service: _service),
      'manhinh' => AnhManHinhPage(service: _service),
      'chandoan' => const ScanPage(),
      _ => const SizedBox.shrink(),
    };
    // Mỗi lần mở app đều có màn nhận diện. Lần đầu tiên chạy tiếp ba bước
    // làm quen; các lần sau chỉ chào rồi vào app. Dock ẩn trong lúc chào.
    WidgetsBinding.instance.addPostFrameCallback((_) => _moChaoKhiSan());
  }

  /// Navigator có thể chưa sẵn sàng ở frame đầu, nên thử lại tới khi có.
  void _moChaoKhiSan([int lan = 0]) {
    final nav = AppDock.navigatorKey.currentContext;
    if (nav == null) {
      if (lan < 20) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _moChaoKhiSan(lan + 1),
        );
      }
      return;
    }
    moGioiThieu(nav, chiChao: Onboarding.daXem.value);
  }

  /// Pha của lần đọc trước, để biết phiên quét vừa kết thúc.
  PhaQuet? _phaTruoc;

  /// Báo kết quả của một phiên quét vừa dừng. Đặt ở đây chứ không ở từng chỗ
  /// gọi `quet()`: có nhiều chỗ gọi, và chúng không chờ kết quả.
  void _theoDoiQuet() {
    final pha = _service.pha;
    final truoc = _phaTruoc;
    _phaTruoc = pha;
    if (truoc != PhaQuet.dangQuet || pha == PhaQuet.dangQuet) return;
    if (_service.daHuyLanQuet) {
      hopThoaiTB(
        tieuDe: 'Đã dừng phiên quét',
        than:
            'Phiên quét dừng theo yêu cầu của bạn. Phần hiển thị chỉ gồm '
            'những ảnh đã xử lý xong trước khi dừng.',
      );
      return;
    }
    if (_service.anhChuaQuet > 0) {
      hopThoaiTB(
        tieuDe: 'Thư viện vượt giới hạn xử lý',
        than:
            'Bản thử nghiệm xử lý tối đa ${ScanService.gioiHanAnh} ảnh mỗi '
            'lần quét. Còn ${_service.anhChuaQuet} ảnh chưa được quét lần này.',
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Mỗi lần quay lại app: kiểm lại quyền. Người dùng vừa có thể sang Cài đặt
    // và đổi quyền, và không màn nào được tin trạng thái ghi từ trước đó. Chỉ
    // ĐỌC, không xin quyền — nếu không mở app lần nào cũng hiện hộp thoại.
    if (state != AppLifecycleState.resumed) return;
    final truoc = _service.trangThaiQuyen;
    // Lần đầu thì chưa có gì để so: chỉ đọc, đừng thông báo.
    if (truoc == TrangThaiQuyen.chuaBiet) {
      _service.kiemQuyen();
      return;
    }
    _service.kiemQuyen().then((sau) {
      if (sau == truoc) return;
      // Đổi quyền xong rồi quay lại app thì không màn nào tự nói ra, nên nói ở
      // đây — kể cả khi quyền bị THU HỒI, vì lúc đó kết quả cũ không còn đúng.
      if (sau == TrangThaiQuyen.daCap) {
        AppToast.show(
          'Đã có quyền đọc toàn bộ thư viện.',
          icon: AppIcons.checkCircleOutline,
        );
      } else if (sau == TrangThaiQuyen.hanChe) {
        AppToast.show(
          'Cleanify chỉ được phép đọc những ảnh bạn đã chọn.',
          icon: AppIcons.shieldOutlined,
        );
      } else if (sau == TrangThaiQuyen.chuaCap &&
          (truoc == TrangThaiQuyen.daCap || truoc == TrangThaiQuyen.hanChe)) {
        // Chỉ gọi là "thu hồi" khi trước đó thực sự có quyền; đi từ "chưa hỏi"
        // sang "đã từ chối" là chuyện bình thường, không cần báo động.
        //
        // Dùng hộp thoại: kết quả quét đang hiển thị không còn đối chiếu được
        // với thư viện nữa, người dùng phải biết trước khi dọn theo nó.
        hopThoaiTB(
          tieuDe: 'Quyền đọc ảnh đã bị thu hồi',
          than:
              'Kết quả của lần quét trước không còn đối chiếu được với thư '
              'viện. Cấp lại quyền trong Cài đặt rồi quét lại.',
          nutChinh: 'Mở Cài đặt',
          nutPhu: 'Đóng',
        ).then((chon) {
          if (chon == true) _service.moCaiDatQuyen();
        });
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _service.removeListener(_theoDoiQuet);
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
    valueListenable: Appearance.mode,
    builder: (context, mode, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cleanify',
      themeMode: mode,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      navigatorKey: AppDock.navigatorKey,
      navigatorObservers: [AppDock.observer],
      builder: (context, child) => DockShell(child: child!),
      home: HomeGate(service: _service),
    ),
  );
}
