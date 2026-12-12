import 'package:flutter/material.dart';

import '../../core/scanner/scan_service.dart';
import '../../theme/app_icons.dart';
import '../../theme/pal.dart';
import 'app_toast.dart';
import 'page_kit.dart';

/// Thẻ "Chưa có quyền truy cập".
///
/// Thiếu quyền KHÔNG phải lỗi kỹ thuật, nên không hiện như một dòng chữ lỗi:
/// người dùng cần biết app cần quyền để làm gì và bấm vào đâu để cấp. Có hai
/// đường vì chúng khác nhau: hộp thoại hệ thống chỉ hỏi được một lần trên iOS,
/// sau đó chỉ còn đường đi qua Cài đặt.
class TheQuyen extends StatelessWidget {
  const TheQuyen({
    super.key,
    required this.noi,
    required this.service,
    this.onDeSau,
    this.sauKhiCap,
    this.gon = false,
  });

  /// Nói rõ màn này cần quyền để làm gì. Câu chung "cần quyền đọc ảnh" không
  /// cho người dùng biết họ đang đánh đổi cái gì.
  final String noi;

  final ScanService service;

  /// "Để sau" — thường là đóng màn. Null thì không hiện nút đó.
  final VoidCallback? onDeSau;

  /// Gọi sau khi người dùng vừa cấp quyền, để màn tự nạp lại dữ liệu.
  final VoidCallback? sauKhiCap;

  /// Bản gọn: chỉ một dòng chữ và hai nút, không có thẻ và tiêu đề. Dùng khi
  /// chỗ đặt đã nằm trong một thẻ khác (trang chủ), để không lồng thẻ vào thẻ.
  final bool gon;

  Future<void> _cap() async {
    final kq = await service.xinQuyen();
    // PHẢI nói ra cả ba nhánh. Từ lần từ chối thứ hai, hệ thống không hiện hộp
    // thoại nữa mà trả về ngay, nên im lặng thì bấm "Cấp quyền" trông y như
    // app bị treo.
    if (kq == TrangThaiQuyen.daCap) {
      AppToast.show('Đã cấp quyền đọc ảnh.', icon: AppIcons.checkCircleOutline);
      sauKhiCap?.call();
    } else if (kq == TrangThaiQuyen.hanChe) {
      AppToast.show(
        'Bạn đã cho phép một phần thư viện. Cleanify chỉ xử lý những ảnh đó.',
        icon: AppIcons.shieldOutlined,
      );
      sauKhiCap?.call();
    } else if (kq == TrangThaiQuyen.chuaCap) {
      AppToast.show(
        'Chưa được cấp quyền. Hãy bật trong Cài đặt rồi quay lại app.',
        warn: true,
      );
    } else {
      AppToast.show('Chưa đọc được trạng thái quyền.', warn: true);
    }
  }

  /// Mở trang của app trong Cài đặt hệ thống, và nói ra khi không mở được.
  Future<void> _moCaiDat() async {
    if (await service.moCaiDatQuyen()) return;
    AppToast.show(
      'Không mở được Cài đặt. Hãy vào Cài đặt > Cleanify > Ảnh.',
      warn: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    // Chưa hỏi lần nào thì hệ thống SẼ hiện hộp thoại, nên đường đúng là hỏi.
    // Đã từ chối thì trên iOS hệ thống không hỏi lại nữa, nên đường đúng là
    // Cài đặt — và lúc đó trang cài đặt của app mới có mục "Ảnh" để bật.
    final chuaHoi = service.trangThaiQuyen == TrangThaiQuyen.chuaHoi;
    final noiDay = chuaHoi
        ? '$noi Bấm "Cấp quyền" để hệ thống hỏi bạn.'
        : '$noi Bạn đã từ chối trước đó, nên hãy bật lại trong Cài đặt.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (gon)
          Text(
            noiDay,
            style: TextStyle(fontSize: 13, height: 1.55, color: p.mute),
          )
        else
          PalCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chưa có quyền truy cập',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  noiDay,
                  style: TextStyle(fontSize: 13, height: 1.6, color: p.mute),
                ),
              ],
            ),
          ),
        SizedBox(height: gon ? 10 : 14),
        if (chuaHoi)
          // Không mời sang Cài đặt lúc này: app chưa từng hỏi nên iOS chưa tạo
          // mục "Ảnh" ở trang đó, bấm sang sẽ không có gì để bật.
          PrimaryBtn(label: 'Cấp quyền', onTap: _cap)
        else ...[
          PrimaryBtn(label: 'Mở Cài đặt', icon: 'locKe', onTap: _moCaiDat),
          const SizedBox(height: 10),
          // Android vẫn hỏi lại được sau lần từ chối đầu, nên vẫn giữ đường này.
          GhostBtn(label: 'Thử cấp quyền lại', onTap: _cap),
        ],
        if (onDeSau != null) ...[
          const SizedBox(height: 10),
          GhostBtn(label: 'Để sau', onTap: onDeSau!),
        ],
      ],
    );
  }
}

/// Ghi chú "Quyền truy cập giới hạn".
///
/// Nói rõ phạm vi thay vì để người dùng tưởng app đã xem hết thư viện rồi kết
/// luận là không có ảnh trùng. Nút quản lý phạm vi chỉ mở được trên iOS và
/// Android 14+; không mở được thì chỉ đường sang Cài đặt hệ thống.
class GhiChuHanChe extends StatelessWidget {
  const GhiChuHanChe({
    super.key,
    required this.service,
    this.sauKhiDoi,
    this.gon = false,
  });

  final ScanService service;

  /// Gọi sau khi người dùng vừa sửa phạm vi, để màn nạp lại dữ liệu.
  final VoidCallback? sauKhiDoi;

  /// Bản gọn, xem [TheQuyen.gon].
  final bool gon;

  Future<void> _quanLy() async {
    final moDuoc = await service.chonThemAnh();
    // Không mở được bảng chọn thì PHẢI nói ra rồi chỉ tiếp sang Cài đặt —
    // trước đây lỗi này rơi vào khoảng không nên bấm nút thấy im ru.
    if (!moDuoc) {
      AppToast.show(
        'Máy không mở được bảng chọn ảnh. Hãy sửa quyền trong Cài đặt.',
        warn: true,
      );
      if (!await service.moCaiDatQuyen()) {
        AppToast.show(
          'Không mở được Cài đặt. Hãy vào Cài đặt > Cleanify > Ảnh.',
          warn: true,
        );
      }
      return;
    }
    AppToast.show(
      'Đã cập nhật danh sách ảnh được phép truy cập.',
      icon: AppIcons.checkCircleOutline,
    );
    sauKhiDoi?.call();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (gon)
          Text(
            'Cleanify chỉ có thể xử lý những ảnh bạn đã cho phép truy cập.',
            style: TextStyle(fontSize: 12, height: 1.55, color: p.mute),
          )
        else
          PalCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quyền truy cập giới hạn',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Cleanify chỉ có thể xử lý những ảnh bạn đã cho phép truy '
                  'cập, nên kết quả không nói gì về phần thư viện còn lại.',
                  style: TextStyle(fontSize: 12, height: 1.55, color: p.mute),
                ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        GhostBtn(label: 'Quản lý ảnh được chọn', height: 48, onTap: _quanLy),
      ],
    );
  }
}
