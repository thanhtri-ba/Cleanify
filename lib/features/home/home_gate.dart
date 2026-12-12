import 'package:flutter/material.dart';

import '../../core/scanner/scan_service.dart';
import '../../theme/pal.dart';
import '../nhom/nhom_chung.dart';
import '../shell/anh_nho.dart';
import '../shell/app_dock.dart';
import '../shell/page_kit.dart';
import 'home_page.dart';
import 'lan_quet.dart';

/// Chọn màn: đang quét thì hiện tiến trình, còn lại thì trang chủ.
/// Khi quét xong thì chuyển thẳng sang trang Thư viện.
class HomeGate extends StatefulWidget {
  const HomeGate({super.key, required this.service});

  final ScanService service;

  @override
  State<HomeGate> createState() => _HomeGateState();
}

class _HomeGateState extends State<HomeGate> {
  PhaQuet? _pha;

  @override
  void initState() {
    super.initState();
    _pha = widget.service.pha;
    widget.service.addListener(_theoDoi);
  }

  @override
  void dispose() {
    widget.service.removeListener(_theoDoi);
    super.dispose();
  }

  void _theoDoi() {
    final truoc = _pha;
    final bay = widget.service.pha;
    _pha = bay;
    if (truoc == PhaQuet.dangQuet && bay == PhaQuet.xong) {
      LanQuet.save(widget.service);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AppDock.goTab('thuvien');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) => widget.service.pha == PhaQuet.dangQuet
          ? ScanView(service: widget.service)
          : HomePage(service: widget.service),
    );
  }
}

/// Màn đang quét: vòng 72 vạch, các bước, nút tạm dừng/hủy và nhóm hiện dần.
class ScanView extends StatefulWidget {
  const ScanView({super.key, required this.service});

  final ScanService service;

  @override
  State<ScanView> createState() => _ScanViewState();
}

class _ScanViewState extends State<ScanView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _quet = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void dispose() {
    _quet.dispose();
    super.dispose();
  }

  List<Widget> _goc(Pal p) {
    final vien = BorderSide(color: p.ink.withValues(alpha: .7), width: 2.5);
    Widget g(double? l, double? t, double? r, double? b, Border border) =>
        Positioned(
          left: l,
          top: t,
          right: r,
          bottom: b,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(border: border),
          ),
        );
    return [
      g(14, 14, null, null, Border(top: vien, left: vien)),
      g(null, 14, 14, null, Border(top: vien, right: vien)),
      g(14, null, null, 14, Border(bottom: vien, left: vien)),
      g(null, null, 14, 14, Border(bottom: vien, right: vien)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final s = widget.service;
    final tong = s.tongAnh;
    // Theo công việc, không theo số ảnh: xem ScanService.tienDo. Dòng
    // "${s.daQuet} / $tong ảnh" bên dưới vẫn là số ảnh thật.
    final f = s.tienDo.clamp(0.0, 1.0).toDouble();
    final giay = s.conLai?.inSeconds;
    final nhom = s.nhom;
    final anh = s.anhVuaQuet;
    return PaperPage(
      children: [
        ScreenTitle(
          'Cleanify',
          trailing: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: p.accent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: p.onAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  'Đang quét',
                  style: TextStyle(
                    color: p.onAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Khung ngắm: ảnh vừa quét trôi qua, một vạch sáng quét từ trên xuống.
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            height: 280,
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 450),
                    child: anh != null
                        ? KeyedSubtree(
                            key: ValueKey(anh.id),
                            child: AnhNho(anh, canh: 600, banKinh: 0),
                          )
                        : ColoredBox(
                            key: const ValueKey('trong'),
                            color: p.chip,
                          ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0, .45, 1],
                        colors: [
                          p.page.withValues(alpha: .15),
                          p.page.withValues(alpha: 0),
                          p.page.withValues(alpha: .9),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _quet,
                    builder: (context, _) => Align(
                      alignment: Alignment(0, -1 + 2 * _quet.value),
                      child: Container(
                        height: 70,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              p.ink.withValues(alpha: 0),
                              p.ink.withValues(alpha: .10),
                              p.ink.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _quet,
                    builder: (context, _) => Align(
                      alignment: Alignment(0, -1 + 2 * _quet.value),
                      child: Container(
                        height: 3,
                        margin: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              p.ink.withValues(alpha: .85),
                              Colors.transparent,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: p.ink.withValues(alpha: .25),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                ..._goc(p),
                Positioned(
                  left: 46,
                  bottom: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: p.card.withValues(alpha: .92),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: p.line),
                    ),
                    child: Text(
                      '${s.daQuet} / $tong ảnh',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${(f * 100).round()}%',
              style: TextStyle(
                fontSize: 56,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: -2,
                color: p.ink,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  giay != null ? 'còn khoảng $giay giây' : 'đang chuẩn bị…',
                  style: TextStyle(fontSize: 13, color: p.mute),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 6,
            child: Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: p.track)),
                FractionallySizedBox(
                  widthFactor: f,
                  heightFactor: 1,
                  child: ColoredBox(color: p.ink),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        PalCard(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
          radius: 22,
          child: Column(
            children: [
              _Buoc(
                index: 0,
                buoc: s.buoc,
                ten: 'Đọc thư viện',
                phu: '$tong ảnh',
                pal: p,
              ),
              _Buoc(
                index: 1,
                buoc: s.buoc,
                ten: 'Tính đặc trưng ảnh',
                phu: 'Trên máy',
                pal: p,
              ),
              _Buoc(index: 2, buoc: s.buoc, ten: 'Gom nhóm', phu: null, pal: p),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: GhostBtn(
                label: s.tamDung ? 'Tiếp tục' : 'Tạm dừng',
                icon: 'tamdung',
                onTap: s.doiTamDung,
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 120,
              height: 52,
              child: Material(
                color: p.chip,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: s.huy,
                  child: Center(
                    child: Text(
                      'Hủy',
                      style: TextStyle(
                        color: p.mute,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Quét trên máy. Giữ app mở để tiếp tục.',
          style: TextStyle(fontSize: 13, color: p.mute, height: 1.5),
        ),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
          child: Row(
            children: [
              Text(
                'ĐANG TÌM THẤY',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: .4,
                  color: p.mute,
                ),
              ),
              const Spacer(),
              Text(
                nhom.isEmpty ? 'chưa có nhóm nào' : '${nhom.length} nhóm',
                style: TextStyle(fontSize: 13, color: p.mute),
              ),
            ],
          ),
        ),
        for (var i = nhom.length - 1; i >= 0; i--)
          GroupTile(group: nhom[i], index: i + 1, service: widget.service),
      ],
    );
  }
}

class _Buoc extends StatelessWidget {
  const _Buoc({
    required this.index,
    required this.buoc,
    required this.ten,
    required this.phu,
    required this.pal,
  });

  final int index, buoc;
  final String ten;
  final String? phu;
  final Pal pal;

  @override
  Widget build(BuildContext context) {
    final xong = index < buoc;
    final dang = index == buoc;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          if (xong)
            Ico('kiem', size: 18, color: pal.ink, weight: 2.2)
          else
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: dang ? pal.ink : pal.track, width: 2),
              ),
            ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              ten,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                color: xong || dang ? pal.ink : pal.mute,
                fontWeight: dang ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          if (phu != null) ...[
            const Spacer(),
            Flexible(
              child: Text(
                phu!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(fontSize: 13, color: pal.mute),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
