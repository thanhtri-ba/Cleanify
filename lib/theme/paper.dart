import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'pastel_scheme.dart';

/// Nền giấy, viền xé và dải phong cảnh — phần "chất liệu" của bản thiết kế.
///
/// Mọi số ở đây lấy thẳng từ Cleanify.html: nền giấy là hai vầng sáng toả từ
/// góc trên, mép tranh là một đường xé (clip-path trong CSS), và tranh luôn
/// dán ở đáy trang như ảnh dán vào sổ.

/// Một khung cảnh người dùng chọn được cho trang chủ.
@immutable
class Scenery {
  const Scenery(this.id, this.name, this.asset);
  final String id;
  final String name;
  final String asset;
}

/// Khung cảnh dùng chung + lựa chọn đã lưu.
class Sceneries {
  Sceneries._();

  static const all = <Scenery>[
    Scenery('town', 'Phố kỷ niệm', 'assets/scenes/town.jpg'),
    Scenery('japan', 'Nắng Nhật Bản', 'assets/scenes/japan.jpg'),
    Scenery('tram', 'Phố cổ châu Âu', 'assets/scenes/tram.webp'),
    Scenery('railway', 'Chuyến tàu mùa hạ', 'assets/scenes/railway.webp'),
    Scenery('seaside', 'Biển chiều', 'assets/scenes/seaside.jpg'),
  ];

  /// Tranh nền của từng trang phụ, giống bản web: bộ nhớ dùng phố cổ, cài đặt
  /// và kết quả dùng chuyến tàu.
  static const tram = 'assets/scenes/tram.webp';
  static const railway = 'assets/scenes/railway.webp';
  static const fuji = 'assets/scenes/fuji-library.webp';

  static final ValueNotifier<String> chon = ValueNotifier<String>('town');

  static Scenery get hienTai =>
      all.firstWhere((s) => s.id == chon.value, orElse: () => all.first);

  static Future<File?> _file() async {
    try {
      final d = await getApplicationSupportDirectory();
      return File('${d.path}/scenery.txt');
    } catch (_) {
      return null; // Môi trường test không có path_provider.
    }
  }

  static Future<void> load() async {
    try {
      final f = await _file();
      if (f == null || !await f.exists()) return;
      final v = (await f.readAsString()).trim();
      if (all.any((s) => s.id == v)) chon.value = v;
    } catch (_) {}
  }

  static Future<void> set(String id) async {
    if (!all.any((s) => s.id == id)) return;
    chon.value = id;
    try {
      final f = await _file();
      await f?.writeAsString(id);
    } catch (_) {}
  }
}

/// Nền trang: giấy phẳng + hai vầng sáng rất nhạt toả từ góc trên phải,
/// đúng như `radial-gradient` của bản web. Thêm một lớp hạt giấy mảnh.
class PaperSurface extends StatelessWidget {
  const PaperSurface({super.key, required this.child, this.grain = true});

  final Widget child;
  final bool grain;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    final sang = t.dark ? 0.05 : 0.42;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(child: ColoredBox(color: t.page)),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.55, -1),
                    radius: 1.25,
                    colors: [
                      Colors.white.withValues(alpha: sang),
                      t.page.withValues(alpha: 0),
                    ],
                  ),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        if (!t.dark)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0.9, -0.1),
                      radius: 0.95,
                      colors: [
                        const Color(0xFFE9D8BA).withValues(alpha: 0.28),
                        const Color(0xFFE9D8BA).withValues(alpha: 0),
                      ],
                    ),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        child,
        // Hạt giấy nằm TRÊN mọi thứ, phủ cả tranh lẫn dải viền xé. Nếu để
        // dưới, dải viền xé vẽ đè lên sẽ sạch trơn và lộ ra thành một băng
        // sáng hình chữ nhật — đúng vết nối ngang đã thấy trên máy.
        if (grain)
          const Positioned.fill(child: IgnorePointer(child: PaperGrain())),
      ],
    );
  }
}

/// Lớp hạt giấy: một ô nhiễu 128px lặp kín trang, mờ đến mức chỉ cảm thấy.
class PaperGrain extends StatefulWidget {
  const PaperGrain({super.key, this.opacity = 0.055});
  final double opacity;

  static Future<ui.Image>? _anh;

  static Future<ui.Image> _tao() {
    const n = 128;
    final rnd = math.Random(7);
    final px = Uint8List(n * n * 4);
    for (var i = 0; i < n * n; i++) {
      final a = rnd.nextInt(256);
      px[i * 4 + 3] = a; // đen, chỉ đổi độ đục
    }
    final c = Completer<ui.Image>();
    ui.decodeImageFromPixels(px, n, n, ui.PixelFormat.rgba8888, c.complete);
    return c.future;
  }

  @override
  State<PaperGrain> createState() => _PaperGrainState();
}

class _PaperGrainState extends State<PaperGrain> {
  ui.Image? _img;

  @override
  void initState() {
    super.initState();
    _nap();
  }

  Future<void> _nap() async {
    try {
      final i = await (PaperGrain._anh ??= PaperGrain._tao());
      if (mounted) setState(() => _img = i);
    } catch (_) {
      // Không vẽ được hạt giấy thì thôi, nền vẫn đúng màu.
    }
  }

  @override
  Widget build(BuildContext context) {
    final img = _img;
    if (img == null) return const SizedBox.shrink();
    final t = PastelScheme.of(context);
    return RepaintBoundary(
      child: Opacity(
        opacity: t.dark ? widget.opacity * 0.6 : widget.opacity,
        child: CustomPaint(painter: _GrainPainter(img), size: Size.infinite),
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  _GrainPainter(this.image);
  final ui.Image image;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..shader = ImageShader(
        image,
        TileMode.repeated,
        TileMode.repeated,
        Matrix4.identity().storage,
      );
    canvas.drawRect(Offset.zero & size, p);
  }

  @override
  bool shouldRepaint(_GrainPainter old) => old.image != image;
}

/// Đường rách của một mép giấy, tính theo pixel.
///
/// Không phải răng cưa đều: có sóng lớn chạy chậm, răng nhỏ lô nhô chen vào và
/// thỉnh thoảng một vết rách sâu. [seed] quyết định hình rách — cùng seed thì
/// vẽ lại bao nhiêu lần cũng ra đúng mép đó, không nhấp nháy khi dựng lại.
List<Offset> _duongRach(double w, double h, int seed) {
  // Một răng khoảng 6px: đủ nhỏ để thành xơ giấy, chưa nhỏ tới mức thành nhiễu.
  final n = math.max(16, (w / 6).round());
  final rnd = math.Random(seed);
  final lech = List<double>.generate(n + 1, (_) => rnd.nextDouble());
  final sau = List<double>.generate(n + 1, (_) => rnd.nextDouble());
  final ra = <Offset>[];
  for (var i = 0; i <= n; i++) {
    final t = i / n;
    var y =
        0.54 +
        0.15 * math.sin(t * math.pi * 2 * 1.2 + seed * 0.7) +
        0.07 * math.sin(t * math.pi * 2 * 4.3 + 2.1) +
        0.07 * (lech[i] - 0.5) * 2;
    if (sau[i] > 0.93) y += 0.17;
    y = y.clamp(0.2, 0.98);
    final x = (t * w + (lech[i] - 0.5) * 2.4).clamp(0.0, w);
    ra.add(Offset(x, y * h));
  }
  return ra;
}

/// Cắt mép TRÊN của [child] thành mép giấy rách.
///
/// Quan trọng: không tô màu giấy đè lên ảnh. Phần bị xé đi để lộ thẳng nền
/// trang phía sau, nên mảng giấy luôn khớp tuyệt đối với nền — kể cả khi nền
/// có vầng sáng gradient hay lớp hạt. Tô đè thì chỉ cần lệch 2% là thành một
/// đường mờ chạy ngang.
class TornTop extends StatelessWidget {
  const TornTop({
    super.key,
    required this.child,
    this.height = 38,
    this.seed = 7,
    this.shadow = true,
  });

  final Widget child;

  /// Độ cao vùng rách.
  final double height;
  final int seed;

  /// Bóng tờ giấy đổ xuống ảnh, chỉ vẽ bên trong phần ảnh còn lại.
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        ClipPath(
          clipper: _CatRach(height: height, seed: seed),
          child: child,
        ),
        if (shadow)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: height + 14,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _BongRach(height: height, seed: seed, dark: t.dark),
              ),
            ),
          ),
      ],
    );
  }
}

class _CatRach extends CustomClipper<Path> {
  const _CatRach({required this.height, required this.seed});
  final double height;
  final int seed;

  @override
  Path getClip(Size size) {
    final diem = _duongRach(size.width, height, seed);
    final p = Path()..moveTo(0, diem.first.dy);
    for (final d in diem) {
      p.lineTo(d.dx, d.dy);
    }
    return p
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_CatRach old) => old.height != height || old.seed != seed;
}

/// Bóng của tờ giấy đổ lên ảnh: vẽ bóng của phần giấy, cắt gọn trong vùng ảnh.
class _BongRach extends CustomPainter {
  _BongRach({required this.height, required this.seed, required this.dark});
  final double height;
  final int seed;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final diem = _duongRach(size.width, height, seed);
    final giay = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0);
    for (var i = diem.length - 1; i >= 0; i--) {
      giay.lineTo(diem[i].dx, diem[i].dy);
    }
    giay.close();

    final anh = Path()..moveTo(0, diem.first.dy);
    for (final d in diem) {
      anh.lineTo(d.dx, d.dy);
    }
    anh
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.save();
    canvas.clipPath(anh);
    canvas.drawPath(
      giay.shift(const Offset(0, 3)),
      Paint()
        ..color = dark ? const Color(0x59000000) : const Color(0x2E3F3016)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BongRach old) =>
      old.height != height || old.seed != seed || old.dark != dark;
}

/// Tranh phủ kín cả trang làm nền, phía trên là một lớp giấy mờ dần xuống để
/// chữ vẫn đọc được. Nội dung trang nằm đè lên trên.
class ScenicBackground extends StatelessWidget {
  const ScenicBackground({
    super.key,
    required this.asset,
    this.solid = 0.18,
    this.fade = 0.45,
    this.minAlpha = 0.08,
    this.cover = true,
  });

  final String asset;

  /// Tới mốc này (tỉ lệ chiều cao) lớp giấy còn gần như đặc.
  final double solid;

  /// Tới mốc này lớp giấy đã mỏng hẳn, tranh hiện rõ.
  final double fade;

  /// Độ đục còn lại ở đáy — không để 0, tranh sẽ chói dưới chân trang.
  final double minAlpha;

  /// true: tranh phủ kín khung. false: tranh neo đáy theo bề ngang.
  final bool cover;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    final anh = Image.asset(
      asset,
      fit: cover ? BoxFit.cover : BoxFit.fitWidth,
      alignment: Alignment.bottomCenter,
      excludeFromSemantics: true,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: t.page),
        if (cover)
          anh
        else
          Align(alignment: Alignment.bottomCenter, child: anh),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, solid, fade, 1],
              colors: t.dark
                  ? [
                      t.page,
                      t.page.withValues(alpha: 0.96),
                      t.page.withValues(alpha: 0.74),
                      t.page.withValues(alpha: 0.52),
                    ]
                  : [
                      t.page,
                      t.page.withValues(alpha: 0.94),
                      t.page.withValues(alpha: 0.34),
                      t.page.withValues(alpha: minAlpha),
                    ],
            ),
          ),
          child: const SizedBox.expand(),
        ),
      ],
    );
  }
}

/// Dải phong cảnh dán ở đáy trang: ảnh neo đáy, mép trên bị xé.
class LandscapeStrip extends StatelessWidget {
  const LandscapeStrip({
    super.key,
    required this.asset,
    this.height = 330,
    this.alignment = Alignment.bottomCenter,
  });

  final String asset;
  final double height;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    return SizedBox(
      // Phải nêu cả bề ngang: trong Align (hoặc bất cứ chỗ nào ràng buộc lỏng)
      // mà chỉ có chiều cao thì Image tự lấy bề ngang theo tỉ lệ gốc và tranh
      // co lại thành một dải hẹp giữa trang.
      width: double.infinity,
      height: height,
      child: TornTop(
        height: 28,
        seed: 19,
        child: Image.asset(
          asset,
          fit: BoxFit.cover,
          alignment: alignment,
          excludeFromSemantics: true,
          // Ảnh tối lại một chút ở chế độ tối để không chói trên nền xanh sâu.
          color: t.dark ? const Color(0x59171A19) : null,
          colorBlendMode: t.dark ? BlendMode.srcATop : null,
        ),
      ),
    );
  }
}

/// Con tem dán trên tranh trang chủ (`.paper-scene-stamp`).
class PaperStamp extends StatelessWidget {
  const PaperStamp({
    super.key,
    this.label = 'CLEANIFY',
    this.line = 'Giữ kỷ niệm.',
  });
  final String label;
  final String line;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: 5 * math.pi / 180,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xFF183D44).withValues(alpha: 0.22),
          border: Border.all(
            color: const Color(0xFFFAF4E3).withValues(alpha: 0.67),
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 7,
                height: 1.2,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w600,
                color: Color(0xD9FFFAF0),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              line,
              style: const TextStyle(
                fontSize: 11,
                height: 1.2,
                fontWeight: FontWeight.w500,
                color: Color(0xFFFFFAF0),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Nút chính của bản giấy: mực đậm, bo 19, có lớp bóng xếp như giấy dày.
class PaperButton extends StatelessWidget {
  const PaperButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.height = 54,
    this.filled = true,
    this.fontSize = 18,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final double height;
  final bool filled;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    final tat = onPressed == null;
    final nen = filled ? t.accent : t.card;
    final chu = filled ? t.onAccent : t.ink;
    return Opacity(
      opacity: tat ? 0.5 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          boxShadow: filled && !t.dark
              ? const [
                  BoxShadow(color: Color(0x45D3C6B2), offset: Offset(0, 5)),
                  BoxShadow(
                    color: Color(0x123C3013),
                    blurRadius: 24,
                    offset: Offset(0, 9),
                  ),
                ]
              : const [],
        ),
        child: SizedBox(
          height: height,
          child: Material(
            color: nen,
            borderRadius: BorderRadius.circular(19),
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(19),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(
                    color: filled
                        ? (t.dark ? t.accent : const Color(0xFF141510))
                        : t.line,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[icon!, const SizedBox(width: 10)],
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.4,
                          color: chu,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bảng chọn khung cảnh, trượt vào từ mép trái như bản web.
Future<void> moChonKhungCanh(BuildContext context) => showGeneralDialog<void>(
  context: context,
  barrierDismissible: true,
  barrierLabel: 'Đóng',
  barrierColor: const Color(0x88242019),
  transitionDuration: const Duration(milliseconds: 320),
  pageBuilder: (context, a1, a2) => const _ChonKhungCanh(),
  transitionBuilder: (context, a, _, child) => SlideTransition(
    position: Tween<Offset>(
      begin: const Offset(-1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
    child: child,
  ),
);

class _ChonKhungCanh extends StatelessWidget {
  const _ChonKhungCanh();

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          8,
          MediaQuery.paddingOf(context).top + 8,
          8,
          MediaQuery.paddingOf(context).bottom + 8,
        ),
        child: Material(
          color: t.card,
          borderRadius: const BorderRadius.horizontal(
            right: Radius.circular(26),
          ),
          child: Container(
            width: math.min(330.0, MediaQuery.sizeOf(context).width - 48),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              border: Border.all(color: t.line),
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(26),
              ),
            ),
            child: ValueListenableBuilder<String>(
              valueListenable: Sceneries.chon,
              builder: (context, dangChon, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Khung cảnh',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.7,
                            color: t.ink,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        tooltip: 'Đóng',
                        icon: Icon(Icons.close_rounded, color: t.ink, size: 20),
                        style: IconButton.styleFrom(
                          backgroundColor: t.chip,
                          minimumSize: const Size(34, 34),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Một góc mới cho kỷ niệm.',
                    style: TextStyle(fontSize: 13, color: t.mute),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.78,
                      padding: EdgeInsets.zero,
                      children: [
                        for (final s in Sceneries.all)
                          _OKhungCanh(
                            canh: s,
                            chon: s.id == dangChon,
                            onTap: () async {
                              await Sceneries.set(s.id);
                              if (context.mounted) {
                                Navigator.of(context).maybePop();
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OKhungCanh extends StatelessWidget {
  const _OKhungCanh({
    required this.canh,
    required this.chon,
    required this.onTap,
  });
  final Scenery canh;
  final bool chon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    return Semantics(
      button: true,
      selected: chon,
      label: canh.name,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: chon ? t.track : t.chip,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: chon ? t.ink : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    canh.asset,
                    fit: BoxFit.cover,
                    alignment: Alignment.bottomCenter,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(5, 10, 5, 4),
                child: Text(
                  canh.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: t.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
