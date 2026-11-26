import 'package:flutter/material.dart';

import '../../theme/appearance.dart';

bool _dangChay = false;

/// Đổi Sáng/Tối: hiện mặt trời (Sáng) hoặc mặt trăng (Tối) đúng một lần, rồi tự tắt.
/// Chế độ Tự động không có hiệu ứng.
Future<void> chuyenNgayDem(BuildContext context, ThemeMode mode) async {
  if (Appearance.mode.value == mode) return;
  Appearance.set(mode);
  if (mode == ThemeMode.system || _dangChay) return;
  _dangChay = true;
  final nav = Navigator.of(context, rootNavigator: true);
  await nav.push(
    PageRouteBuilder<void>(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, _, _) =>
          _HieuUngNgayDem(sang: mode == ThemeMode.light),
      transitionsBuilder: (_, a, _, child) =>
          FadeTransition(opacity: a, child: child),
    ),
  );
  _dangChay = false;
}

class _HieuUngNgayDem extends StatefulWidget {
  const _HieuUngNgayDem({required this.sang});
  final bool sang;

  @override
  State<_HieuUngNgayDem> createState() => _HieuUngNgayDemState();
}

class _HieuUngNgayDemState extends State<_HieuUngNgayDem> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sang = widget.sang;
    final nen = sang ? const Color(0x66FFE7A3) : const Color(0x99121A24);
    final mau = sang ? const Color(0xFFE8A93A) : const Color(0xFFDDE4EA);
    return IgnorePointer(
      child: ColoredBox(
        color: nen,
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: .6, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutBack,
            builder: (context, t, child) => Opacity(
              opacity: t.clamp(0, 1),
              child: Transform.scale(scale: t, child: child),
            ),
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: mau.withValues(alpha: .18),
              ),
              child: Icon(
                sang ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                size: 84,
                color: mau,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
