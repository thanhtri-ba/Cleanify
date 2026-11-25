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
          subtitle: 'Cleanify theo cách của bạn.',
          showBack: false,
          children: [
            GlassCard(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: t.limeBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.shield_outlined, color: t.limeText),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kỷ niệm của bạn, riêng tư.',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: t.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ảnh được xử lý ngay trên thiết bị.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: t.mute,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _Nhan('Giao diện'),
            _Hop(
              children: [
                _Dong(
                  ten: 'Chế độ màu',
                  cuoiXuongDong: true,
                  cuoi: _ChonNho(
                    giaiRong: true,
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
              ],
            ),

            _Nhan('Mức gom nhóm'),
            _Hop(
              children: [
                _Dong(
                  ten: 'Độ giống tối thiểu',
                  cuoiXuongDong: true,
                  phu: moTaNguong(service.nguong),
                  // Lấy thẳng từ SimilarLevel: ba mức ở đây và ở trang Nhóm ảnh
                  // là cùng một bộ số, không thể lệch nhau.
                  cuoi: _ChonNho(
                    giaiRong: true,
                    muc: [for (final m in mucGom) m.label],
                    dang: mucGom.indexOf(mucTu(service.nguong)),
                    doi: (i) => service.datNguong(mucGom[i].cosine),
                  ),
                ),
              ],
            ),
            _Nhan('Bảo vệ'),
            _Hop(
              children: [
                _Dong(
                  ten: 'Không xóa ảnh yêu thích',
                  phu: 'Ảnh đánh dấu tim luôn được giữ.',
                  cuoi: Switch(
                    value: service.baoVeYeuThich,
                    onChanged: service.doiBaoVeYeuThich,
                  ),
                ),
              ],
            ),

            _Nhan('Nâng cao'),
            _Hop(
              children: [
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
                  ten: 'Xuất dữ liệu để đo',
                  phu: 'dump.json cho tool/eval_grouping.dart.',
                  cuoi: TextButton(
                    onPressed: () async {
                      final nav = ScaffoldMessenger.of(context);
                      try {
                        final duong = await service.xuatDump();
                        nav.showSnackBar(
                          SnackBar(
                            content: Text(duong),
                            duration: const Duration(seconds: 10),
                          ),
                        );
                      } catch (e) {
                        nav.showSnackBar(
                          SnackBar(
                            content: Text(
                              e.toString().replaceFirst('Bad state: ', ''),
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text('Xuất'),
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
              ],
            ),

            if (r != null) ...[
              _Nhan('Số liệu lần quét'),
              _Hop(
                children: [
                  _Dong(ten: 'Ảnh đã phân tích', cuoi: _So('${r.photos}')),
                  _Dong(
                    ten: 'Cosine cặp ngẫu nhiên',
                    phu: 'Ảnh khác nhau thường 0,03–0,28.',
                    cuoi: _So(_so(r.meanCosine)),
                  ),
                  _Dong(ten: 'Phân vị 95', cuoi: _So(_so(r.p95Cosine))),
                  _Dong(
                    ten: 'Cặp gần như trùng',
                    cuoi: _So('${r.nearDuplicatePairs}'),
                  ),
                  _Dong(
                    ten: 'Mối nối theo chuỗi',
                    cuoi: _So('${r.sessionLinks}'),
                  ),
                  if (r.missingVisual > 0)
                    _Dong(
                      ten: 'Thiếu feature print',
                      cuoi: _So('${r.missingVisual}'),
                    ),
                ],
              ),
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
            _Hop(
              children: [
                _Dong(
                  ten: 'Mô hình',
                  phu:
                      'DINOv2 Small, $dinoSize px'
                      '${service.backend == null ? '' : ' · ${service.backend}'}.',
                ),
                const _Dong(ten: 'Riêng tư', phu: 'Ảnh không rời khỏi máy.'),
                const _Dong(ten: 'Phiên bản', cuoi: _So('0.1.0')),
              ],
            ),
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
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: t.line),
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
  const _Dong({
    required this.ten,
    this.phu,
    this.cuoi,
    this.duoi,
    this.cuoiXuongDong = false,
  });
  final String ten;
  final String? phu;
  final Widget? cuoi;

  /// Đặt [cuoi] xuống một dòng riêng, canh phải, thay vì nằm cạnh tên.
  ///
  /// Dành cho widget rộng như thanh ba lựa chọn: nhét cạnh tên thì hoặc chữ
  /// bị ép còn một ký tự mỗi dòng, hoặc thanh chọn bị thu nhỏ tới mức không
  /// đọc được — nhất là khi máy để cỡ chữ lớn. Xuống dòng thì cả hai giữ
  /// nguyên cỡ thật.
  final bool cuoiXuongDong;

  /// Nội dung phụ nằm dưới tên, thay cho [phu] khi cần widget chứ không chỉ chữ.
  final Widget? duoi;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: cuoiXuongDong ? _chongLen(t) : _namCanh(t),
    );
  }

  /// Tên và phần mô tả ở trên, [cuoi] ở dòng dưới canh phải.
  Widget _chongLen(PastelScheme t) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _khoiChu(t),
      if (cuoi != null) ...[const SizedBox(height: 12), cuoi!],
    ],
  );

  Widget _khoiChu(PastelScheme t) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(ten, style: TextStyle(fontSize: 15, color: t.ink)),
      if (phu != null) ...[
        const SizedBox(height: 3),
        Text(phu!, style: TextStyle(fontSize: 12, height: 1.45, color: t.mute)),
      ],
      if (duoi != null) ...[const SizedBox(height: 4), duoi!],
    ],
  );

  /// [cuoi] giữ bề ngang tự nhiên, cột chữ lấy trọn phần còn lại.
  ///
  /// ĐỪNG chia theo tỉ lệ ở đây. Đã thử `Flexible(flex: 5)` cho cột chữ ngày
  /// 21/11/2026: nó chặn chữ ở 55% bề ngang kể cả khi nút bên phải chỉ cần
  /// 15%, nên "Bộ nhớ đệm đặc trưng" gãy làm hai dòng còn dòng mô tả thì rơi
  /// vụn từng mẩu.
  ///
  /// Nhánh này an toàn vì mọi widget RỘNG đều đã đi đường [cuoiXuongDong];
  /// còn lại chỉ là nút chữ ngắn và công tắc. Thêm widget rộng vào đây là
  /// gặp lại đúng lỗi chữ rơi dọc từng ký tự.
  Widget _namCanh(PastelScheme t) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(child: _khoiChu(t)),
      if (cuoi != null) ...[const SizedBox(width: 12), cuoi!],
    ],
  );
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
  const _ChonNho({
    required this.muc,
    required this.dang,
    required this.doi,
    this.giaiRong = false,
  });
  final List<String> muc;
  final int dang;
  final ValueChanged<int> doi;

  /// Chia đều các lựa chọn trên trọn bề ngang, thay vì co lại vừa chữ.
  ///
  /// Dùng khi thanh chọn nằm trên một dòng riêng của [_Dong]: lúc đó nó không
  /// phải tranh chỗ với tên nữa, nên cứ lấy hết chỗ cho vùng bấm rộng và chữ
  /// giữ nguyên cỡ 13 — giống hệt thẻ "Độ giống tối thiểu" ở trang Nhóm ảnh.
  final bool giaiRong;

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
        mainAxisSize: giaiRong ? MainAxisSize.max : MainAxisSize.min,
        children: [for (var i = 0; i < muc.length; i++) _o(t, i)],
      ),
    );
  }

  /// Một lựa chọn. Khi [giaiRong] thì bọc [Expanded] để ba ô chia đều nhau.
  Widget _o(PastelScheme t, int i) {
    final o = Semantics(
      button: true,
      selected: i == dang,
      child: GestureDetector(
        onTap: () => doi(i),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            color: i == dang ? t.card : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            muc[i],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: i == dang ? t.ink : t.mute,
            ),
          ),
        ),
      ),
    );
    return giaiRong ? Expanded(child: o) : o;
  }
}
