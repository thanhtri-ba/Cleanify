import 'package:flutter/material.dart';

import 'appearance.dart';

/// Bảng màu "giấy" của Cleanify, lấy đúng từ bản thiết kế web (Cleanify.html).
///
/// Sáng là giấy ngà (#f4ecdf), tối là xanh rừng rất sâu (#171a19). Mọi trang đọc
/// màu qua [PastelScheme.of] nên đổi ở đây là đổi cả app. Một vài trang muốn
/// bảng màu riêng (Thư viện dùng tông núi tuyết) thì bọc [SchemeOverride].
@immutable
class PastelScheme {
  const PastelScheme._({
    required this.dark,
    required this.page,
    required this.ink,
    required this.mute,
    required this.line,
    required this.card,
    required this.glass,
    required this.glassBorder,
    required this.chip,
    required this.track,
    required this.stage,
    required this.dockTop,
    required this.dockBottom,
    required this.dockRing,
    required this.tileActive,
    required this.menuTile,
    required this.dockIcon,
    required this.dockIconOn,
    required this.menuIcon,
    required this.dockShadow,
    required this.blobAlpha,
    required this.accent,
    required this.onAccent,
    required this.chartA,
    required this.chartB,
    required this.chartC,
    required this.limeBg,
    required this.limeBg2,
    required this.limeText,
    required this.limeSub,
    required this.blueBg,
    required this.blueBg2,
    required this.blueText,
    required this.blueSub,
    required this.amberBg,
    required this.amberBg2,
    required this.amberText,
    required this.amberSub,
    required this.lilacBg,
    required this.lilacBg2,
    required this.lilacText,
    required this.lilacSub,
  });

  final bool dark;

  /// `--page`, `--ink`, `--mute`, `--line`, `--card`, `--chip`, `--track` trong CSS.
  final Color page, ink, mute, line, card, glass, glassBorder, chip, track;

  /// `--stage`: nền ngoài khung điện thoại, dùng cho lớp phủ và nền chìm.
  final Color stage;

  final Color dockTop, dockBottom, dockRing, tileActive, menuTile;
  final Color dockIcon, dockIconOn, menuIcon, dockShadow;
  final double blobAlpha;

  /// `--accent` / `--onAccent`: nút chính và trạng thái được chọn.
  final Color accent, onAccent;

  /// Ba sắc cho biểu đồ dung lượng (ảnh / video / khác).
  final Color chartA, chartB, chartC;

  /// Bốn cặp nền-chữ cho các thẻ nhỏ. Trên nền giấy chúng là các tông giấy đậm
  /// dần, không còn pastel màu như bản cũ.
  final Color limeBg, limeBg2, limeText, limeSub;
  final Color blueBg, blueBg2, blueText, blueSub;
  final Color amberBg, amberBg2, amberText, amberSub;
  final Color lilacBg, lilacBg2, lilacText, lilacSub;

  /// Giấy ngà — bảng mặc định của trang chủ, bộ nhớ, cài đặt.
  static const light = PastelScheme._(
    dark: false,
    page: Color(0xFFF4ECDF),
    ink: Color(0xFF242522),
    mute: Color(0xFF797468),
    line: Color(0xFFDED5C6),
    card: Color(0xFFFBF7EF),
    glass: Color(0xFFFBF7EF),
    glassBorder: Color(0xFFDED5C6),
    chip: Color(0xFFE9E0D1),
    track: Color(0xFFD5CCBD),
    stage: Color(0xFFDDD9D0),
    dockTop: Color(0xFFFFF9EE),
    dockBottom: Color(0xFFFBF5EB),
    dockRing: Color(0xFFEEE5D3),
    tileActive: Color(0xFFE9E0D1),
    menuTile: Color(0xFFE9E0D1),
    dockIcon: Color(0xFF797468),
    dockIconOn: Color(0xFF242522),
    menuIcon: Color(0xFF242522),
    dockShadow: Color(0x1A352816),
    accent: Color(0xFF252622),
    onAccent: Color(0xFFFFF9EF),
    chartA: Color(0xFF252622),
    chartB: Color(0xFF797468),
    chartC: Color(0xFFCEC4B4),
    limeBg: Color(0xFFE9E0D1),
    limeBg2: Color(0xFFDED5C6),
    limeText: Color(0xFF242522),
    limeSub: Color(0xFF797468),
    blueBg: Color(0xFFE4DECF),
    blueBg2: Color(0xFFD5CCBD),
    blueText: Color(0xFF242522),
    blueSub: Color(0xFF797468),
    amberBg: Color(0xFFEFE7D9),
    amberBg2: Color(0xFFE2D8C6),
    amberText: Color(0xFF242522),
    amberSub: Color(0xFF797468),
    lilacBg: Color(0xFFE7E1D4),
    lilacBg2: Color(0xFFD9D0C0),
    lilacText: Color(0xFF242522),
    lilacSub: Color(0xFF797468),
    blobAlpha: 0.1,
  );

  /// Chế độ tối của bản giấy: `body.toi` trong CSS.
  static const darkScheme = PastelScheme._(
    dark: true,
    page: Color(0xFF171A19),
    ink: Color(0xFFF5F4ED),
    mute: Color(0xFFC4CDC6),
    line: Color(0xFF4B584F),
    card: Color(0xFF242927),
    glass: Color(0xFF242927),
    glassBorder: Color(0xFF4B584F),
    chip: Color(0xFF343D37),
    track: Color(0xFF505C54),
    stage: Color(0xFF101311),
    dockTop: Color(0xFF242927),
    dockBottom: Color(0xFF212624),
    dockRing: Color(0xFF4B584F),
    tileActive: Color(0xFF343D37),
    menuTile: Color(0xFF343D37),
    dockIcon: Color(0xFFB9C4BD),
    dockIconOn: Color(0xFFF5F4ED),
    menuIcon: Color(0xFFF5F4ED),
    dockShadow: Color(0x66000000),
    accent: Color(0xFFEDF1E6),
    onAccent: Color(0xFF17201A),
    chartA: Color(0xFFEDF1E6),
    chartB: Color(0xFFC4CDC6),
    chartC: Color(0xFF647169),
    limeBg: Color(0xFF343D37),
    limeBg2: Color(0xFF3F4A43),
    limeText: Color(0xFFF5F4ED),
    limeSub: Color(0xFFC4CDC6),
    blueBg: Color(0xFF2E3733),
    blueBg2: Color(0xFF3A443E),
    blueText: Color(0xFFF5F4ED),
    blueSub: Color(0xFFC4CDC6),
    amberBg: Color(0xFF333B36),
    amberBg2: Color(0xFF414B45),
    amberText: Color(0xFFF5F4ED),
    amberSub: Color(0xFFC4CDC6),
    lilacBg: Color(0xFF303833),
    lilacBg2: Color(0xFF3C453F),
    lilacText: Color(0xFFF5F4ED),
    lilacSub: Color(0xFFC4CDC6),
    blobAlpha: 0.08,
  );

  /// Tông "núi tuyết" của trang Thư viện: `.library-fuji` trong CSS.
  static const fujiLight = PastelScheme._(
    dark: false,
    page: Color(0xFFF3F6F5),
    ink: Color(0xFF23353B),
    mute: Color(0xFF61777D),
    line: Color(0xFFD8E3E3),
    card: Color(0xFFFFFFFF),
    glass: Color(0xFFFFFFFF),
    glassBorder: Color(0xFFE0E9E9),
    chip: Color(0xFFE8F0F0),
    track: Color(0xFFCFDCDC),
    stage: Color(0xFFE4EDEF),
    dockTop: Color(0xFFFFFFFF),
    dockBottom: Color(0xFFFBFDFD),
    dockRing: Color(0xFFEDF3F3),
    tileActive: Color(0xFFE4EDEF),
    menuTile: Color(0xFFE8F0F0),
    dockIcon: Color(0xFF61777D),
    dockIconOn: Color(0xFF23353B),
    menuIcon: Color(0xFF23353B),
    dockShadow: Color(0x1C213D48),
    accent: Color(0xFF233D48),
    onAccent: Color(0xFFFFFFFF),
    chartA: Color(0xFF233D48),
    chartB: Color(0xFF61777D),
    chartC: Color(0xFFBBCDCD),
    limeBg: Color(0xFFE8F0F0),
    limeBg2: Color(0xFFD8E3E3),
    limeText: Color(0xFF23353B),
    limeSub: Color(0xFF61777D),
    blueBg: Color(0xFFE4EDEF),
    blueBg2: Color(0xFFD2E0E2),
    blueText: Color(0xFF23353B),
    blueSub: Color(0xFF61777D),
    amberBg: Color(0xFFEAF0F2),
    amberBg2: Color(0xFFDAE5E7),
    amberText: Color(0xFF23353B),
    amberSub: Color(0xFF61777D),
    lilacBg: Color(0xFFE6EEEE),
    lilacBg2: Color(0xFFD5E2E2),
    lilacText: Color(0xFF23353B),
    lilacSub: Color(0xFF61777D),
    blobAlpha: 0.1,
  );

  /// Chế độ tối dùng chung một bảng với bản giấy: CSS cũng gộp
  /// `body.toi .library-fuji` về cùng các biến tối.
  static const fujiDark = darkScheme;

  /// Sáng hay tối cho nhánh widget này.
  ///
  /// Ưu tiên [SchemeScope] — một InheritedWidget đặt ngay dưới MaterialApp.
  /// Đọc qua nó là bắt buộc: [Appearance.mode] là biến toàn cục, widget nào
  /// không dựng lại (ví dụ widget `const`) sẽ giữ nguyên màu của lần dựng
  /// trước và trang thành nửa sáng nửa tối. InheritedWidget thì đánh dấu mọi
  /// element phụ thuộc phải dựng lại, kể cả widget `const`.
  static bool darkOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SchemeScope>();
    if (scope != null) return scope.dark;
    return switch (Appearance.mode.value) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system =>
        MediaQuery.platformBrightnessOf(context) == Brightness.dark,
    };
  }

  /// Bảng màu đang dùng: ưu tiên [SchemeOverride] của trang, nếu không thì
  /// bảng giấy theo chế độ sáng/tối đã lưu ([Appearance]).
  static PastelScheme of(BuildContext context) {
    final dark = darkOf(context);
    final o = context.dependOnInheritedWidgetOfExactType<SchemeOverride>();
    if (o != null) return o.build(dark);
    return dark ? darkScheme : light;
  }
}

/// Đặt bảng màu riêng cho một nhánh widget (Thư viện dùng tông núi tuyết).
class SchemeOverride extends InheritedWidget {
  const SchemeOverride({
    super.key,
    required this.light,
    required this.dark,
    required super.child,
  });

  /// Bảng màu núi tuyết cho trang Thư viện / kết quả quét.
  const SchemeOverride.fuji({Key? key, required Widget child})
    : this(
        key: key,
        light: PastelScheme.fujiLight,
        dark: PastelScheme.fujiDark,
        child: child,
      );

  final PastelScheme light;
  final PastelScheme dark;

  PastelScheme build(bool isDark) => isDark ? dark : light;

  @override
  bool updateShouldNotify(SchemeOverride old) =>
      old.light != light || old.dark != dark;
}

/// Mang chế độ sáng/tối xuống cả cây widget. [CleanifyApp] đặt nó ngay dưới
/// MaterialApp nên mọi trang, hộp thoại và dock đều nằm dưới.
class SchemeScope extends InheritedWidget {
  const SchemeScope({super.key, required this.dark, required super.child});

  final bool dark;

  /// Tính sẵn từ chế độ đã lưu và độ sáng của hệ thống.
  static bool resolve(BuildContext context, ThemeMode mode) => switch (mode) {
    ThemeMode.dark => true,
    ThemeMode.light => false,
    ThemeMode.system =>
      MediaQuery.platformBrightnessOf(context) == Brightness.dark,
  };

  @override
  bool updateShouldNotify(SchemeScope old) => old.dark != dark;
}
