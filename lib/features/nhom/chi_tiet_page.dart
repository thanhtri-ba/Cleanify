import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../core/platform/device_text.dart';
import '../../core/scanner/scan_service.dart';
import '../../core/scanner/scan_session.dart';
import '../../theme/app_icon.dart';
import '../../theme/app_icons.dart';
import '../../theme/pastel_scheme.dart';
import '../shell/anh_nho.dart';
import 'nhom_page.dart' show dungLuong;

/// Một nhóm, xem kỹ từng ảnh rồi quyết định giữ ảnh nào.
///
/// Trang toàn màn hình: đẩy với `RouteSettings(name: 'nodock')` để dock tự ẩn.
class ChiTietPage extends StatefulWidget {
  const ChiTietPage({
    super.key,
    required this.service,
    required this.nhom,
    required this.thuTu,
  });

  final ScanService service;
  final DuplicateGroup nhom;
  final int thuTu;

  @override
  State<ChiTietPage> createState() => _ChiTietPageState();
}

class _ChiTietPageState extends State<ChiTietPage> {
  int _chon = 0;

  /// Ảnh được giữ lại. Mặc định là ảnh đại diện (nhiều điểm ảnh nhất, cũ nhất).
  int _giu = 0;

  List<DuplicateItem> get _anh => widget.nhom.items;

  Future<void> _xoaConLai() async {
    final ds = <AssetEntity>[
      for (var i = 0; i < _anh.length; i++)
        if (i != _giu) _anh[i].asset,
    ];
    if (ds.isEmpty) return;
    final dong = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Xóa ${ds.length} ảnh?'),
        content: Text('Giữ lại ảnh bạn đã chọn. ${deleteNote('ảnh')}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Thôi'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (dong != true || !mounted) return;
    final n = await widget.service.xoa(ds);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(n == 0 ? 'Không xóa được ảnh nào.' : 'Đã xóa $n ảnh.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    if (_chon >= _anh.length) _chon = 0;
    if (_giu >= _anh.length) _giu = 0;
    final e = _anh[_chon];
    final co = widget.service.kichThuoc(e.asset.id);

    var byteXoa = 0;
    for (var i = 0; i < _anh.length; i++) {
      if (i == _giu) continue;
      byteXoa += widget.service.kichThuoc(_anh[i].asset.id) ?? 0;
    }

    return Scaffold(
      backgroundColor: t.page,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: 'Quay lại',
                    child: InkWell(
                      onTap: () => Navigator.of(context).maybePop(),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: t.card,
                          shape: BoxShape.circle,
                          border: Border.all(color: t.line),
                        ),
                        child: Center(
                          child: AppIcon(
                            AppIcons.chevronLeftRounded,
                            size: 20,
                            color: t.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Nhóm ${widget.thuTu}',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                        color: t.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: t.limeBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.compare_outlined, color: t.limeText),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'So sánh ảnh và chọn bản bạn muốn giữ lại.',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: t.limeText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  LayoutBuilder(
                    builder: (context, box) => Stack(
                      children: [
                        AnhNho(e.asset, canh: box.maxWidth, banKinh: 24),
                        if (_chon == _giu)
                          Positioned(
                            left: 14,
                            top: 14,
                            child: Container(
                              height: 30,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: t.accent,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Center(
                                child: Text(
                                  'Giữ lại',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: t.onAccent,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 76,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _anh.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final cos = _anh[i].modelCosine;
                        return Semantics(
                          button: true,
                          selected: i == _chon,
                          label: 'Ảnh ${i + 1}',
                          child: GestureDetector(
                            onTap: () => setState(() => _chon = i),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: i == _chon
                                      ? t.accent
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  AnhNho(_anh[i].asset, canh: 68, banKinh: 12),
                                  if (i != _giu && cos != null)
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 2,
                                        ),
                                        color: const Color(0x99111111),
                                        child: Text(
                                          cos
                                              .toStringAsFixed(2)
                                              .replaceAll('.', ','),
                                          textAlign: TextAlign.center,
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
                  _Bang(
                    dong: [
                      (
                        'Độ giống với ảnh giữ lại',
                        _chon == _giu
                            ? 'ảnh đang giữ'
                            : e.exact
                            ? 'trùng từng byte (SHA-256)'
                            : e.modelCosine == null
                            ? '—'
                            : '${e.modelCosine!.toStringAsFixed(3).replaceAll('.', ',')}'
                                  '  ·  ${cosineBand(e.modelCosine!)}',
                      ),
                      ('Dung lượng', co == null ? '—' : dungLuong(co)),
                      ('Độ phân giải', '${e.asset.width} × ${e.asset.height}'),
                      ('Chụp lúc', _gio(e.asset.createDateTime)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _xoaConLai,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(58),
                      shape: const StadiumBorder(),
                      backgroundColor: t.accent,
                      foregroundColor: t.onAccent,
                    ),
                    child: Text(
                      'Xóa ${_anh.length - 1} ảnh còn lại'
                      '${byteXoa > 0 ? ' · ${dungLuong(byteXoa)}' : ''}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (_chon != _giu) ...[
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => setState(() => _giu = _chon),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: const StadiumBorder(),
                        foregroundColor: t.ink,
                        side: BorderSide(color: t.track),
                      ),
                      child: const Text(
                        'Giữ ảnh này thay vì ảnh đang giữ',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    'Mặc định giữ ảnh nhiều điểm ảnh nhất, cũ nhất trong nhóm.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, height: 1.45, color: t.mute),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _gio(DateTime t) =>
      '${t.day}/${t.month}/${t.year}, '
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}'
      ':${t.second.toString().padLeft(2, '0')}';
}

class _Bang extends StatelessWidget {
  const _Bang({required this.dong});
  final List<(String, String)> dong;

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
          for (var i = 0; i < dong.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                border: i == 0 ? null : Border(top: BorderSide(color: t.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      dong[i].$1,
                      style: TextStyle(fontSize: 14, color: t.mute),
                    ),
                  ),
                  Text(
                    dong[i].$2,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: t.ink,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
