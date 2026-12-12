import 'package:cleanify_new/core/scanner/scan_service.dart';
import 'package:cleanify_new/features/home/home_page.dart';
import 'package:cleanify_new/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Trang chủ dựng được và có tiêu đề Cleanify', (tester) async {
    final service = ScanService();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(Brightness.light),
        home: Scaffold(body: HomePage(service: service)),
      ),
    );
    expect(find.text('Cleanify'), findsOneWidget);
    // Nút "Đổi khung cảnh" trên header CHƯA được làm — xem ghi chú trong
    // test/navigation_test.dart. Khung cảnh đổi ở Cài đặt.
    service.dispose();
  });
}
