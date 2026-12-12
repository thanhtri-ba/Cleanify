import 'package:flutter/material.dart';

import '../../core/scanner/scan_service.dart';
import '../../core/scanner/scan_session.dart';
import '../../theme/pal.dart';
import '../shell/anh_nho.dart';
import '../shell/page_kit.dart';
import 'nhom_chung.dart';

String _sp(double x, [int d = 1]) => x.toStringAsFixed(d).replaceAll('.', ',');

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

  /// Đang gửi yêu cầu dọn: nút bị vô hiệu để nhấn nhiều lần không gửi lặp.
  bool _dangDon = false;

  DuplicateItem get _keeper => _anh[_giu];

  double _cos(DuplicateItem it) => it.modelCosine ?? it.similarity ?? 1;

  String _bangGiong(DuplicateItem it, int i) {
    if (i == _giu) return 'ảnh giữ lại';
    if (it.exact) return 'trùng từng byte (SHA-256)';
    final c = _cos(it);
    // cosineBand của lõi, không chép ngưỡng sang đây: bản chép tay còn mức
    // 0,73 trong khi mức "Vừa" của lõi đã là 0,80.
    return '${c.toStringAsFixed(3).replaceAll('.', ',')}  ·  ${cosineBand(c)}';
  }

  String _chupSau(DuplicateItem it) {
    if (it.exact) return 'cùng lúc — bản sao';
    final a = it.asset.createDateTime, b = _keeper.asset.createDateTime;
    final giay = a.difference(b).inSeconds;
    if (giay == 0) return 'ảnh đầu nhóm';
    return '+$giay giây';
  }

  Future<void> _don() async {
    if (_dangDon) return;
    final s = widget.service;
    // Ảnh được bảo vệ bị loại khỏi yêu cầu ngay tại đây; trước đây màn này gửi
    // MỌI ảnh trừ ảnh giữ lại (ISS-03).
    final ds = [
      for (var i = 0; i < _anh.length; i++)
        if (i != _giu && !s.biChanXoa(_anh[i].asset)) _anh[i],
    ];
    if (ds.isEmpty) return;
    final giuId = _anh[_giu].asset.id;
    setState(() => _dangDon = true);
    final kq = await xacNhanDon(context, s, [for (final it in ds) it.asset]);
    if (!mounted) return;
    setState(() {
      _dangDon = false;
      // CHỈ loại những ảnh hệ điều hành xác nhận đã xóa. Trước đây màn này loại
      // mọi ảnh đã yêu cầu, nên hủy hoặc xóa một phần làm ảnh còn nguyên trên
      // máy biến mất khỏi giao diện (ISS-15).
      if (kq == null || kq.daXoa.isEmpty) return;
      _anh = [
        for (final e in _anh)
          if (!kq.daXoa.contains(e.asset.id)) e,
      ];
      // Giữ nguyên lựa chọn "ảnh giữ lại" theo id, không nhảy về ảnh đầu.
      final i = _anh.indexWhere((e) => e.asset.id == giuId);
      _giu = i < 0 ? 0 : i;
      _dang = _giu;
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
    // Phần ĐỦ ĐIỀU KIỆN dọn: ảnh được bảo vệ không vào nhãn nút, không vào
    // dung lượng ước tính và không vào yêu cầu xóa.
    final donDuoc = [
      for (final it in khac)
        if (!s.biChanXoa(it.asset)) it,
    ];
    final chan = khac.length - donDuoc.length;
    final tongMb = donDuoc.fold<int>(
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
                        if (s.duocBaoVe(_anh[i].asset.id))
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              alignment: Alignment.center,
                              color: p.chip,
                              child: Text(
                                'Bảo vệ',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: p.ink,
                                ),
                              ),
                            ),
                          ),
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
          label: _dangDon
              ? 'Đang dọn…'
              : donDuoc.isEmpty
              ? 'Không còn ảnh đủ điều kiện xóa'
              : 'Xóa ${donDuoc.length} ảnh còn lại · ${_sp(tongMb / (1024 * 1024), 2)} MB',
          icon: 'thung',
          onTap: _dangDon || donDuoc.isEmpty ? null : _don,
        ),
        if (chan > 0) ...[
          const SizedBox(height: 10),
          Text(
            '$chan ảnh trong nhóm đang được bảo vệ nên không bị xóa.',
            style: TextStyle(fontSize: 12, height: 1.5, color: p.mute),
          ),
        ],
        if (_dang != _giu) ...[
          const SizedBox(height: 12),
          GhostBtn(
            label: 'Giữ ảnh này thay vì ảnh đầu',
            onTap: () => setState(() => _giu = _dang),
          ),
        ],
        const SizedBox(height: 12),
        GhostBtn(
          // doiBaoVe gọi notifyListeners, nhưng màn này không bọc
          // ListenableBuilder nên phải setState để vẽ lại nhãn.
          label: s.duocBaoVe(dang.asset.id)
              ? 'Bỏ bảo vệ ảnh này'
              : 'Bảo vệ ảnh này',
          onTap: () => setState(() => s.doiBaoVe(dang.asset.id)),
        ),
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
