// Kiểm tra quy tắc bảo vệ và cách đọc kết quả xóa — phần logic thuần, không
// gọi hệ điều hành, nên chạy được bằng `flutter test` mà không cần thiết bị và
// không chạm vào ảnh thật.
//
// Phần còn lại của luồng xóa (gọi PhotoManager, hủy, xóa một phần) phải kiểm
// trên thiết bị với bộ ảnh thử: xem docs/29-QUALITY-AND-ACCEPTANCE.md.
import 'package:cleanify_new/core/scanner/scan_service.dart';
import 'package:cleanify_new/core/scanner/scan_session.dart';
import 'package:cleanify_new/features/nhom/nhom_chung.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_manager/photo_manager.dart';

AssetEntity _anh(String id, {bool yeuThich = false}) => AssetEntity(
  id: id,
  typeInt: 1,
  width: 100,
  height: 100,
  isFavorite: yeuThich,
);

DuplicateGroup _nhom(List<AssetEntity> ds) =>
    DuplicateGroup([for (final a in ds) DuplicateItem(a, exact: false)]);

void main() {
  group('Quy tắc bảo vệ', () {
    test('Ảnh người dùng đánh dấu bảo vệ bị chặn khỏi mọi yêu cầu xóa', () {
      final s = ScanService();
      addTearDown(s.dispose);
      final a = _anh('A');
      expect(s.biChanXoa(a), isFalse);
      s.doiBaoVe('A');
      expect(s.duocBaoVe('A'), isTrue);
      expect(s.biChanXoa(a), isTrue);
    });

    test('Ảnh yêu thích chỉ bị chặn khi đang bật bảo vệ ảnh yêu thích', () {
      final s = ScanService();
      addTearDown(s.dispose);
      final a = _anh('A', yeuThich: true);
      expect(s.baoVeYeuThich, isTrue, reason: 'mặc định phải bật');
      expect(s.biChanXoa(a), isTrue);
      s.doiBaoVeYeuThich(false);
      expect(s.biChanXoa(a), isFalse);
    });

    test('Số ảnh và bản thừa đủ điều kiện dọn không tính ảnh được bảo vệ', () {
      final s = ScanService();
      addTearDown(s.dispose);
      // Nhóm 3 ảnh: ảnh đầu là bản giữ lại, B và C là bản thừa.
      s.nhom = [
        _nhom([_anh('A'), _anh('B'), _anh('C')]),
      ];
      expect(s.anhXoaDuoc, 2);
      s.doiBaoVe('B');
      expect(s.anhXoaDuoc, 1);
      expect(s.banThuaDuocDon.map((e) => e.asset.id), [
        'C',
      ], reason: 'bản thừa được bảo vệ phải bị loại khỏi tập đủ điều kiện dọn');
      // Bảo vệ ảnh giữ lại thì không đổi gì: nó vốn không nằm trong tập.
      s.doiBaoVe('A');
      expect(s.anhXoaDuoc, 1);
    });
  });

  group('Thông báo sau khi gửi yêu cầu xóa', () {
    const bo = <String>{};

    test('Hủy ở hộp thoại hệ điều hành: không báo đã xóa', () {
      const kq = KetQuaDon(yeuCau: 3, daXoa: bo);
      expect(kq.biHuy, isTrue);
      final noi = thongBaoDon(kq, 0);
      expect(noi, contains('Chưa xóa mục nào'));
      expect(noi, isNot(contains('Đã dọn')));
    });

    test('Xóa một phần: nói rõ số đã xóa và số còn lại', () {
      const kq = KetQuaDon(yeuCau: 3, daXoa: {'B'});
      expect(kq.motPhan, isTrue);
      expect(kq.conLai, 2);
      final noi = thongBaoDon(kq, 0);
      expect(noi, contains('1/3'));
      expect(noi, contains('2 mục chưa'));
    });

    test('Lỗi gọi hệ điều hành: không báo thành công', () {
      final noi = thongBaoDon(
        KetQuaDon(yeuCau: 2, daXoa: bo, loi: StateError('lỗi')),
        0,
      );
      expect(noi, contains('Không dọn được'));
      expect(noi, isNot(contains('Đã dọn')));
    });

    test('Mọi mục đều được bảo vệ: không gửi yêu cầu nào', () {
      const kq = KetQuaDon(yeuCau: 0, daXoa: bo, giuBaoVe: 2);
      expect(kq.khongGui, isTrue);
      expect(thongBaoDon(kq, 0), contains('Không gửi yêu cầu nào'));
    });

    test('Xóa trọn danh sách: số báo là số hệ điều hành xác nhận', () {
      const kq = KetQuaDon(yeuCau: 2, daXoa: {'B', 'C'});
      expect(kq.motPhan, isFalse);
      expect(kq.biHuy, isFalse);
      expect(thongBaoDon(kq, 0), contains('Đã dọn 2 mục'));
    });

    test('Có mục bị bảo vệ thì thông báo nói rõ phần giữ lại', () {
      const kq = KetQuaDon(yeuCau: 1, daXoa: {'B'});
      final noi = thongBaoDon(kq, 2);
      expect(noi, contains('Đã dọn 1 mục'));
      expect(noi, contains('Giữ lại 2 mục'));
    });
  });
}
