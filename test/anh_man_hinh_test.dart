// Nhận diện ảnh chụp màn hình — nhánh DỰ PHÒNG, chạy được trên máy phát triển.
//
// `coPhaiAnhManHinh` trả rỗng ngay khi không phải Android (và cả trên Android
// khi host chưa có handler hoặc kênh lỗi), nên trong `flutter test` chạy ở máy
// tính, `locAnhManHinh` luôn rơi về `isScreenshotAsset`. Đây chính là nhánh cần
// chắc chắn: nó là thứ duy nhất đỡ khi kênh native không trả gì.
//
// Nhánh cờ từ MediaStore của Android phải kiểm trên thiết bị, test này KHÔNG
// bao phủ nó.
import 'package:cleanify_new/core/media/media_store.dart';
import 'package:cleanify_new/core/scanner/scan_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_manager/photo_manager.dart';

AssetEntity _anh(String id, {int subtype = 0, String? duongDan}) => AssetEntity(
  id: id,
  typeInt: 1,
  width: 1170,
  height: 2532,
  subtype: subtype,
  relativePath: duongDan,
);

void main() {
  group('Nhận diện ảnh màn hình (nhánh dự phòng)', () {
    test('Bit subtype 4 của PhotoKit là ảnh màn hình', () {
      expect(isScreenshotAsset(_anh('A', subtype: 4)), isTrue);
      expect(isScreenshotAsset(_anh('B')), isFalse);
    });

    test(
      'Đường dẫn chứa Screenshots cũng tính, không phân biệt hoa thường',
      () {
        expect(
          isScreenshotAsset(_anh('A', duongDan: 'Pictures/Screenshots/')),
          isTrue,
        );
        expect(isScreenshotAsset(_anh('B', duongDan: 'DCIM/Camera/')), isFalse);
      },
    );

    test('locAnhManHinh chỉ giữ lại ảnh màn hình, giữ nguyên thứ tự', () async {
      final vao = [
        _anh('camera1', duongDan: 'DCIM/Camera/'),
        _anh('chup1', subtype: 4),
        _anh('camera2'),
        _anh('chup2', duongDan: 'Pictures/Screenshots/'),
      ];
      final ra = await locAnhManHinh(vao);
      expect(ra.map((a) => a.id), ['chup1', 'chup2']);
    });

    test('Danh sách rỗng trả về rỗng, không gọi gì thêm', () async {
      expect(await locAnhManHinh(const []), isEmpty);
    });
  });
}
