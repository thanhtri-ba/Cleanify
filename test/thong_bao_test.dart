// Kiểm chứng cơ chế thông báo: AppToast là code chưa từng được chạy trước
// 11/12/2026 (không caller nào), nên phải có test chứng minh nó thực sự hiện
// ra chứ không chỉ "đã gọi hàm".
//
// Test này dựng đúng bộ khung của app: MaterialApp mang navigatorKey của
// AppDock, vì AppToast lấy overlay từ chính key đó. Thiếu key thì nó im lặng
// thoát — đó cũng là một nhánh cần kiểm.
import 'package:cleanify_new/features/shell/app_dock.dart';
import 'package:cleanify_new/features/shell/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _khung() => MaterialApp(
  navigatorKey: AppDock.navigatorKey,
  home: const Scaffold(body: Center(child: Text('nen'))),
);

void main() {
  testWidgets('AppToast hiện nội dung rồi tự tắt', (tester) async {
    await tester.pumpWidget(_khung());
    expect(find.text('Đã dọn 2 mục.'), findsNothing);

    AppToast.show('Đã dọn 2 mục.');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      find.text('Đã dọn 2 mục.'),
      findsOneWidget,
      reason: 'toast phải nằm trong overlay của navigator',
    );

    // Tự tắt sau 3,2 giây.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Đã dọn 2 mục.'), findsNothing);
  });

  testWidgets('Toast sau thay cho toast trước, không chồng nhau', (
    tester,
  ) async {
    await tester.pumpWidget(_khung());
    AppToast.show('Thông báo một');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    AppToast.show('Thông báo hai');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Thông báo một'), findsNothing);
    expect(find.text('Thông báo hai'), findsOneWidget);
    AppToast.dismiss(immediate: true);
    await tester.pump();
  });

  testWidgets('Không có navigator thì thoát im lặng, không ném lỗi', (
    tester,
  ) async {
    // Dựng một cây KHÔNG mang navigatorKey của AppDock: currentState là null.
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox.shrink())),
    );
    AppToast.show('Không hiện được');
    await tester.pump();
    expect(find.text('Không hiện được'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
