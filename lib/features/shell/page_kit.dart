import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/paper.dart';
import '../../theme/pal.dart';
import 'app_dock.dart';

/// Khung trang chung: nền giấy (hoặc núi tuyết), nội dung, và ảnh tràn viền dưới cùng.
class PaperPage extends StatelessWidget {
  const PaperPage({
    super.key,
    required this.children,
    this.backdrop,
    this.bleed,
    this.bottomPad = 150,
    this.padH = 20,
    this.padTop = 12,
    this.cuonDuoc = true,
    this.slivers = const [],
  });

  /// Các sliver lười (ví dụ lưới ảnh) đặt sau nội dung, chỉ dựng khi cần hiện.
  final List<Widget> slivers;

  /// Tắt kéo lên xuống (trang chủ cố định).
  final bool cuonDuoc;

  /// Lề ngang và lề trên của nội dung (trang chủ dùng 24 và 26 như HTML).
  final double padH;
  final double padTop;

  final List<Widget> children;

  /// Ảnh nền phủ đầu trang (Thư viện), có gradient mờ về màu nền.
  final String? backdrop;

  /// Ảnh tràn viền ở cuối trang (Bộ nhớ, Cài đặt, Kết quả).
  final Widget? bleed;
  final double bottomPad;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: p.page,
      body: Stack(
        children: [
          if (backdrop != null)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 420,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    backdrop!,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          p.page.withValues(alpha: .55),
                          p.page.withValues(alpha: .97),
                          p.page,
                        ],
                        stops: const [0, .6, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Positioned.fill(
            child: CustomScrollView(
              physics: cuonDuoc ? null : const NeverScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(padH, top + padTop, padH, 0),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(children),
                  ),
                ),
                ...slivers,
                if (bleed != null) SliverToBoxAdapter(child: bleed),
                // Luôn chừa đủ cho thanh dock: dock nổi trên MỌI trang, nên
                // trang nào đặt bottomPad nhỏ hơn thì nút ở cuối trang bị che
                // (trang Kết quả đặt 40 trong khi dock chiếm khoảng 100).
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: math.max(bottomPad, AppDock.chiemDay(context)),
                  ),
                ),
              ],
            ),
          ),
          if (backdrop == null)
            Positioned.fill(
              child: IgnorePointer(child: PaperGrain(opacity: .055)),
            ),
        ],
      ),
    );
  }
}

/// Tiêu đề trang, có nút quay lại tròn nếu cần.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, {super.key, this.back = false, this.trailing});

  final String title;
  final bool back;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 18),
      child: Row(
        children: [
          if (back) ...[
            RoundBtn(
              icon: 'lui',
              label: 'Quay lại',
              onTap: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
                color: p.ink,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class RoundBtn extends StatelessWidget {
  const RoundBtn({
    super.key,
    required this.icon,
    required this.onTap,
    this.label,
    this.size = 44,
  });

  final String icon;
  final VoidCallback onTap;
  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: p.card,
            shape: BoxShape.circle,
            border: Border.all(color: p.line),
          ),
          child: Ico(icon, size: 20, color: p.ink),
        ),
      ),
    );
  }
}

class PrimaryBtn extends StatelessWidget {
  const PrimaryBtn({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.height = 54,
    this.radius = 19,
    this.leftAlign = false,
  });

  final String label;
  final VoidCallback? onTap;
  final String? icon;
  final double height;
  final double radius;
  final bool leftAlign;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final btn = SizedBox(
      width: double.infinity,
      height: height,
      child: Material(
        color: onTap == null ? p.track : p.accent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: leftAlign ? 22 : 16),
            child: Row(
              mainAxisAlignment: leftAlign
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Ico(icon!, size: 20, color: p.onAccent, weight: 1.85),
                  const SizedBox(width: 12),
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.onAccent,
                      fontSize: leftAlign ? 20 : 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    // Nút chính trang chủ có "bậc" bóng bên dưới, giống .paper-overview .nut-chinh.
    if (!leftAlign) return btn;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x45D3C6B2),
            offset: Offset(0, 5),
            blurRadius: 0,
          ),
        ],
      ),
      child: btn,
    );
  }
}

class GhostBtn extends StatelessWidget {
  const GhostBtn({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.height = 52,
  });

  final String label;
  final VoidCallback onTap;
  final String? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Material(
        color: p.card,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: p.line),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Ico(icon!, size: 18, color: p.ink, weight: 2),
                  const SizedBox(width: 9),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: p.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PalCard extends StatelessWidget {
  const PalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 20,
    this.margin = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: p.line),
      ),
      child: child,
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 22, 8, 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
          color: p.mute,
        ),
      ),
    );
  }
}

/// Viên thuốc chọn một trong nhiều mức, giống `.nhom-nho`.
class Segment extends StatelessWidget {
  const Segment({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.chip,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selected ? p.card : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: i == selected ? p.ink : p.mute,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Công tắc giống `.congtac`.
class SwitchBtn extends StatelessWidget {
  const SwitchBtn({super.key, required this.on, required this.onChanged});

  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Semantics(
      toggled: on,
      child: GestureDetector(
        onTap: () => onChanged(!on),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 50,
          height: 30,
          decoration: BoxDecoration(
            color: on ? p.accent : p.track,
            borderRadius: BorderRadius.circular(999),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            alignment: on ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.all(3),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: on ? p.onAccent : Colors.white,
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 3,
                    offset: Offset(0, 1),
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

/// Vòng 72 vạch, y như TickRing của bản HTML.
class TickRing extends StatelessWidget {
  const TickRing({
    super.key,
    required this.progress,
    this.size = 196,
    this.center,
    this.segments,
  });

  final double progress;
  final double size;
  final Widget? center;

  /// Nếu có: vòng chia nhiều màu, mỗi phần là (tỉ lệ của cả vòng, màu).
  final List<(double, Color)>? segments;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _TickPainter(
              progress.clamp(0, 1),
              p.ink,
              p.track,
              segments,
            ),
          ),
          ?center,
        ],
      ),
    );
  }
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.f, this.ink, this.track, this.segs);

  final double f;
  final Color ink, track;
  final List<(double, Color)>? segs;

  Color _mauTai(double t) {
    if (segs == null) return t < f ? ink : track;
    var acc = 0.0;
    for (final (len, col) in segs!) {
      acc += len;
      if (t < acc) return col;
    }
    return track;
  }

  @override
  void paint(Canvas canvas, Size s) {
    final size = s.width;
    final c = size / 2;
    final ro = c - 3;
    final ri = ro - size * .17;
    final w = (size / 72).clamp(2.0, 3.4).toDouble();
    for (var i = 0; i < 72; i++) {
      final t = i / 72;
      final a = -math.pi / 2 + t * math.pi * 2;
      final r1 = i % 6 == 0 ? ri - size * .04 : ri;
      final paint = Paint()
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round
        ..color = _mauTai(t);
      canvas.drawLine(
        Offset(c + math.cos(a) * r1, c + math.sin(a) * r1),
        Offset(c + math.cos(a) * ro, c + math.sin(a) * ro),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.f != f || old.ink != ink || old.track != track || old.segs != segs;
}
