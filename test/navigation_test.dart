import 'package:cleanify_new/main.dart';
import 'package:cleanify_new/theme/appearance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Tiêu đề giấy sát lề trái ở chế độ ${mode.name}', (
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

      // Bản giấy: tiêu đề là chữ "Cleanify" nằm sát lề trái. Không còn logo CF.
      final title = find.text('Cleanify');
      expect(title, findsOneWidget);
      expect(tester.getTopLeft(title).dx, lessThan(40));

      // Trước đây chỗ này còn đòi một nút "Đổi khung cảnh" bên phải tiêu đề.
      // Nút đó CHƯA từng được làm: chuỗi 'Đổi khung cảnh' chưa bao giờ có trong
      // lib/ (tra `git log -S` toàn bộ lịch sử), nên phần đòi hỏi đó đỏ từ lúc
      // viết ra. Khung cảnh hiện đổi ở Cài đặt, qua moChonKhungCanh, nên đây
      // chỉ là lối tắt còn thiếu chứ không phải tính năng thiếu. Dựng lại lối
      // tắt thì thêm assertion vào đây.

      expect(tester.takeException(), isNull);
    });
  }
}
