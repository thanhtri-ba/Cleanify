// Tiện ích dùng chung cho Thư viện và quét: định dạng dung lượng, xác nhận dọn, ô nhóm.
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../core/scanner/scan_service.dart';
import '../../core/scanner/scan_session.dart';
import '../../theme/pal.dart';
import '../shell/anh_nho.dart';
import 'chi_tiet_page.dart';

String _sp(double x, [int d = 1]) => x.toStringAsFixed(d).replaceAll('.', ',');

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
