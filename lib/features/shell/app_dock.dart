import 'dart:ui' show ImageFilter;

import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/pal.dart';

/// Thanh dock dưới cùng, giống bản HTML: viên thuốc 4 tab + nút "+" mở lưới công cụ.
class AppDock {
  AppDock._();

  static final navigatorKey = GlobalKey<NavigatorState>();
  static final tab = ValueNotifier<String>('home');
  static final forceHidden = ValueNotifier<bool>(false);
  static final toolsOpen = ValueNotifier<bool>(false);

  /// Đang có hộp thoại / ngăn trượt / lớp mờ: dock phải ẩn để không đè lên.
  static final popupOpen = ValueNotifier<bool>(false);
  static int _soPopup = 0;
  static final observer = _TabObserver();

  /// main.dart gán: trả trang tương ứng với id tab hoặc công cụ.
  static Widget Function(String id)? pageFor;

  /// Khoảng dock chiếm ở đáy màn hình, tính cả lề dưới và vùng điều hướng của
  /// hệ thống. Trang nội dung phải chừa ít nhất khoảng này, nếu không nút ở
  /// cuối trang — nhất là nút xóa ở màn chi tiết nhóm — bị dock che.
  static double chiemDay(BuildContext context) =>
      _TabPill._h + _leDay(context) + 12;

  static void goTab(String id) {
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    toolsOpen.value = false;
    tab.value = id;
    nav.popUntil((r) => r.isFirst);
    if (id == 'home') return;
    final dung = pageFor?.call(id);
    if (dung == null) return;
    nav.push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: 'tab:$id'),
        builder: (_) => dung,
      ),
    );
  }

  static void openTool(String id) {
    final nav = navigatorKey.currentState;
    toolsOpen.value = false;
    final dung = pageFor?.call(id);
    if (nav == null || dung == null) return;
    nav.push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: 'cong:$id'),
        builder: (_) => dung,
      ),
    );
  }
}

class _TabObserver extends NavigatorObserver {
  void _sync(Route<dynamic>? r) {
    final name = r?.settings.name;
    if (name == null) return;
    if (name.startsWith('tab:')) {
      AppDock.tab.value = name.substring(4);
    } else if (name == '/') {
      AppDock.tab.value = 'home';
    }
  }

  void _popup(Route<dynamic>? r, int delta) {
    if (r is! PopupRoute) return;
    AppDock._soPopup = (AppDock._soPopup + delta).clamp(0, 99);
    AppDock.popupOpen.value = AppDock._soPopup > 0;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _sync(route);
    _popup(route, 1);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _sync(previousRoute);
    _popup(route, -1);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _sync(previousRoute);
    _popup(route, -1);
  }
}

/// Đặt quanh navigator trong MaterialApp.builder.
class DockShell extends StatelessWidget {
  const DockShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Material ở đây để chữ trong lớp phủ không bị gạch vàng gỡ lỗi.
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          ValueListenableBuilder<bool>(
            valueListenable: AppDock.forceHidden,
            builder: (_, hide, _) => ValueListenableBuilder<bool>(
              valueListenable: AppDock.popupOpen,
              builder: (_, popup, _) =>
                  hide || popup ? const SizedBox.shrink() : const _DockLayer(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lề dưới của dock. Không đặt cứng 26: trên Android có thanh ba nút và trên
/// iOS có vạch home, đặt cứng thì dock nằm đè lên vùng điều hướng hệ thống.
double _leDay(BuildContext context) =>
    math.max(26.0, MediaQuery.viewPaddingOf(context).bottom + 8);

class _DockLayer extends StatelessWidget {
  const _DockLayer();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppDock.toolsOpen,
      builder: (_, open, _) => Stack(
        fit: StackFit.expand,
        children: [
          if (open) const _ToolsOverlay(),
          Positioned(
            left: 20,
            right: 20,
            bottom: _leDay(context),
            child: Row(
              children: [
                // Android: thanh tab chiếm cả hàng, công cụ mở từ nút ở đầu trang.
                const Expanded(child: _TabPill()),
                if (!Platform.isAndroid) ...[
                  const SizedBox(width: 8),
                  _FabButton(open: open),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _tabs = [
  ('home', 'nha', 'Trang chủ'),
  ('thuvien', 'lop', 'Thư viện'),
  ('bonho', 'pie', 'Bộ nhớ'),
  ('caidat', 'locKe', 'Cài đặt'),
];

class _TabPill extends StatelessWidget {
  const _TabPill();

  static const _h = 68.0, _pad = 8.0, _chip = 48.0;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return ValueListenableBuilder<String>(
      valueListenable: AppDock.tab,
      builder: (_, cur, _) {
        if (Platform.isAndroid) return _thanhAndroid(p, cur);
        final index = _tabs
            .indexWhere((t) => t.$1 == cur)
            .clamp(0, _tabs.length - 1);
        return Container(
          height: _h,
          decoration: BoxDecoration(
            color: p.card.withValues(alpha: .94),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: p.line),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14352810),
                blurRadius: 18,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              final tabW = (c.maxWidth - _pad * 2) / _tabs.length;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    left: _pad + index * tabW + (tabW - _chip) / 2,
                    top: (_h - _chip) / 2,
                    width: _chip,
                    height: _chip,
                    child: Container(
                      decoration: BoxDecoration(
                        color: p.chip,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _pad),
                    child: Row(
                      children: [
                        for (final t in _tabs)
                          Expanded(
                            child: Semantics(
                              button: true,
                              label: t.$3,
                              selected: t.$1 == cur,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => AppDock.goTab(t.$1),
                                child: Center(
                                  child: Ico(
                                    t.$2,
                                    size: 21,
                                    color: t.$1 == cur ? p.ink : p.mute,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// Thanh dưới kiểu HTML Android: tab đang chọn là viên có nhãn, các tab còn lại
/// chỉ có biểu tượng. Chỉ chạy trên Android; iOS vẫn dùng thanh tròn ở trên.
extension _ThanhAndroid on _TabPill {
  Widget _thanhAndroid(Pal p, String cur) {
    return Container(
      height: _TabPill._h,
      padding: const EdgeInsets.symmetric(horizontal: _TabPill._pad),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [
          for (final t in _tabs)
            Expanded(
              flex: t.$1 == cur ? 3 : 1,
              child: Semantics(
                button: true,
                label: t.$3,
                selected: t.$1 == cur,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => AppDock.goTab(t.$1),
                  child: Center(
                    child: t.$1 == cur
                        ? Container(
                            height: _TabPill._chip,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: p.chip,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Ico(t.$2, size: 20, color: p.ink),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    t.$3,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: p.ink,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Ico(t.$2, size: 21, color: p.mute),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FabButton extends StatelessWidget {
  const _FabButton({required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Semantics(
      button: true,
      label: open ? 'Đóng công cụ' : 'Thêm công cụ',
      child: GestureDetector(
        onTap: () => AppDock.toolsOpen.value = !open,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: p.card,
            shape: BoxShape.circle,
            border: Border.all(color: p.line),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 18,
                offset: Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: AnimatedRotation(
            turns: open ? .375 : 0,
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            child: Ico('cong', size: 24, color: p.ink, weight: 1.9),
          ),
        ),
      ),
    );
  }
}

/// Lưới công cụ, đặt ngay trên thanh dock.
class _ToolsOverlay extends StatelessWidget {
  const _ToolsOverlay();

  static const _items = [
    ('video', 'video', 'Video lớn'),
    ('manhinh', 'manhinh', 'Ảnh màn hình'),
    ('chandoan', 'dongho', 'Chẩn đoán'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: () => AppDock.toolsOpen.value = false,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: const ColoredBox(color: Color(0x61000000)),
          ),
        ),
        Positioned(
          left: 20,
          right: 84,
          // Ngay trên thanh dock, theo đúng chiều cao dock đang chiếm: đặt
          // cứng 100 thì trên máy có thanh điều hướng hệ thống lưới công cụ đè
          // lên thanh tab.
          bottom: _leDay(context) + _TabPill._h + 8,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: p.line),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 36,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < _items.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => AppDock.openTool(_items[i].$1),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: 56,
                            width: double.infinity,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: p.chip,
                              borderRadius: BorderRadius.circular(17),
                            ),
                            child: Ico(_items[i].$2, size: 25, color: p.ink),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            _items[i].$3,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: p.ink,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
