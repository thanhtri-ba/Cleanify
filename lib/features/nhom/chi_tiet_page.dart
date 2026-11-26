import 'package:flutter/material.dart';

import '../../core/scanner/scan_service.dart';
import '../../core/scanner/scan_session.dart';
import '../../theme/pal.dart';
import '../shell/anh_nho.dart';
import '../shell/page_kit.dart';
import 'nhom_chung.dart';

String _sp(double x, [int d = 1]) => x.toStringAsFixed(d).replaceAll('.', ',');

String _nhanBang(double c) {
  if (c >= .99) return 'Rất giống';
  if (c >= .94) return 'Giống';
  if (c >= .90) return 'Khá giống';
  if (c >= .73) return 'Hơi giống';
  return 'Khác biệt';
}

/// Chi tiết một nhóm: ảnh lớn, dải chọn, bảng so sánh, và nút dọn.
class GroupDetailPage extends StatefulWidget {
  const GroupDetailPage({
    super.key,
    required this.service,
    required this.group,
    required this.index,
  });

  final ScanService service;
  final DuplicateGroup group;
  final int index;

  @override
  State<GroupDetailPage> createState() => _GroupDetailPageState();
}

class _GroupDetailPageState extends State<GroupDetailPage> {
  late List<DuplicateItem> _anh = List.of(widget.group.items);
  int _dang = 0;
  int _giu = 0;

  DuplicateItem get _keeper => _anh[_giu];

  double _cos(DuplicateItem it) => it.modelCosine ?? it.similarity ?? 1;

  String _bangGiong(DuplicateItem it, int i) {
    if (i == _giu) return 'ảnh giữ lại';
    if (it.exact) return 'trùng từng byte (SHA-256)';
    final c = _cos(it);
    return '${c.toStringAsFixed(3).replaceAll('.', ',')}  ·  ${_nhanBang(c)}';
  }

  String _chupSau(DuplicateItem it) {
    if (it.exact) return 'cùng lúc — bản sao';
    final a = it.asset.createDateTime, b = _keeper.asset.createDateTime;
    final giay = a.difference(b).inSeconds;
    if (giay == 0) return 'ảnh đầu nhóm';
    return '+$giay giây';
  }

  Future<void> _don() async {
    final ds = [
      for (var i = 0; i < _anh.length; i++)
        if (i != _giu) _anh[i],
    ];
    final ok = await xacNhanDon(context, widget.service, [
      for (final it in ds) it.asset,
    ]);
    if (!ok || !mounted) return;
    final daXoa = ds.map((e) => e.asset.id).toSet();
    setState(() {
      _anh = _anh.where((e) => !daXoa.contains(e.asset.id)).toList();
      _giu = 0;
      _dang = 0;
    });
    if (_anh.length < 2 && mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final s = widget.service;
    if (_anh.isEmpty) return const SizedBox.shrink();
    final dang = _anh[_dang.clamp(0, _anh.length - 1)];
    final khac = [
      for (var i = 0; i < _anh.length; i++)
        if (i != _giu) _anh[i],
    ];
    final tongMb = khac.fold<int>(
      0,
      (n, it) => n + (s.kichThuoc(it.asset.id) ?? 0),
    );
    return PaperPage(
      children: [
        ScreenTitle('Nhóm ${widget.index}', back: true),
        AspectRatio(
          aspectRatio: 1,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnhNho(dang.asset, canh: 360, banKinh: 24),
              if (_dang == _giu)
                Positioned(
                  left: 14,
                  top: 14,
                  child: Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Giữ lại',
                      style: TextStyle(
                        color: p.onAccent,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 72,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _anh.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final sel = i == _dang;
              return GestureDetector(
                onTap: () => setState(() => _dang = i),
                child: Container(
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: sel ? p.ink : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AnhNho(_anh[i].asset, canh: 72, banKinh: 14),
                        if (i != _giu)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              alignment: Alignment.center,
                              color: const Color(0x99111111),
                              child: Text(
                                _sp(_cos(_anh[i]), 2),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        PalCard(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          radius: 20,
          child: Column(
            children: [
              _Row('Độ giống với ảnh giữ lại', _bangGiong(dang, _dang), p),
              _Row('Dung lượng', _mb(s.kichThuoc(dang.asset.id)), p),
              _Row(
                'Độ phân giải',
                '${dang.asset.width} × ${dang.asset.height}',
                p,
              ),
              _Row('Chụp sau ảnh đầu', _chupSau(dang), p),
            ],
          ),
        ),
        const SizedBox(height: 20),
        PrimaryBtn(
          label: khac.isEmpty
              ? 'Không còn ảnh để xóa'
              : 'Xóa ${khac.length} ảnh còn lại · ${_sp(tongMb / (1024 * 1024), 2)} MB',
          icon: 'thung',
          onTap: khac.isEmpty ? null : _don,
        ),
        if (_dang != _giu) ...[
          const SizedBox(height: 12),
          GhostBtn(
            label: 'Giữ ảnh này thay vì ảnh đầu',
            onTap: () => setState(() => _giu = _dang),
          ),
        ],
        const SizedBox(height: 14),
        Text(
          'Ảnh giữ lại mặc định là bản có chất lượng tốt nhất trong nhóm. Bạn có thể đổi trước khi dọn.',
          style: TextStyle(fontSize: 12, height: 1.5, color: p.mute),
        ),
      ],
    );
  }

  String _mb(int? bytes) =>
      bytes == null ? '—' : '${_sp(bytes / (1024 * 1024), 2)} MB';
}

class _Row extends StatelessWidget {
  const _Row(this.ten, this.gia, this.p);

  final String ten, gia;
  final Pal p;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(ten, style: TextStyle(fontSize: 14, color: p.mute)),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              gia,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: p.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
