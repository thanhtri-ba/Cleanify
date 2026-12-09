import 'package:flutter/material.dart';

import 'features/home/lan_quet.dart';
import 'features/album/album_store.dart';

import 'core/scanner/scan_service.dart';
import 'features/bonho/bo_nho_page.dart';
import 'features/caidat/cai_dat_page.dart';
import 'features/chandoan/man_chan_doan.dart';
import 'features/home/home_gate.dart';
import 'features/onboarding/gioi_thieu.dart';
import 'features/shell/app_dock.dart';
import 'features/shell/page_kit.dart';
import 'features/thuvien/thu_vien_page.dart';
import 'theme/app_theme.dart';
import 'theme/appearance.dart';
import 'theme/paper.dart';
import 'theme/pal.dart';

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

class _CleanifyAppState extends State<CleanifyApp> {
  /// Một dịch vụ quét cho cả app: kết quả sống qua lại giữa các tab.
  final ScanService _service = ScanService();

  @override
  void initState() {
    super.initState();
    // Lần quét trước vẫn còn trên máy: nạp lại để thư viện có ảnh ngay.
    final cu = LanQuet.value.value?.phien;
    if (cu != null) _service.khoiPhuc(cu);
    AppDock.pageFor = (id) => switch (id) {
      'thuvien' => ThuVienPage(service: _service),
      'bonho' => BoNhoPage(service: _service),
      'caidat' => CaiDatPage(service: _service),
      'video' => const _TrangTrong(
        tieu: 'Video lớn',
        ghiChu: 'Thư viện đã quét hiện không có video.',
      ),
      'manhinh' => const _TrangTrong(
        tieu: 'Ảnh màn hình',
        ghiChu: 'Chưa có ảnh màn hình trong thư viện đã quét.',
      ),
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

  @override
  void dispose() {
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

/// Trang công cụ còn trống (Video lớn, Ảnh màn hình).
class _TrangTrong extends StatelessWidget {
  const _TrangTrong({required this.tieu, required this.ghiChu});

  final String tieu, ghiChu;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return PaperPage(
      children: [
        ScreenTitle(tieu, back: true),
        PalCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Chưa có nội dung',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                ghiChu,
                style: TextStyle(fontSize: 13, height: 1.6, color: p.mute),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
