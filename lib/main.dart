import 'package:flutter/material.dart';

import 'core/scanner/scan_service.dart';
import 'features/bonho/bo_nho_page.dart';
import 'features/caidat/cai_dat_page.dart';
import 'features/home/home_gate.dart';
import 'features/nhom/nhom_page.dart';
import 'features/shell/app_dock.dart';
import 'theme/app_theme.dart';
import 'theme/appearance.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Appearance.load();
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
    // Dock gọi ngược vào đây. Tên route quyết định tab nào sáng:
    // '/' -> trang chủ, 'tab:N' -> tab N, 'nodock' -> ẩn dock.
    AppDock.onScan = () => _service.quet();
    AppDock.onResults = () => _mo(1, (_) => NhomPage(service: _service));
    AppDock.onStorage = () => _mo(2, (_) => BoNhoPage(service: _service));
    AppDock.onSettings = () => _mo(3, (_) => CaiDatPage(service: _service));
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  void _mo(int tab, WidgetBuilder dung) {
    AppDock.navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: 'tab:$tab'),
        builder: dung,
      ),
    );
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
