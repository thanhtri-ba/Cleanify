import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../core/scanner/scan_service.dart';
import '../../core/scanner/scan_session.dart';
import '../../theme/pal.dart';
import '../shell/anh_nho.dart';
import '../shell/page_kit.dart';
import 'chi_tiet_page.dart';

String _sp(double x, [int d = 1]) => x.toStringAsFixed(d).replaceAll('.', ',');

/// Dung lượng kiểu bản HTML: 1,2 GB / 340 MB / 12 KB.
String dungLuong(int bytes) {
  const gb = 1024 * 1024 * 1024;
  const mb = 1024 * 1024;
  if (bytes >= gb) return '${_sp(bytes / gb)} GB';
  if (bytes >= mb) return '${_sp(bytes / mb, 0)} MB';
  return '${_sp(bytes / 1024, 0)} KB';
}

/// Hộp xác nhận dọn, giữ bản đầu của mỗi nhóm.
Future<bool> xacNhanDon(
  BuildContext context,
  ScanService service,
  List<AssetEntity> ds,
) async {
  if (ds.isEmpty) return false;
  final p = Pal.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: p.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        'Dọn ${ds.length} ảnh?',
        style: TextStyle(color: p.ink, fontWeight: FontWeight.w700),
      ),
      content: Text(
        'Mỗi nhóm vẫn giữ một bản. Ảnh sẽ được chuyển vào mục đã xóa của máy.',
        style: TextStyle(color: p.mute, height: 1.55),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text('Xem lại', style: TextStyle(color: p.mute)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            'Xác nhận dọn',
            style: TextStyle(color: p.ink, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
  if (ok != true) return false;
  final xoa = await service.xoa(ds);
  if (context.mounted) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text('Đã dọn $xoa ảnh.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  return true;
}

/// Ảnh nhỏ của một nhóm, kèm số đếm khi còn ảnh ẩn sau.
class GroupTile extends StatelessWidget {
  const GroupTile({
    super.key,
    required this.group,
    required this.index,
    required this.service,
  });

  final DuplicateGroup group;
  final int index;
  final ScanService service;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final items = group.items;
    final hien = items.length > 4 ? 4 : items.length;
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              GroupDetailPage(service: service, group: group, index: index),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.line),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  'Nhóm $index · ${items.length} ảnh',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
                const Spacer(),
                Text(
                  group.allExact ? 'trùng từng byte' : 'gần giống',
                  style: TextStyle(fontSize: 12, color: p.mute),
                ),
                const SizedBox(width: 6),
                Ico('toi', size: 18, color: p.mute, weight: 2),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var j = 0; j < hien; j++) ...[
                  if (j > 0) const SizedBox(width: 6),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AnhNho(items[j].asset, canh: 90, banKinh: 12),
                          if (j == hien - 1 && items.length > hien)
                            Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0x80111111),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '+${items.length - hien + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Danh sách nhóm: thống kê, lọc, độ giống, và nút dọn các nhóm đang hiện.
class NhomPage extends StatefulWidget {
  const NhomPage({super.key, required this.service});

  final ScanService service;

  @override
  State<NhomPage> createState() => _NhomPageState();
}

class _NhomPageState extends State<NhomPage> {
  int _loc = 0; // 0 tất cả, 1 trùng tuyệt đối, 2 gần giống
  double? _nguongTam;

  List<DuplicateGroup> _hienThi(ScanService s) {
    return [
      for (final g in s.nhom)
        if (_loc == 0 ||
            (_loc == 1 && g.allExact) ||
            (_loc == 2 && !g.allExact))
          g,
    ];
  }

  String _moTa(double v) {
    if (v >= .90) return 'Mức Chặt: chỉ gom những ảnh rất giống nhau.';
    if (v >= .73) return 'Mức Vừa: cân bằng số nhóm và độ giống.';
    return 'Mức Rộng: tìm thêm ảnh gần giống để bạn xem lại.';
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final s = widget.service;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final ds = _hienThi(s);
        final xoaDs = <AssetEntity>[
          for (final g in ds)
            for (final it in g.items.skip(1)) it.asset,
        ];
        final bytes = s.byteXoaDuoc;
        final nguong = _nguongTam ?? s.nguong;
        return PaperPage(
          children: [
            const ScreenTitle('Nhóm ảnh', back: true),
            PalCard(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 18),
              radius: 22,
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    _Cell(value: '${s.nhom.length}', label: 'nhóm', p: p),
                    VerticalDivider(width: 1, thickness: 1, color: p.line),
                    _Cell(value: '${s.anhXoaDuoc}', label: 'ảnh', p: p),
                    VerticalDivider(width: 1, thickness: 1, color: p.line),
                    _Cell(value: dungLuong(bytes), label: 'dọn được', p: p),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Segment(
              labels: const ['Tất cả', 'Trùng tuyệt đối', 'Gần giống'],
              selected: _loc,
              onChanged: (i) => setState(() => _loc = i),
            ),
            const SizedBox(height: 12),
            PalCard(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              radius: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Độ giống tối thiểu',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: p.ink,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: p.chip,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _sp(nguong, 2),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      activeTrackColor: p.ink,
                      thumbColor: p.ink,
                      inactiveTrackColor: p.track,
                      overlayColor: p.ink.withValues(alpha: .08),
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 9,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 18,
                      ),
                    ),
                    child: Slider(
                      min: .6,
                      max: .99,
                      value: nguong.clamp(.6, .99),
                      onChanged: (v) => setState(() => _nguongTam = v),
                      onChangeEnd: (v) async {
                        await s.datNguong(v);
                        if (mounted) setState(() => _nguongTam = null);
                      },
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        'Rộng',
                        style: TextStyle(fontSize: 11, color: p.mute),
                      ),
                      const Spacer(),
                      Text(
                        'Chặt',
                        style: TextStyle(fontSize: 11, color: p.mute),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _moTa(nguong),
                    style: TextStyle(fontSize: 12, height: 1.45, color: p.mute),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Text(
                  'Các nhóm',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
                const Spacer(),
                Text(
                  '${ds.length} nhóm',
                  style: TextStyle(fontSize: 12, color: p.mute),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (ds.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Text(
                  s.nhom.isEmpty
                      ? 'Chưa có kết quả. Quét ảnh ở trang chủ để xem nhóm.'
                      : 'Không có nhóm phù hợp. Hãy thử mức khác.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: p.mute, height: 1.6),
                ),
              ),
            for (var i = 0; i < ds.length; i++)
              GroupTile(
                group: ds[i],
                index: s.nhom.indexOf(ds[i]) + 1,
                service: s,
              ),
            if (xoaDs.isNotEmpty) ...[
              const SizedBox(height: 14),
              PrimaryBtn(
                label: 'Xóa ${xoaDs.length} ảnh · ${dungLuong(bytes)}',
                icon: 'thung',
                onTap: () => xacNhanDon(context, s, xoaDs),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.value, required this.label, required this.p});

  final String value, label;
  final Pal p;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: p.ink,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 12, color: p.mute)),
        ],
      ),
    );
  }
}
