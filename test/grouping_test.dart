import 'dart:math' as math;
import 'dart:typed_data';
import 'package:cleanify_new/core/grouping.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ảnh thử dựng từ một góc: cosine giữa hai ảnh bằng cos của hiệu hai góc.
PhotoFeatures photo(
  String id,
  double degrees, {
  bool screenshot = false,
  int seconds = 0,
  String? hash,
  List<int> bits = const [],
  List<double> visual = const [0, 0],
}) {
  final radians = degrees * math.pi / 180;
  return PhotoFeatures(
    id: id,
    embedding: Float32List.fromList([math.cos(radians), math.sin(radians)]),
    visual: Float32List.fromList(visual),
    taken: DateTime(2026).add(Duration(seconds: seconds)),
    screenshot: screenshot,
    perceptualHash: bits,
    contentHash: hash,
  );
}

void main() {
  test('nối cả một loạt chụp dù hai đầu loạt khác nhau', () {
    // 0 và 50 độ chỉ giống nhau 0,64, dưới ngưỡng cặp, nhưng chuỗi thời gian
    // đi qua ảnh ở giữa nên cả ba vẫn vào một nhóm.
    final groups = groupPhotos([
      photo('a', 0),
      photo('b', 25, seconds: 2),
      photo('c', 50, seconds: 4),
    ]);
    expect(groups, [
      [0, 1, 2],
    ]);
  });

  test('phanh trung bình chặn chuỗi chạy lan', () {
    // 0-40 và 40-80 độ đều vượt ngưỡng cặp, nhưng trung bình của nhóm {a,b}
    // với c chỉ 0,47 nên không nhập.
    final groups = groupPhotos([
      photo('a', 0),
      photo('b', 40, seconds: 2),
      photo('c', 80, seconds: 4),
    ]);
    expect(groups, [
      [0, 1],
    ]);
  });

  test('ảnh gần như trùng vẫn gom dù cách nhau một giờ', () {
    final groups = groupPhotos([photo('a', 0), photo('b', 0, seconds: 3600)]);
    expect(groups, [
      [0, 1],
    ]);
  });

  test('ảnh chỉ hơi giống và cách xa thời gian thì không gom', () {
    final groups = groupPhotos([photo('a', 0), photo('b', 25, seconds: 3600)]);
    expect(groups, isEmpty);
  });

  test('ảnh màn hình chụp liền nhau vào cùng nhóm dù nội dung khác nhau', () {
    // Hai ảnh màn hình cách nhau 5 giây: cùng một việc. 50 độ cho cosine 0,64
    // — DƯỚI ngưỡng chuỗi của ảnh camera (0,65) nên chỉ luật thời gian của ảnh
    // màn hình mới gom được cặp này, mà vẫn trên sàn nội dung 0,50.
    expect(
      groupPhotos([
        photo('a', 0, screenshot: true),
        photo('b', 50, screenshot: true, seconds: 5),
      ]),
      [
        [0, 1],
      ],
    );
    // Cách nhau 1 tiếng thì phải giống nhau mới gom.
    expect(
      groupPhotos([
        photo('a', 0, screenshot: true),
        photo('b', 40, screenshot: true, seconds: 3600),
      ]),
      isEmpty,
    );
    expect(
      groupPhotos([
        photo('a', 0, screenshot: true),
        photo('b', 0, screenshot: true, seconds: 86400),
      ]),
      [
        [0, 1],
      ],
    );
  });

  test('ảnh màn hình chụp liền nhau nhưng nội dung khác hẳn thì không gom', () {
    // Sàn nội dung của luật thời gian — GroupingConfig.screenshotSessionCosine.
    // Chụp màn hình liên tục khi thử app tạo ra một chuỗi dài, mà nối chuỗi có
    // tính bắc cầu và nhóm ảnh màn hình không bị _prune cắt, nên không có sàn
    // thì cả chuỗi kéo vào một nhóm: người dùng báo thấy ảnh giống 25% nằm
    // chung nhóm (19/11/2026).
    //
    // 90 độ cho cosine 0, dưới sàn 0,50, dù chỉ cách nhau 5 giây.
    expect(
      groupPhotos([
        photo('a', 0, screenshot: true),
        photo('b', 90, screenshot: true, seconds: 5),
      ]),
      isEmpty,
    );
  });

  test('ảnh màn hình so bằng dấu vân tay điểm ảnh, không so cosine', () {
    final same = List.filled(32, 0);
    final other = [...List.filled(8, 255), ...List.filled(24, 0)];
    // Giống hệt về điểm ảnh nhưng cosine thấp: vẫn gom.
    expect(
      groupPhotos([
        photo('a', 0, screenshot: true, bits: same),
        photo('b', 90, screenshot: true, seconds: 3600, bits: same),
      ]),
      [
        [0, 1],
      ],
    );
    // Cosine bằng 1 nhưng điểm ảnh lệch 64 bit: không gom. Đây là ca hai ảnh
    // màn hình khác nội dung mà DINOv2 vẫn cho 0,99.
    expect(
      groupPhotos([
        photo('a', 0, screenshot: true, bits: same),
        photo('b', 0, screenshot: true, seconds: 3600, bits: other),
      ]),
      isEmpty,
    );
  });

  test('ảnh màn hình và ảnh camera không chung nhóm', () {
    // 20 độ cho cosine 0,94: rất giống, chụp cách nhau 2 giây, nhưng hai bên
    // ranh giới camera / ảnh màn hình nên không gom. Cố ý để DƯỚI
    // anyTimeStrongCosine, vì từ mức đó trở lên thì nhapCheoCo nối qua ranh
    // giới — xem test ngay dưới.
    final groups = groupPhotos([
      photo('a', 0),
      photo('b', 20, screenshot: true, seconds: 2),
    ]);
    expect(groups, isEmpty);
  });

  test('cặp gần như trùng vẫn nối qua ranh giới camera / ảnh màn hình', () {
    // Cờ `screenshot` trên Android suy từ đường dẫn nên không đáng tin: đo trên
    // máy thật, một cặp cosine 0,9979 bị tách chỉ vì một tấm bị nhận là ảnh màn
    // hình. Từ anyTimeStrongCosine trở lên thì nối, bất kể cờ và thời gian.
    //
    // 2 độ cho cosine 0,9994.
    final groups = groupPhotos([
      photo('a', 0),
      photo('b', 2, screenshot: true, seconds: 86400),
    ]);
    expect(groups, [
      [0, 1],
    ]);
  });

  test('nhóm ảnh màn hình không bị sàn tâm nhóm cắt', () {
    // 0 / 50 / 100 độ: mỗi bước liền kề cho cosine 0,64, trên sàn nội dung 0,50
    // nên chuỗi thời gian nối cả ba. Tâm nhóm nằm ở 50 độ, nên hai ảnh đầu và
    // cuối chỉ giống tâm 0,64 — DƯỚI memberFloor 0,65, tức _prune sẽ cắt cả hai
    // nếu đây là ảnh camera. Nhóm ảnh màn hình được miễn, nên vẫn đủ ba.
    final groups = groupPhotos([
      photo('a', 0, screenshot: true),
      photo('b', 50, screenshot: true, seconds: 4),
      photo('c', 100, screenshot: true, seconds: 8),
    ]);
    expect(groups, [
      [0, 1, 2],
    ]);
  });

  test('trùng từng byte thì gom bất kể thời gian và loại ảnh', () {
    final groups = groupPhotos([
      photo('a', 0, hash: 'same'),
      photo('b', 90, screenshot: true, seconds: 86400, hash: 'same'),
    ]);
    expect(groups, [
      [0, 1],
    ]);
  });

  test('một nhóm dựng từ chuỗi không kéo dài quá maxSpan', () {
    final groups = groupPhotos(
      [
        photo('a', 0),
        photo('b', 25, seconds: 240),
        photo('c', 50, seconds: 480),
        photo('d', 75, seconds: 720),
      ],
      config: const GroupingConfig(
        sessionGap: Duration(minutes: 5),
        maxSpan: Duration(minutes: 10),
      ),
    );
    expect(groups, [
      [0, 1, 2],
    ]);
  });

  test('khoảng cách Vision chặn theo mặc định, tắt đi thì không', () {
    final far = [
      photo('a', 0, visual: [0, 0]),
      photo('b', 10, seconds: 2, visual: [9, 9]),
    ];
    expect(groupPhotos(far), isEmpty);
    expect(
      groupPhotos(far, config: const GroupingConfig(useVisionGate: false)),
      [
        [0, 1],
      ],
    );
  });

  test('thành viên sắp theo thời gian, nhóm sắp theo số ảnh', () {
    final groups = groupPhotos([
      photo('muộn', 0, seconds: 4),
      photo('sớm', 0),
      photo('giữa', 0, seconds: 2),
      photo('khác', 90, seconds: 100),
      photo('khác2', 90, seconds: 102),
    ]);
    expect(groups, [
      [1, 2, 0],
      [3, 4],
    ]);
  });

  test('ảnh đi nhờ chuỗi bị loại khỏi nhóm', () {
    // Bốn ảnh lệch nhau 25 độ nối thành chuỗi. Tâm nhóm nằm ở 37,5 độ nên hai
    // ảnh ngoài rìa chỉ giống tâm 0,79; sàn 0,85 loại chúng ra.
    final photos = [
      photo('a', 0),
      photo('b', 25, seconds: 2),
      photo('c', 50, seconds: 4),
      photo('d', 75, seconds: 6),
    ];
    expect(groupPhotos(photos), [
      [0, 1, 2, 3],
    ]);
    expect(
      groupPhotos(photos, config: const GroupingConfig(memberFloor: 0.85)),
      [
        [1, 2],
      ],
    );
  });

  test('báo cáo đếm cặp gần như trùng và số mối nối', () {
    final result = groupPhotosWithReport([
      photo('a', 0),
      photo('b', 25, seconds: 2),
      photo('c', 50, seconds: 4),
      photo('ngoài', 120, seconds: 600),
    ]);
    expect(result.groups, [
      [0, 1, 2],
    ]);
    expect(result.report.sessionLinks, 2);
    expect(result.report.photos, 4);
    expect(result.report.nearDuplicatePairs, 0);
  });
}
