import 'package:cleanify_new/main.dart';
import 'package:cleanify_new/theme/appearance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Tiêu đề giấy và nút khung cảnh ở chế độ ${mode.name}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      Appearance.mode.value = mode;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        Appearance.mode.value = ThemeMode.system;
      });

      await tester.pumpWidget(const CleanifyApp());
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();

      // Bản giấy: tiêu đề là chữ "Cleanify" nằm sát lề trái, bên phải là nút
      // cài đặt và nút đổi khung cảnh. Không còn logo CF trong tiêu đề.
      final title = find.text('Cleanify');
      expect(title, findsOneWidget);
      expect(tester.getTopLeft(title).dx, lessThan(40));

      final khungCanh = find.bySemanticsLabel('Đổi khung cảnh');
      expect(khungCanh, findsOneWidget);
      expect(
        tester.getCenter(khungCanh).dx,
        greaterThan(tester.getCenter(title).dx),
      );

      expect(tester.takeException(), isNull);
    });
  }
}
