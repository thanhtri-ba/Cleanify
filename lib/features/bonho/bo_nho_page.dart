import 'package:flutter/material.dart';

import '../../core/platform/device_storage.dart';
import '../../core/platform/device_text.dart';
import '../../core/scanner/scan_service.dart';
import '../../theme/pastel_scheme.dart';
import '../../theme/tick_dial.dart';
import '../nhom/nhom_page.dart' show dungLuong;
import '../shell/page_kit.dart';

class BoNhoPage extends StatefulWidget {
  const BoNhoPage({super.key, required this.service});
  final ScanService service;

  @override
  State<BoNhoPage> createState() => _BoNhoPageState();
}

class _BoNhoPageState extends State<BoNhoPage> {
  int _tong = 0;
  int _trong = 0;

  @override
  void initState() {
    super.initState();
    _nap();
  }

  Future<void> _nap() async {
    final r = await DeviceStorage.read();
    if (!mounted || r == null) return;
    setState(() {
      _tong = r.total;
      _trong = r.free;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final s = widget.service;
        final daDung = _tong - _trong;
        final f = _tong <= 0 ? 0.0 : daDung / _tong;
        final sauDon = _trong + s.byteXoaDuoc;

        return PageScaffold(
          title: 'Bộ nhớ',
          subtitle: _tong <= 0
              ? 'Chưa đọc được dung lượng máy'
              : '${dungLuong(daDung)} / ${dungLuong(_tong)} đã dùng',
          showBack: false,
          children: [
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
              decoration: BoxDecoration(
                color: t.card,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                children: [
                  TickRing(
                    parts: [(f.clamp(0.0, 1.0).toDouble(), t.accent)],
                    size: 196,
                    track: t.track,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${(f * 100).round()}',
                          style: TextStyle(
                            fontSize: 46,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1.5,
                            color: t.ink,
                          ),
                        ),
                        Text(
                          '%',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                            color: t.mute,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_tong > 0)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: SizedBox(
                        height: 14,
                        child: Row(
                          children: [
                            Expanded(
                              flex: daDung < 1 ? 1 : daDung ~/ 1000000,
                              child: Container(color: t.accent),
                            ),
                            const SizedBox(width: 2),
                            Expanded(
                              flex: _trong < 1 ? 1 : _trong ~/ 1000000,
                              child: Container(color: t.track),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  _Dong(mau: t.accent, ten: 'Đã dùng', gia: dungLuong(daDung)),
                  _Dong(
                    mau: t.track,
                    ten: 'Còn trống',
                    phu: 'theo số hệ điều hành hiện trong $storageSettingsPath',
                    gia: dungLuong(_trong),
                    dau: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (s.pha == PhaQuet.xong && s.anhXoaDuoc > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: t.card,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    _Dong(
                      mau: t.mute,
                      ten: 'Ảnh trùng dọn được',
                      phu: '${s.anhXoaDuoc} ảnh trong ${s.nhom.length} nhóm',
                      gia: s.byteXoaDuoc > 0 ? dungLuong(s.byteXoaDuoc) : '—',
                    ),
                    if (s.byteXoaDuoc > 0)
                      _Dong(
                        mau: t.ink,
                        ten: 'Còn trống sau khi dọn',
                        gia: dungLuong(sauDon),
                        dau: false,
                      ),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  s.pha == PhaQuet.xong
                      ? 'Lần quét gần nhất không tìm thấy nhóm nào.'
                      : 'Quét thư viện để biết bao nhiêu dung lượng là ảnh trùng.',
                  style: TextStyle(fontSize: 13, height: 1.5, color: t.mute),
                ),
              ),
            const SizedBox(height: 10),
            if (_tong <= 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Dung lượng máy đọc qua kênh native của hệ điều hành, '
                  'nên trên máy ảo có thể không có số.',
                  style: TextStyle(fontSize: 12, height: 1.5, color: t.mute),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Dong extends StatelessWidget {
  const _Dong({
    required this.mau,
    required this.ten,
    required this.gia,
    this.phu,
    this.dau = true,
  });
  final Color mau;
  final String ten;
  final String gia;
  final String? phu;
  final bool dau;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: dau ? null : Border(top: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: mau,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ten, style: TextStyle(fontSize: 14, color: t.ink)),
                if (phu != null)
                  Text(phu!, style: TextStyle(fontSize: 12, color: t.mute)),
              ],
            ),
          ),
          Text(
            gia,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: t.ink,
            ),
          ),
        ],
      ),
    );
  }
}
