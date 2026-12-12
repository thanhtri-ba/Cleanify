// Tiện ích dùng chung cho Thư viện và quét: định dạng dung lượng, xác nhận dọn, ô nhóm.
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../core/scanner/scan_service.dart';
import '../../core/scanner/scan_session.dart';
import '../../theme/pal.dart';
import '../shell/anh_nho.dart';
import '../shell/app_toast.dart';
import '../shell/hop_thoai.dart';
import 'chi_tiet_page.dart';

String _sp(double x, [int d = 1]) => x.toStringAsFixed(d).replaceAll('.', ',');

String dungLuong(int bytes) {
  const gb = 1024 * 1024 * 1024;
  const mb = 1024 * 1024;
  if (bytes >= gb) return '${_sp(bytes / gb)} GB';
  if (bytes >= mb) return '${_sp(bytes / mb, 0)} MB';
  return '${_sp(bytes / 1024, 0)} KB';
}

/// Thông báo ngắn ở ĐẦU màn hình.
///
/// Dùng [AppToast] chứ không dùng SnackBar: SnackBar nổi ở đáy, đúng chỗ thanh
/// dock đang nằm, nên bị dock che. AppToast cũng không cần BuildContext, nhờ
/// vậy không còn chuyện thông báo rơi mất vì màn đã bị đóng sau await.
void _nhan(String noi) => AppToast.show(noi);

/// Câu thông báo sau một lần gửi yêu cầu xóa.
///
/// Chỉ nói theo những gì hệ điều hành xác nhận: không dùng số mục đã gửi làm số
/// mục đã xóa, và không gọi dung lượng ước tính là dung lượng đã giải phóng.
///
/// [chan] là số mục bị loại khỏi lựa chọn vì đang được bảo vệ, đếm ở bước xác
/// nhận — tới lúc [ScanService.xoa] chạy thì không còn gì để nó loại nữa.
/// Tiêu đề hộp thoại kết quả, theo đúng nhánh mà hệ điều hành trả về.
String tieuDeDon(KetQuaDon kq) {
  if (kq.trungLap) return 'Đang xử lý yêu cầu trước';
  if (kq.loiGoi) return 'Không dọn được';
  if (kq.khongGui) return 'Không gửi yêu cầu xóa';
  if (kq.biHuy) return 'Đã hủy thao tác xóa';
  if (kq.motPhan) return 'Xóa chưa hết danh sách';
  return 'Đã dọn ${kq.soDaXoa} mục';
}

String thongBaoDon(KetQuaDon kq, int chan) {
  final giu = chan + kq.soGiuLai;
  final themGiu = giu > 0 ? ' Giữ lại $giu mục đang được bảo vệ.' : '';
  if (kq.trungLap) return 'Đang xử lý yêu cầu dọn trước đó.';
  if (kq.loiGoi) {
    return 'Không dọn được. Các mục vẫn còn trong danh sách, bạn có thể thử lại.';
  }
  if (kq.khongGui) {
    return giu > 0
        ? 'Không gửi yêu cầu nào: $giu mục đang được bảo vệ.'
        : 'Không có mục nào đủ điều kiện dọn.';
  }
  if (kq.biHuy) {
    return 'Chưa xóa mục nào. Các ảnh được giữ nguyên.$themGiu';
  }
  if (kq.motPhan) {
    return 'Đã xóa ${kq.soDaXoa}/${kq.yeuCau} mục. Còn ${kq.conLai} mục chưa '
        'xóa và vẫn ở trong danh sách.$themGiu';
  }
  return 'Đã dọn ${kq.soDaXoa} mục.$themGiu';
}

/// Hộp xác nhận dọn, giữ bản đầu của mỗi nhóm.
///
/// Trả về null khi KHÔNG có yêu cầu nào được gửi: người dùng quay lại kiểm tra,
/// danh sách rỗng sau khi lọc ảnh được bảo vệ, hoặc đang có một lần xóa khác
/// chạy. Khi có [KetQuaDon], chỗ gọi chỉ được loại khỏi giao diện đúng những id
/// trong [KetQuaDon.daXoa] — xem ISS-15 trong `docs/44-KNOWN-ISSUES.md`.
Future<KetQuaDon?> xacNhanDon(
  BuildContext context,
  ScanService service,
  List<AssetEntity> ds,
) async {
  // Lọc đúng bộ lọc của [ScanService.xoa], để hộp thoại hiện số thực sự sẽ gửi
  // đi chứ không phải số người dùng đã chọn.
  final gui = <String, AssetEntity>{};
  var chan = 0;
  for (final a in ds) {
    if (service.biChanXoa(a)) {
      chan++;
    } else {
      gui[a.id] = a;
    }
  }
  final canGui = gui.values.toList();
  if (canGui.isEmpty) {
    await hopThoaiTB(
      context: context,
      tieuDe: 'Không gửi yêu cầu xóa',
      than: chan > 0
          ? 'Tất cả $chan mục đang chọn đều được bảo vệ nên không mục nào đủ '
                'điều kiện dọn. Bỏ bảo vệ trước nếu bạn thực sự muốn xóa.'
          : 'Không có mục nào đủ điều kiện dọn.',
    );
    return null;
  }
  if (service.dangXoa) {
    _nhan('Đang xử lý yêu cầu dọn trước đó.');
    return null;
  }
  final bytes = canGui.fold<int>(
    0,
    (n, a) => n + (service.kichThuoc(a.id) ?? 0),
  );
  final p = Pal.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: p.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        'Dọn ${canGui.length} mục?',
        style: TextStyle(color: p.ink, fontWeight: FontWeight.w700),
      ),
      // Cuộn được: chữ hệ thống cỡ lớn làm nội dung dài hơn chiều cao hộp.
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mỗi nhóm vẫn giữ một bản. Ảnh sẽ được chuyển vào mục đã xóa của máy.',
              style: TextStyle(color: p.mute, height: 1.55),
            ),
            const SizedBox(height: 12),
            Text(
              bytes > 0
                  ? 'Dung lượng ước tính: ${dungLuong(bytes)}.'
                  : 'Chưa đọc được dung lượng của các mục này.',
              style: TextStyle(color: p.mute, height: 1.55),
            ),
            if (chan > 0) ...[
              const SizedBox(height: 8),
              Text(
                '$chan mục được giữ lại vì đang được bảo vệ.',
                style: TextStyle(color: p.mute, height: 1.55),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Máy có thể hỏi xác nhận thêm một lần nữa.',
              style: TextStyle(color: p.mute, height: 1.55, fontSize: 12),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text('Quay lại kiểm tra', style: TextStyle(color: p.mute)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            'Tiếp tục xác nhận',
            style: TextStyle(color: p.ink, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
  if (ok != true) {
    // Màn có thể đã bị đóng trong lúc hộp xác nhận còn mở. Chưa gửi yêu cầu nào
    // nên không có gì phải báo gấp: màn còn thì nói, màn mất thì thôi.
    if (context.mounted) {
      await hopThoaiTB(
        context: context,
        tieuDe: 'Đã hủy thao tác xóa',
        than:
            'Bạn đã hủy trước khi gửi yêu cầu xóa. Các ảnh được giữ nguyên '
            'trong thư viện.',
      );
    }
    return null;
  }
  final kq = await service.xoa(canGui);
  // Hộp thoại chứ không phải thông báo nhanh: đây là kết quả của một thao tác
  // xóa thật, người dùng cần đọc xong rồi mới đi tiếp.
  //
  // Nhưng tới đây thì xóa ĐÃ chạy, nên kết quả không được phép rơi mất chỉ vì
  // màn bị đóng trong lúc hệ điều hành làm việc. Màn còn thì hiện hộp thoại;
  // màn mất thì báo bằng AppToast, thứ không cần BuildContext nên vẫn tới được
  // người dùng. Im lặng ở đây là tệ nhất: ảnh đã rời thư viện mà không ai nói.
  if (context.mounted) {
    await hopThoaiTB(
      context: context,
      tieuDe: tieuDeDon(kq),
      than: thongBaoDon(kq, chan),
    );
  } else {
    _nhan(tieuDeDon(kq));
  }
  return kq;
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
