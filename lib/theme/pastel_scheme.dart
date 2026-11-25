import 'package:flutter/material.dart';

import 'appearance.dart';

/// Bảng màu pastel theo giao diện sáng/tối cho trang chủ. Màu nhấn (lime, xanh, cam,
/// tím) lấy từ [Pastel]; ở đây là phần thay đổi theo sáng/tối: nền, thẻ, chữ và các thẻ
/// pastel (đậm hơn ở chế độ tối).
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
  final Color page, ink, mute, line, card, glass, glassBorder, chip, track;
  final Color dockTop, dockBottom, dockRing, tileActive, menuTile;
  final Color dockIcon, dockIconOn, menuIcon, dockShadow;
  final double blobAlpha;

  /// Màu nhấn trạng thái bật/được chọn: đen (sáng) hoặc trắng (tối); [onAccent] là màu ngược lại.
  final Color accent, onAccent;

  /// Ba màu cho biểu đồ dung lượng (ảnh lime, video xanh dương, khác cam): chỗ duy nhất
  /// trong app dùng màu, để mỗi loại dữ liệu dễ phân biệt.
  final Color chartA, chartB, chartC;
  final Color limeBg, limeBg2, limeText, limeSub;
  final Color blueBg, blueBg2, blueText, blueSub;
  final Color amberBg, amberBg2, amberText, amberSub;
  final Color lilacBg, lilacBg2, lilacText, lilacSub;

  static const light = PastelScheme._(
    dark: false,
    page: Color(0xFFF4F7F6),
    ink: Color(0xFF152D29),
    mute: Color(0xFF61756F),
    line: Color(0xFFDFE9E5),
    card: Color(0xFFFFFFFF),
    glass: Color(0xFFFFFFFF),
    glassBorder: Color(0xFFE2EBE7),
    chip: Color(0xFFEAF0ED),
    track: Color(0xFFDAE5DF),
    dockTop: Color(0xFFFFFFFF),
    dockBottom: Color(0xFFFFFFFF),
    dockRing: Color(0xFFDFE9E5),
    tileActive: Color(0xFFDDF4EA),
    menuTile: Color(0xFFEAF4EF),
    dockIcon: Color(0xFF72857D),
    dockIconOn: Color(0xFF126B50),
    menuIcon: Color(0xFF126B50),
    dockShadow: Color(0x142D4035),
    accent: Color(0xFF13795B),
    onAccent: Color(0xFFFFFFFF),
    chartA: Color(0xFF25A77B),
    chartB: Color(0xFF6B9FE8),
    chartC: Color(0xFFEABF72),
    limeBg: Color(0xFFE4F5EB),
    limeBg2: Color(0xFFC5E9D5),
    limeText: Color(0xFF185D3F),
    limeSub: Color(0xFF4B7560),
    blueBg: Color(0xFFEAF1FF),
    blueBg2: Color(0xFFD2E1FB),
    blueText: Color(0xFF315E99),
    blueSub: Color(0xFF5A7496),
    amberBg: Color(0xFFFFF3DE),
    amberBg2: Color(0xFFF4DFB4),
    amberText: Color(0xFF865C20),
    amberSub: Color(0xFF90744C),
    lilacBg: Color(0xFFF0EBFC),
    lilacBg2: Color(0xFFDED2F6),
    lilacText: Color(0xFF6B4BA0),
    lilacSub: Color(0xFF7B6997),
    blobAlpha: 0.16,
  );

  static const darkScheme = PastelScheme._(
    dark: true,
    page: Color(0xFF0E1916),
    ink: Color(0xFFE7F3ED),
    mute: Color(0xFFA0B8AC),
    line: Color(0xFF2A4036),
    card: Color(0xFF172720),
    glass: Color(0xFF172720),
    glassBorder: Color(0xFF2A4036),
    chip: Color(0xFF243B30),
    track: Color(0xFF30483B),
    dockTop: Color(0xFF1B2D24),
    dockBottom: Color(0xFF1B2D24),
    dockRing: Color(0xFF324C3D),
    tileActive: Color(0xFF2A5140),
    menuTile: Color(0xFF243E30),
    dockIcon: Color(0xFFA0B8AC),
    dockIconOn: Color(0xFF9CE5BE),
    menuIcon: Color(0xFF9CE5BE),
    dockShadow: Color(0x66000000),
    accent: Color(0xFF8DDDB4),
    onAccent: Color(0xFF103B29),
    chartA: Color(0xFF8DDDB4),
    chartB: Color(0xFF8CB3EC),
    chartC: Color(0xFFE6C083),
    limeBg: Color(0xFF203C2C),
    limeBg2: Color(0xFF2B523B),
    limeText: Color(0xFFA4E4BA),
    limeSub: Color(0xFFA0BEA8),
    blueBg: Color(0xFF203249),
    blueBg2: Color(0xFF2D4562),
    blueText: Color(0xFFA9CBFA),
    blueSub: Color(0xFFA2B6D0),
    amberBg: Color(0xFF3E3421),
    amberBg2: Color(0xFF55452A),
    amberText: Color(0xFFF0CF95),
    amberSub: Color(0xFFC4B18D),
    lilacBg: Color(0xFF322944),
    lilacBg2: Color(0xFF44365C),
    lilacText: Color(0xFFD2BAF5),
    lilacSub: Color(0xFFBAACCF),
    blobAlpha: 0.1,
  );

  /// Chọn bảng màu theo chế độ đã lưu ([Appearance]) hoặc theo hệ thống.
  static PastelScheme of(BuildContext context) {
    final m = Appearance.mode.value;
    final dark = switch (m) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system =>
        MediaQuery.platformBrightnessOf(context) == Brightness.dark,
    };
    return dark ? darkScheme : light;
  }
}
