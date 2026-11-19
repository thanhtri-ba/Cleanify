import 'package:cleanify_new/main.dart';
import 'package:cleanify_new/theme/appearance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Logo CF nằm bên trái chữ Cleanify ở chế độ ${mode.name}', (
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

      final logo = find.image(
        const AssetImage('assets/branding/cleanify-icon.png'),
      );
      final title = find.text('Cleanify');
      expect(logo, findsOneWidget);
      expect(title, findsOneWidget);
      expect(
        tester.getTopRight(logo).dx,
        lessThan(tester.getTopLeft(title).dx),
      );
      expect(tester.getCenter(logo).dy, closeTo(tester.getCenter(title).dy, 1));
      expect(tester.takeException(), isNull);
    });
  }
}
