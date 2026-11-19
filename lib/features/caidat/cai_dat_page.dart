import 'package:flutter/material.dart';

import '../../core/dino_engine.dart' show dinoSize;
import '../../core/scanner/scan_service.dart';
import '../../theme/appearance.dart';
import '../../theme/pastel_scheme.dart';
import '../chandoan/man_chan_doan.dart';
import '../nhom/nhom_page.dart' show dungLuong, mucGom, mucTu, moTaNguong;
import '../shell/page_kit.dart';

class CaiDatPage extends StatelessWidget {
  const CaiDatPage({super.key, required this.service});
  final ScanService service;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([service, Appearance.mode]),
      builder: (context, _) {
        final t = PastelScheme.of(context);
        final r = service.baoCao;
        return PageScaffold(
          title: 'Cài đặt',
          showBack: false,
          children: [
            const SizedBox(height: 10),
            _Nhan('Giao diện'),
            _Hop(children: [
              _Dong(
                ten: 'Chế độ màu',
                cuoi: _ChonNho(
                  muc: const ['Tự động', 'Sáng', 'Tối'],
                  dang: switch (Appearance.mode.value) {
                    ThemeMode.system => 0,
                    ThemeMode.light => 1,
                    ThemeMode.dark => 2,
                  },
                  doi: (i) => Appearance.set(switch (i) {
                    0 => ThemeMode.system,
                    1 => ThemeMode.light,
                    _ => ThemeMode.dark,
                  }),
                ),
              ),
            ]),

            _Nhan('Mức gom nhóm'),
            _Hop(children: [
              _Dong(
                ten: 'Độ giống tối thiểu',
                phu: moTaNguong(service.nguong),
                // Lấy thẳng từ SimilarLevel: ba mức ở đây và ở trang Nhóm ảnh
                // là cùng một bộ số, không thể lệch nhau.
                cuoi: _ChonNho(
                  muc: [for (final m in mucGom) m.label],
                  dang: mucGom.indexOf(mucTu(service.nguong)),
                  doi: (i) => service.datNguong(mucGom[i].cosine),
                ),
              ),
            ]),
            _Nhan('Bảo vệ'),
            _Hop(children: [
              _Dong(
                ten: 'Không xóa ảnh yêu thích',
                phu: 'Ảnh đánh dấu tim luôn được giữ.',
                cuoi: Switch(
                  value: service.baoVeYeuThich,
                  onChanged: service.doiBaoVeYeuThich,
                ),
              ),
            ]),

            _Nhan('Nâng cao'),
            _Hop(children: [
              _Dong(
                ten: 'Bộ nhớ đệm đặc trưng',
                phu: null,
                duoi: _CoDem(service: service),
                cuoi: TextButton(
                  onPressed: () async {
                    await service.xoaDem();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đã xóa bộ nhớ đệm.')),
                    );
                  },
                  child: const Text('Xóa'),
                ),
              ),
              _Dong(
                ten: 'Màn hình chẩn đoán',
                phu: 'Ngưỡng chỉnh tay, số liệu từng cặp.',
                cuoi: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      settings: const RouteSettings(name: 'nodock'),
                      builder: (_) => const ScanPage(),
                    ),
                  ),
                  child: const Text('Mở'),
                ),
              ),
            ]),

            if (r != null) ...[
              _Nhan('Số liệu lần quét'),
              _Hop(children: [
                _Dong(ten: 'Ảnh đã phân tích', cuoi: _So('${r.photos}')),
                _Dong(
                  ten: 'Cosine cặp ngẫu nhiên',
                  phu: 'Ảnh khác nhau thường 0,03–0,28.',
                  cuoi: _So(_so(r.meanCosine)),
                ),
                _Dong(ten: 'Phân vị 95', cuoi: _So(_so(r.p95Cosine))),
                _Dong(ten: 'Cặp gần như trùng', cuoi: _So('${r.nearDuplicatePairs}')),
                _Dong(ten: 'Mối nối theo chuỗi', cuoi: _So('${r.sessionLinks}')),
                if (r.missingVisual > 0)
                  _Dong(
                    ten: 'Thiếu feature print',
                    cuoi: _So('${r.missingVisual}'),
                  ),
              ]),
              if (r.featuresLookBroken)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
                  child: Text(
                    'Cosine cặp ngẫu nhiên quá cao — đặc trưng có thể sai.',
                    style: TextStyle(fontSize: 12, height: 1.45, color: t.ink),
                  ),
                ),
            ],

            _Nhan('Về ứng dụng'),
            _Hop(children: [
              _Dong(
                ten: 'Mô hình',
                phu: 'DINOv2 Small, $dinoSize px'
                    '${service.backend == null ? '' : ' · ${service.backend}'}.',
              ),
              const _Dong(ten: 'Riêng tư', phu: 'Ảnh không rời khỏi máy.'),
              const _Dong(ten: 'Phiên bản', cuoi: _So('0.1.0')),
            ]),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  static String _so(double v) => v.toStringAsFixed(3).replaceAll('.', ',');
}

class _Nhan extends StatelessWidget {
  const _Nhan(this.chu);
  final String chu;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 22, 8, 8),
        child: Text(
          chu.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
            color: PastelScheme.of(context).mute,
          ),
        ),
      );
}

class _Hop extends StatelessWidget {
  const _Hop({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++)
            Container(
              decoration: BoxDecoration(
                border: i == 0 ? null : Border(top: BorderSide(color: t.line)),
              ),
              child: children[i],
            ),
        ],
      ),
    );
  }
}

class _Dong extends StatelessWidget {
  const _Dong({required this.ten, this.phu, this.cuoi, this.duoi});
  final String ten;
  final String? phu;
  final Widget? cuoi;

  /// Nội dung phụ nằm dưới tên, thay cho [phu] khi cần widget chứ không chỉ chữ.
  final Widget? duoi;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ten, style: TextStyle(fontSize: 15, color: t.ink)),
                if (phu != null) ...[
                  const SizedBox(height: 3),
                  Text(phu!,
                      style:
                          TextStyle(fontSize: 12, height: 1.45, color: t.mute)),
                ],
                if (duoi != null) ...[
                  const SizedBox(height: 4),
                  duoi!,
                ],
              ],
            ),
          ),
          if (cuoi != null) ...[const SizedBox(width: 12), cuoi!],
        ],
      ),
    );
  }
}

/// Đo file đệm thật trên máy, không ước lượng.
class _CoDem extends StatelessWidget {
  const _CoDem({required this.service});
  final ScanService service;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    final kieu = TextStyle(fontSize: 12, height: 1.45, color: t.mute);
    return FutureBuilder<({int tong, int vision, int soAnh})>(
      future: service.doDem(),
      builder: (context, snap) {
        final d = snap.data;
        if (d == null) return Text('Đang đo…', style: kieu);
        if (d.tong == 0) {
          return Text('Trống.', style: kieu);
        }
        final phanTram = d.tong == 0 ? 0 : (d.vision * 100 / d.tong).round();
        return Text(
          '${dungLuong(d.tong)} · ${d.soAnh} ảnh'
          '${d.vision > 0 ? ' · $phanTram% Apple Vision' : ''}',
          style: kieu,
        );
      },
    );
  }
}

class _So extends StatelessWidget {
  const _So(this.chu);
  final String chu;

  @override
  Widget build(BuildContext context) => Text(
        chu,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: PastelScheme.of(context).ink,
        ),
      );
}

class _ChonNho extends StatelessWidget {
  const _ChonNho({required this.muc, required this.dang, required this.doi});
  final List<String> muc;
  final int dang;
  final ValueChanged<int> doi;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.chip,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < muc.length; i++)
            Semantics(
              button: true,
              selected: i == dang,
              child: GestureDetector(
                onTap: () => doi(i),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                  decoration: BoxDecoration(
                    color: i == dang ? t.card : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    muc[i],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: i == dang ? t.ink : t.mute,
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
