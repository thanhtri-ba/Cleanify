import 'package:flutter/material.dart';

import '../../theme/pal.dart';
import 'app_dock.dart';

/// Hộp thoại thông báo dùng chung cho các mẫu TB.
///
/// Khác [AppToast] ở chỗ nó CHẶN thao tác cho tới khi người dùng trả lời, nên
/// chỉ dùng cho việc người dùng cần biết hoặc cần chọn, không dùng để báo một
/// việc vặt đã xong.
///
/// Không bắt buộc truyền [context]: lấy context của navigator gốc khi thiếu,
/// nhờ vậy gọi được từ chỗ không có widget nào còn sống — ví dụ sau một await
/// mà màn gọi đã bị đóng, hoặc từ listener vòng đời của app.
///
/// Trả về true khi người dùng chọn nút chính, false khi chọn nút phụ, null khi
/// đóng bằng cách khác hoặc khi không có navigator.
Future<bool?> hopThoaiTB({
  BuildContext? context,
  required String tieuDe,
  required String than,
  String nutChinh = 'Đã hiểu',
  String? nutPhu,
}) {
  final ctx = context ?? AppDock.navigatorKey.currentContext;
  if (ctx == null) return Future<bool?>.value();
  final p = Pal.of(ctx);
  return showDialog<bool>(
    context: ctx,
    builder: (c) => AlertDialog(
      backgroundColor: p.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        tieuDe,
        style: TextStyle(color: p.ink, fontWeight: FontWeight.w700),
      ),
      // Cuộn được: chữ hệ thống cỡ lớn làm nội dung cao hơn hộp.
      content: SingleChildScrollView(
        child: Text(than, style: TextStyle(color: p.mute, height: 1.55)),
      ),
      actions: [
        if (nutPhu != null)
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(nutPhu, style: TextStyle(color: p.mute)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(
            nutChinh,
            style: TextStyle(color: p.ink, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}
