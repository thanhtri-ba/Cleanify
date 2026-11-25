import 'package:cleanify_new/core/scanner/scan_service.dart';
import 'package:cleanify_new/features/bonho/bo_nho_page.dart';
import 'package:cleanify_new/features/caidat/cai_dat_page.dart';
import 'package:cleanify_new/features/home/home_page.dart';
import 'package:cleanify_new/features/nhom/nhom_page.dart';
import 'package:cleanify_new/theme/app_theme.dart';
import 'package:cleanify_new/theme/appearance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Các trang và trạng thái vừa màn hình nhỏ: ${mode.name}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      Appearance.mode.value = mode;
      final service = ScanService();
      addTearDown(() {
        service.dispose();
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        Appearance.mode.value = ThemeMode.system;
      });
      final pages = <Widget>[
        for (final phase in HomePhase.values)
          HomePage(
            data: HomeData(
              phase: phase,
              photos: 1200,
              videos: 85,
              totalBytes: 128 * 1024 * 1024 * 1024,
              usedBytes: 90 * 1024 * 1024 * 1024,
              scanned: 600,
              groups: 20,
              groupedPhotos: 80,
            ),
            onScan: () {},
          ),
        NhomPage(service: service),
        BoNhoPage(service: service),
        CaiDatPage(service: service),
      ];
      for (final page in pages) {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(
              mode == ThemeMode.dark ? Brightness.dark : Brightness.light,
            ),
            home: page,
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: '${page.runtimeType}');
        final scroll = find.byType(Scrollable).first;
        await tester.drag(scroll, const Offset(0, -500));
        await tester.pump(const Duration(seconds: 1));
        expect(
          tester.takeException(),
          isNull,
          reason: '${page.runtimeType} sau cuộn',
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }
}
