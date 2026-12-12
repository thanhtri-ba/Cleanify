import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Bảng màu của bản HTML: giấy sáng/toi, và núi tuyết cho Thư viện.
class Pal {
  const Pal({
    required this.page,
    required this.card,
    required this.ink,
    required this.mute,
    required this.line,
    required this.chip,
    required this.track,
    required this.accent,
    required this.onAccent,
    required this.stage,
  });

  final Color page, card, ink, mute, line, chip, track, accent, onAccent, stage;

  static const paper = Pal(
    page: Color(0xFFF4ECDF),
    card: Color(0xFFFBF7EF),
    ink: Color(0xFF242522),
    mute: Color(0xFF797468),
    line: Color(0xFFDED5C6),
    chip: Color(0xFFE9E0D1),
    track: Color(0xFFD5CCBD),
    accent: Color(0xFF252622),
    onAccent: Color(0xFFFFF9EF),
    stage: Color(0xFFDDD9D0),
  );

  static const paperDark = Pal(
    page: Color(0xFF171A19),
    card: Color(0xFF242927),
    ink: Color(0xFFF5F4ED),
    mute: Color(0xFFC4CDC6),
    line: Color(0xFF4B584F),
    chip: Color(0xFF343D37),
    track: Color(0xFF505C54),
    accent: Color(0xFFEDF1E6),
    onAccent: Color(0xFF17201A),
    stage: Color(0xFF101311),
  );

  static const fuji = Pal(
    page: Color(0xFFF3F6F5),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF23353B),
    mute: Color(0xFF61777D),
    line: Color(0xFFD8E3E3),
    chip: Color(0xFFE8F0F0),
    track: Color(0xFFC9D6D6),
    accent: Color(0xFF233D48),
    onAccent: Color(0xFFFFFFFF),
    stage: Color(0xFFE6ECEC),
  );

  static const fujiDark = Pal(
    page: Color(0xFF171A19),
    card: Color(0xFF242927),
    ink: Color(0xFFF5F4ED),
    mute: Color(0xFFC4CDC6),
    line: Color(0xFF4B584F),
    chip: Color(0xFF343D37),
    track: Color(0xFF505C54),
    accent: Color(0xFFD9E9EC),
    onAccent: Color(0xFF17201A),
    stage: Color(0xFF101311),
  );

  /// Bảng màu Android, lấy đúng từ biến CSS của bản HTML (--page, --card, …).
  static const android = Pal(
    page: Color(0xFFF5F5F5),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF111111),
    mute: Color(0xFF666666),
    line: Color(0xFFE4E4E4),
    chip: Color(0xFFEDEDED),
    track: Color(0xFFD6D6D6),
    accent: Color(0xFF111111),
    onAccent: Color(0xFFFFFFFF),
    stage: Color(0xFFECECEC),
  );

  static const androidDark = Pal(
    page: Color(0xFF0A0A0A),
    card: Color(0xFF141414),
    ink: Color(0xFFF2F2F2),
    mute: Color(0xFF8E8E8E),
    line: Color(0xFF262626),
    chip: Color(0xFF222222),
    track: Color(0xFF3A3A3A),
    accent: Color(0xFFF2F2F2),
    onAccent: Color(0xFF111111),
    stage: Color(0xFF1A1A1A),
  );

  /// Bảng màu của Thư viện: núi tuyết trên iOS, bảng HTML trên Android.
  static Pal get thuVienSang => Platform.isAndroid ? android : fuji;
  static Pal get thuVienToi => Platform.isAndroid ? androidDark : fujiDark;

  /// Mặc định theo sáng/toi của Theme.
  static Pal of(BuildContext context) {
    final o = context.dependOnInheritedWidgetOfExactType<PalOverride>();
    final toi = Theme.of(context).brightness == Brightness.dark;
    if (o != null) return toi ? o.dark : o.light;
    if (Platform.isAndroid) return toi ? androidDark : android;
    return toi ? paperDark : paper;
  }
}

/// Đổi bảng màu cho cả một cây con (Thư viện dùng núi tuyết).
class PalOverride extends InheritedWidget {
  const PalOverride({
    super.key,
    required this.light,
    required this.dark,
    required super.child,
  });

  final Pal light, dark;

  @override
  bool updateShouldNotify(PalOverride old) =>
      old.light != light || old.dark != dark;
}

const Map<String, String> _icon = {
  'locKe':
      '<line x1="4" y1="8" x2="20" y2="8"/><circle cx="15" cy="8" r="2.4"/><line x1="4" y1="16" x2="20" y2="16"/><circle cx="9" cy="16" r="2.4"/>',
  'quet':
      '<path d="M4 9V6a2 2 0 0 1 2-2h3"/><path d="M15 4h3a2 2 0 0 1 2 2v3"/><path d="M20 15v3a2 2 0 0 1-2 2h-3"/><path d="M9 20H6a2 2 0 0 1-2-2v-3"/>',
  'lop': '<path d="M12 3.5 21 8l-9 4.5L3 8z"/><path d="M3 12.5 12 17l9-4.5"/>',
  'nha': '<path d="M4 11.5 12 5l8 6.5"/><path d="M6.5 10.5V19h11v-8.5"/>',
  'pie': '<path d="M12 3.5a8.5 8.5 0 1 1-8.5 8.5"/><path d="M12 3.5V12h8.5"/>',
  'cong':
      '<line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/>',
  'dong':
      '<line x1="6.5" y1="6.5" x2="17.5" y2="17.5"/><line x1="17.5" y1="6.5" x2="6.5" y2="17.5"/>',
  'kiem': '<path d="M5 12.5 10 17l9-10"/>',
  'tamdung':
      '<line x1="9" y1="6" x2="9" y2="18"/><line x1="15" y1="6" x2="15" y2="18"/>',
  'dongho': '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 1.8"/>',
  'muiTen':
      '<line x1="5" y1="12" x2="18" y2="12"/><polyline points="13,7 18,12 13,17"/>',
  'lui': '<polyline points="14,6 8,12 14,18"/>',
  'toi': '<polyline points="10,6 16,12 10,18"/>',
  'video':
      '<rect x="3" y="6.5" width="12" height="11" rx="2.5"/><path d="M15 11l5.5-3v8L15 13z"/>',
  'manhinh':
      '<rect x="4" y="4" width="16" height="12" rx="2.5"/><line x1="9" y1="20" x2="15" y2="20"/>',
  'khien':
      '<path d="M12 3.5l7 2.6v5.2c0 4.2-2.9 7.3-7 8.7-4.1-1.4-7-4.5-7-8.7V6.1z"/>',
  'o':
      '<rect x="3.5" y="3.5" width="9" height="9" rx="2"/><rect x="11.5" y="11.5" width="9" height="9" rx="2"/>',
  'anh':
      '<rect x="3.5" y="4" width="17" height="16" rx="3"/><circle cx="9" cy="10" r="1.8"/><path d="M4 17l5-4.5 4 3.5 2.5-2 4.5 4"/>',
  'thung':
      '<path d="M5 7h14"/><path d="M9 7V5h6v2"/><path d="M7 7l1 12h8l1-12"/>',
};

/// Icon nét của bản HTML, vẽ bằng SVG thật.
class Ico extends StatelessWidget {
  const Ico(
    this.name, {
    super.key,
    this.size = 20,
    this.color,
    this.weight = 1.8,
  });

  final String name;
  final double size;
  final Color? color;
  final double weight;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Pal.of(context).ink;
    final hex =
        '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final svg =
        '<svg xmlns="http://www.w3.org/2000/svg" width="$size" height="$size" '
        'viewBox="0 0 24 24" fill="none" stroke="$hex" stroke-width="$weight" '
        'stroke-linecap="round" stroke-linejoin="round">${_icon[name] ?? ''}</svg>';
    return SvgPicture.string(svg, width: size, height: size);
  }
}
