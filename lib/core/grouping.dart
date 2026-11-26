import 'dart:math' as math;
import 'dart:typed_data';

import 'dino_engine.dart' show hashDistance;

/// Đặc trưng của một ảnh.
///
/// [embedding] là class token DINOv2 đã L2-normalize (384 chiều).
/// [visual] là feature print của Apple Vision, có thể rỗng nếu không lấy được.
/// [contentHash] là SHA-256 của file gốc nếu đã tính.
class PhotoFeatures {
  const PhotoFeatures({
    required this.id,
    required this.embedding,
    required this.visual,
    required this.taken,
    required this.screenshot,
    this.perceptualHash = const [],
    this.contentHash,
  });
  final String id;
  final Float32List embedding;
  final Float32List visual;
  final DateTime taken;
  final bool screenshot;

  /// Dấu vân tay điểm ảnh 256 bit (dHash), rỗng nếu chưa tính.
  final List<int> perceptualHash;
  final String? contentHash;
}

/// Luật gom, đặt theo số đo trên một loạt chụp thật.
///
/// Bộ đo ngày 18/11/2026: 16 ảnh chụp liên tục một màn chiếu trong 5 giây, nội
/// dung trên màn đổi dần, cộng 3 ảnh không liên quan.
///
/// * cosine giữa hai ảnh liền nhau trong loạt: thấp nhất 0,67
/// * cosine giữa hai đầu loạt: chỉ 0,41
/// * cosine giữa loạt và ảnh ngoài: cao nhất 0,28
///
/// Vì hai đầu một loạt chụp có thể rất khác nhau, luật "mọi cặp trong nhóm đều
/// phải giống nhau" (complete linkage) cắt loạt này thành 4 nhóm, nhóm lớn nhất
/// chỉ 5/16 ảnh. Luật đang dùng là nối theo chuỗi thời gian: chỉ xét hai ảnh
/// liền nhau về thời gian, kèm một cái phanh theo độ giống trung bình giữa hai
/// nhóm để chuỗi không chạy lan. Luật này cho 16/16 và không hút ảnh ngoài.
///
/// Bộ số gốc do người dùng chốt ngày 18/11/2026 khi model chạy ở 224 px:
/// liền nhau ≥ 0,75 trong 15 giây, bất kể lúc nào ≥ 0,96, Vision ≤ 1,10. Sau
/// khi đổi sang 168 px, mọi ngưỡng cosine hạ 0,02 vì cosine của cùng một cặp
/// ảnh ở 168 px thấp hơn trung bình 0,017 (đo trên 2.000 ảnh UKBench). Đổi bất kỳ số nào trong
/// đây thì phải chỉnh trên thiết bị rồi xem lại kết quả, đừng đoán.
///
/// Lưu ý về [visionLimit]: 1,10 là mức đo trên iPhone 11, cao gấp đôi con số
/// 0,5 lấy từ đặc trưng tạo trên Mac. Thang khoảng cách feature print đổi theo
/// máy và theo phiên bản iOS, nên con số này không mang sang máy khác được.
///
/// Lưu ý: 0,73 là mặc định của THƯ VIỆN, đo được trên loạt chụp thật. App
/// không bao giờ dùng nó — `ScanService` luôn truyền ngưỡng lấy từ
/// `SimilarLevel.normal` (hiện 0,80, do người dùng chọn). Mặc định ở đây giữ
/// nguyên cho test và cho màn hình chẩn đoán.
///
/// Lưu ý về [sessionCosine]: ở mức 0,75, loạt 16 ảnh dùng để đo bị cắt làm hai
/// (11 và 5) tại chỗ thiếu 5 ảnh không được xuất ra; ở mức 0,62 thì liền một
/// mạch. Trên thư viện đầy đủ, chỗ đứt đó có ảnh nên chuỗi không gãy.
class GroupingConfig {
  const GroupingConfig({
    this.sessionGap = const Duration(seconds: 15),
    this.screenshotGap = const Duration(seconds: 30),
    this.screenshotSessionCosine = 0.50,
    this.sessionCosine = 0.65,
    this.meanGuard = 0.55,
    this.memberFloor = 0.65,
    this.anyTimeCosine = 0.94,
    this.anyTimeStrongCosine = 0.99,
    this.anyTimeWindow = const Duration(hours: 1),
    this.screenshotHashDistance = 20,
    this.screenshotCosine = 0.88,
    this.maxSpan = const Duration(minutes: 10),
    this.exhaustiveLimit = 2000,
    this.useVisionGate = true,
    this.visionLimit = 1.10,
  });

  /// Hai ảnh camera liền nhau về thời gian được nối khi cách nhau không quá
  /// [sessionGap] và cosine ít nhất [sessionCosine].
  final Duration sessionGap;

  /// 0,73 -> 0,65 (21/11/2026). Đo trên một loạt chụp thật: mấy tấm liền nhau
  /// 3-10 giây cho cosine 0,69-0,73, tức SÁT DƯỚI mức cũ, nên chuỗi đứt ngay
  /// giữa loạt và vài tấm văng ra khỏi nhóm (105015 ↔ 105022 = 0,7170).
  ///
  /// Nới ở đây an toàn hơn nới [anyTimeCosine] nhiều: luật này chỉ xét hai ảnh
  /// LIỀN KỀ nhau và cách nhau không quá [sessionGap] (15 giây). Hai tấm chụp
  /// cách nhau 15 giây mà không cùng cảnh thì cosine chỉ 0,3-0,5, còn xa 0,65.
  ///
  /// 0,65 cũng đúng bằng [memberFloor] — mức lỏng nhất mà lõi còn giữ một ảnh
  /// trong nhóm, nên không có lý do để chuỗi chặt hơn mức đó.
  final double sessionCosine;

  /// Ảnh chụp màn hình chụp liền nhau trong khoảng này thì vào cùng nhóm, chỉ
  /// cần gần nhau về thời gian.
  ///
  /// Hai ảnh màn hình chụp cách nhau vài giây gần như luôn là cùng một việc
  /// (chụp lại, cuộn thêm một đoạn), trong khi nội dung trên màn có thể khác
  /// hẳn: đo trên 54 ảnh thật, những cặp như vậy cho cosine từ 0,29 tới 0,92.
  /// Nên với ảnh màn hình, thời gian là tín hiệu đáng tin hơn hình ảnh, và
  /// nhóm dựng theo cách này không bị [meanGuard] hay [memberFloor] cắt.
  final Duration screenshotGap;

  /// SÀN nội dung cho luật thời gian của ảnh màn hình ở trên.
  ///
  /// Luật đó cố tình không xét cosine, vì hai ảnh màn hình cùng một việc có
  /// thể khác hẳn nội dung. Nhưng nối lại có tính bắc cầu và nhóm ảnh màn hình
  /// KHÔNG bị [_prune] cắt, nên không có sàn nào thì một chuỗi chụp liên tiếp
  /// kéo mọi thứ vào chung — người dùng báo thấy ảnh giống 25% nằm cùng nhóm
  /// (19/11/2026, chụp màn hình liên tục khi thử app).
  ///
  /// 0,50 nằm dưới mọi cặp ảnh màn hình thật sự cùng một việc (cuộn thêm một
  /// đoạn, chụp lại cùng màn hình) nhưng trên mức của hai ảnh màn hình khác
  /// hẳn nhau. Đặt 0 là trở về hành vi cũ.
  final double screenshotSessionCosine;

  /// Phanh chống nối lan: chỉ nhập hai nhóm khi cosine trung bình của mọi cặp
  /// giữa hai nhóm đạt mức này.
  final double meanGuard;

  /// Sàn cho từng ảnh trong nhóm: mỗi ảnh phải giống tâm nhóm ít nhất mức này,
  /// không thì bị loại khỏi nhóm.
  ///
  /// Nối chuỗi có tính bắc cầu, nên một ảnh lạ vẫn có thể đi nhờ qua ảnh trung
  /// gian mà vào nhóm. Đo trên loạt 16 ảnh: ảnh thật trong loạt giống tâm nhóm
  /// từ 0,735 trở lên, ba ảnh ngoài chỉ 0,08 tới 0,24. Khoảng cách này rất rộng
  /// nên sàn 0,65 loại được ảnh đi nhờ mà vẫn còn cách ảnh thật một quãng.
  final double memberFloor;

  /// Cặp gần như trùng nối ngoài loạt chụp. Từ [anyTimeCosine] trở lên thì nối
  /// nếu cách nhau không quá [anyTimeWindow]; từ [anyTimeStrongCosine] trở lên
  /// thì nối bất kể thời gian.
  ///
  /// Đo trên 354 ảnh thật: hai tài liệu khác nhau chụp cách nhau 4 tháng vẫn
  /// cho cosine 0,921, nên mức 0,91 cũ gom nhầm. Hai ảnh cùng một màn hình máy
  /// tính chụp cách nhau 7 tiếng cho 0,977, nên mức 0,96 vẫn cần cửa sổ thời
  /// gian đi kèm.
  ///
  /// 0,94 là mức cho máy KHÔNG có tín hiệu thứ hai. Trên iOS,
  /// [ScanService.cauHinh] hạ xuống 0,90 vì ở đó còn [useVisionGate] canh —
  /// xem chú thích tại đó. Thử 0,90 cho cả hai nền ngày 19/11/2026: iOS ổn,
  /// Android gom lan thành một nhóm 23 ảnh.
  final double anyTimeCosine;
  final double anyTimeStrongCosine;
  final Duration anyTimeWindow;

  /// Ảnh chụp màn hình không so bằng cosine mà bằng dấu vân tay điểm ảnh: hai
  /// ảnh màn hình khác nội dung vẫn cho cosine 0,99, trong khi dHash lệch tới
  /// 39 bit trở lên còn bản sao thật lệch 0 bit.
  final int screenshotHashDistance;

  /// Chỉ dùng khi ảnh màn hình chưa có dấu vân tay.
  final double screenshotCosine;

  /// Một nhóm dựng từ chuỗi thời gian không kéo dài quá mức này.
  final Duration maxSpan;

  /// Trên mức này thì bỏ bước so tất cả các cặp, chỉ còn nối theo chuỗi.
  final int exhaustiveLimit;

  /// Khoảng cách Apple Vision làm điều kiện bắt buộc.
  ///
  /// MẶC ĐỊNH BẬT (`true`). Chú thích cũ ở đây ghi "mặc định tắt" trong khi giá
  /// trị vẫn là true — sửa lại cho khớp, vì trong repo này ngưỡng hay được chọn
  /// bằng cách đọc chú thích.
  ///
  /// Chưa có số đo nào cho thấy nó giúp thêm so với cosine, mà nó tốn chỗ nhất
  /// trong bộ nhớ đệm: feature print là 2048 số thực, tức ~8 KB mỗi ảnh, so với
  /// 1,5 KB của embedding DINOv2. Muốn biết có đáng giữ không thì quét một lần
  /// với `useVisionGate: false` rồi so số nhóm — đệm giữ embedding nên lần quét
  /// đó không phải chạy lại model.
  ///
  /// Thang đo của nó cũng đổi theo phiên bản iOS và theo máy, nên [visionLimit]
  /// 1,10 là số của iPhone 11, không mang sang máy khác được.
  final bool useVisionGate;
  final double visionLimit;
}

/// Số liệu tự kiểm tra của một lần gom.
class ScanReport {
  const ScanReport({
    required this.photos,
    required this.missingVisual,
    required this.randomPairs,
    required this.meanCosine,
    required this.p95Cosine,
    required this.nearDuplicatePairs,
    required this.sessionLinks,
    this.visualP50,
    this.visualP90,
  });

  final int photos;
  final int missingVisual;
  final int randomPairs;

  /// Cosine của các cặp ngẫu nhiên. Đo trên ảnh thật, hai ảnh khác nhau cho
  /// khoảng 0,03 tới 0,28. Trung bình cao hơn nhiều nghĩa là đặc trưng sai.
  final double meanCosine;
  final double p95Cosine;

  /// Số cặp gần như trùng, và số mối nối theo chuỗi thời gian.
  final int nearDuplicatePairs;
  final int sessionLinks;

  /// Khoảng cách Vision của các cặp gần như trùng, chỉ để tham khảo thang đo.
  final double? visualP50;
  final double? visualP90;

  bool get featuresLookBroken => randomPairs >= 50 && meanCosine > 0.6;
}

/// Gom ảnh kèm số liệu tự kiểm tra.
({List<List<int>> groups, ScanReport report}) groupPhotosWithReport(
  List<PhotoFeatures> photos, {
  GroupingConfig config = const GroupingConfig(),
}) {
  final run = _Run(photos, config);
  final groups = run.group();
  return (groups: groups, report: run.report());
}

/// Kết quả gom: mỗi phần tử là danh sách chỉ số ảnh cùng nhóm, sắp theo thời
/// gian chụp. Nhóm một ảnh bị loại.
List<List<int>> groupPhotos(
  List<PhotoFeatures> photos, {
  GroupingConfig config = const GroupingConfig(),
}) => _Run(photos, config).group();

class _Run {
  _Run(this.photos, this.config)
    : n = photos.length,
      parent = List<int>.generate(photos.length, (i) => i),
      members = List.generate(photos.length, (i) => <int>[i]);

  final List<PhotoFeatures> photos;
  final GroupingConfig config;
  final int n;
  final List<int> parent;
  final List<List<int>> members;
  final Map<int, double> _cache = {};
  int sessionLinks = 0;

  double cosine(int i, int j) {
    final key = i < j ? i * n + j : j * n + i;
    final hit = _cache[key];
    if (hit != null) return hit;
    final value = _cosine(photos[i].embedding, photos[j].embedding);
    _cache[key] = value;
    return value;
  }

  int find(int x) {
    var r = x;
    while (parent[r] != r) {
      parent[r] = parent[parent[r]];
      r = parent[r];
    }
    return r;
  }

  bool visionOk(int i, int j) {
    if (!config.useVisionGate) return true;
    final a = photos[i].visual;
    final b = photos[j].visual;
    if (a.isEmpty || a.length != b.length) return true;
    return _distanceWithin(a, b, config.visionLimit) <= config.visionLimit;
  }

  bool join(int i, int j, {required bool limitSpan, bool checkMean = true}) {
    final rootA = find(i);
    final rootB = find(j);
    if (rootA == rootB) return false;
    final left = members[rootA];
    final right = members[rootB];
    if (checkMean) {
      var total = 0.0;
      for (final x in left) {
        for (final y in right) {
          total += cosine(x, y);
        }
      }
      if (total / (left.length * right.length) < config.meanGuard) return false;
    }
    if (limitSpan) {
      var lo = photos[left.first].taken;
      var hi = lo;
      for (final x in [...left, ...right]) {
        final t = photos[x].taken;
        if (t.isBefore(lo)) lo = t;
        if (t.isAfter(hi)) hi = t;
      }
      if (hi.difference(lo) > config.maxSpan) return false;
    }
    parent[rootB] = rootA;
    left.addAll(right);
    members[rootB] = <int>[];
    return true;
  }

  List<List<int>> group() {
    if (n < 2) return const [];

    // 1. Ảnh trùng từng byte.
    final byHash = <String, int>{};
    for (var i = 0; i < n; i++) {
      final hash = photos[i].contentHash;
      if (hash == null || hash.isEmpty) continue;
      final first = byHash[hash];
      if (first == null) {
        byHash[hash] = i;
        continue;
      }
      final rootA = find(first);
      final rootB = find(i);
      if (rootA == rootB) continue;
      parent[rootB] = rootA;
      members[rootA].addAll(members[rootB]);
      members[rootB] = <int>[];
    }

    // 2. Chuỗi thời gian cho ảnh camera.
    final order = [for (var i = 0; i < n; i++) i]..sort(_byTaken);
    for (var k = 0; k + 1 < order.length; k++) {
      final i = order[k];
      final j = order[k + 1];
      if (photos[i].screenshot != photos[j].screenshot) continue;
      final gap = photos[j].taken.difference(photos[i].taken).abs();
      if (photos[i].screenshot) {
        // Ảnh màn hình: chủ yếu dựa vào chụp liền nhau, nhưng vẫn phải vượt
        // một sàn nội dung tối thiểu — xem [GroupingConfig.screenshotSessionCosine].
        if (gap > config.screenshotGap) continue;
        if (cosine(i, j) < config.screenshotSessionCosine) continue;
        if (join(i, j, limitSpan: true, checkMean: false)) sessionLinks++;
        continue;
      }
      if (gap > config.sessionGap) continue;
      if (cosine(i, j) < config.sessionCosine) continue;
      if (!visionOk(i, j)) continue;
      if (join(i, j, limitSpan: true)) sessionLinks++;
    }

    // 3. Cặp gần như trùng, bất kể thời gian.
    final camera = [
      for (var i = 0; i < n; i++)
        if (!photos[i].screenshot) i,
    ];
    final screens = [
      for (var i = 0; i < n; i++)
        if (photos[i].screenshot) i,
    ];
    void pairPass(List<int> items, double threshold) {
      if (items.length > config.exhaustiveLimit) return;
      for (var p = 0; p < items.length; p++) {
        for (var q = p + 1; q < items.length; q++) {
          final i = items[p];
          final j = items[q];
          final score = cosine(i, j);
          if (score < threshold) continue;
          if (score < config.anyTimeStrongCosine &&
              photos[j].taken.difference(photos[i].taken).abs() >
                  config.anyTimeWindow) {
            continue;
          }
          if (!visionOk(i, j)) continue;
          join(i, j, limitSpan: false);
        }
      }
    }

    // Ảnh chụp màn hình: so dấu vân tay điểm ảnh, không so cosine.
    void screenshotPass(List<int> items) {
      if (items.length > config.exhaustiveLimit) return;
      for (var p = 0; p < items.length; p++) {
        for (var q = p + 1; q < items.length; q++) {
          final i = items[p];
          final j = items[q];
          final a = photos[i].perceptualHash;
          final b = photos[j].perceptualHash;
          final byHash = a.isNotEmpty && b.isNotEmpty;
          if (!byHash) {
            if (cosine(i, j) < config.screenshotCosine) continue;
          } else if (hashDistance(a, b) > config.screenshotHashDistance) {
            continue;
          }
          // Khớp theo dấu vân tay thì không qua phanh cosine trung bình, vì
          // cosine không phải thước đo của ảnh màn hình. Đường dự phòng bằng
          // cosine vẫn giữ phanh như cũ.
          join(i, j, limitSpan: false, checkMean: !byHash);
        }
      }
    }

    // 4. Cặp gần như trùng NẰM HAI BÊN ranh giới camera / ảnh màn hình.
    //
    // Hai bước trên chia ảnh làm hai danh sách không bao giờ so chéo, nên chỉ
    // cần cờ `screenshot` của một ảnh sai là bản gần y hệt của nó nằm ở nhóm
    // khác vĩnh viễn. Đo trên máy thật: một cặp cosine 0,9979 vẫn bị tách, chỉ
    // vì một tấm bị nhận là ảnh màn hình. Cờ đó trên Android là suy từ đường
    // dẫn (`isScreenshotAsset`), không đáng tin tới mức chặn cả một cặp gần
    // như trùng.
    //
    // Chỉ nối từ [GroupingConfig.anyTimeStrongCosine] trở lên — mức mà repo
    // này vốn coi là "gần như chắc chắn cùng một ảnh", và là mức duy nhất
    // được nối bất kể thời gian. Vẫn đi qua meanGuard như mọi lần nhập khác,
    // nên không mở đường cho nối lan.
    void nhapCheoCo() {
      if (n > config.exhaustiveLimit) return;
      for (var i = 0; i < n; i++) {
        for (var j = i + 1; j < n; j++) {
          if (photos[i].screenshot == photos[j].screenshot) continue;
          if (cosine(i, j) < config.anyTimeStrongCosine) continue;
          if (!visionOk(i, j)) continue;
          join(i, j, limitSpan: false);
        }
      }
    }

    pairPass(camera, config.anyTimeCosine);
    screenshotPass(screens);
    nhapCheoCo();

    final result = <List<int>>[];
    for (var i = 0; i < n; i++) {
      if (find(i) != i || members[i].length < 2) continue;
      final kept = _prune(members[i]);
      if (kept.length < 2) continue;
      result.add(kept..sort(_byTaken));
    }
    result.sort((a, b) {
      final c = b.length.compareTo(a.length);
      return c != 0 ? c : a.first.compareTo(b.first);
    });
    return result;
  }

  /// Loại khỏi nhóm những ảnh không giống tâm nhóm. Lặp vài lượt vì bỏ một ảnh
  /// lạ ra thì tâm nhóm dịch lại, có thể lộ ra ảnh lạ tiếp theo.
  List<int> _prune(List<int> group) {
    if (config.memberFloor <= 0) return group;
    // Nhóm ảnh màn hình dựng theo thời gian nên không cắt theo độ giống.
    if (photos[group.first].screenshot) return group;
    var current = group;
    for (var pass = 0; pass < 3 && current.length > 1; pass++) {
      final dim = photos[current.first].embedding.length;
      final centroid = Float64List(dim);
      for (final i in current) {
        final v = photos[i].embedding;
        if (v.length != dim) continue;
        for (var k = 0; k < dim; k++) {
          centroid[k] += v[k];
        }
      }
      var norm = 0.0;
      for (final value in centroid) {
        norm += value * value;
      }
      norm = math.sqrt(norm);
      if (norm == 0) return current;
      final keep = <int>[];
      for (final i in current) {
        final v = photos[i].embedding;
        if (v.length != dim) continue;
        var dot = 0.0;
        for (var k = 0; k < dim; k++) {
          dot += v[k] * centroid[k];
        }
        if (dot / norm >= config.memberFloor) keep.add(i);
      }
      if (keep.length == current.length) return current;
      current = keep;
    }
    return current;
  }

  int _byTaken(int x, int y) {
    final c = photos[x].taken.compareTo(photos[y].taken);
    return c != 0 ? c : x.compareTo(y);
  }

  ScanReport report() {
    var missing = 0;
    for (final photo in photos) {
      if (photo.visual.isEmpty) missing++;
    }
    if (n < 2) {
      return ScanReport(
        photos: n,
        missingVisual: missing,
        randomPairs: 0,
        meanCosine: 0,
        p95Cosine: 0,
        nearDuplicatePairs: 0,
        sessionLinks: 0,
      );
    }
    final random = math.Random(7);
    final sample = <double>[];
    final wanted = math.min(3000, n * (n - 1) ~/ 2);
    for (var k = 0; k < wanted * 4 && sample.length < wanted; k++) {
      final i = random.nextInt(n);
      final j = random.nextInt(n);
      if (i == j) continue;
      sample.add(cosine(i, j));
    }
    final visuals = <double>[];
    var near = 0;
    final limit = math.min(config.exhaustiveLimit, 800);
    if (n <= limit) {
      for (var i = 0; i < n; i++) {
        for (var j = i + 1; j < n; j++) {
          if (cosine(i, j) < config.anyTimeCosine) continue;
          near++;
          final a = photos[i].visual;
          final b = photos[j].visual;
          if (a.isEmpty || a.length != b.length) continue;
          visuals.add(visualDistance(a, b));
        }
      }
    }
    visuals.sort();
    double? percentile(double q) => visuals.isEmpty
        ? null
        : visuals[math.min(visuals.length - 1, (q * visuals.length).floor())];
    var sum = 0.0;
    for (final value in sample) {
      sum += value;
    }
    final sorted = [...sample]..sort();
    return ScanReport(
      photos: n,
      missingVisual: missing,
      randomPairs: sample.length,
      meanCosine: sample.isEmpty ? 0 : sum / sample.length,
      p95Cosine: sorted.isEmpty
          ? 0
          : sorted[math.min(sorted.length - 1, (0.95 * sorted.length).floor())],
      nearDuplicatePairs: near,
      sessionLinks: sessionLinks,
      visualP50: percentile(0.5),
      visualP90: percentile(0.9),
    );
  }
}

double _cosine(Float32List a, Float32List b) {
  if (a.length != b.length || a.isEmpty) return -1;
  var dot = 0.0;
  var a2 = 0.0;
  var b2 = 0.0;
  for (var i = 0; i < a.length; i++) {
    dot += a[i] * b[i];
    a2 += a[i] * a[i];
    b2 += b[i] * b[i];
  }
  if (a2 == 0 || b2 == 0) return -1;
  return dot / math.sqrt(a2 * b2);
}

/// Khoảng cách Euclid, dừng sớm khi đã chắc chắn vượt [limit].
double _distanceWithin(Float32List a, Float32List b, double limit) {
  if (a.length != b.length || a.isEmpty) return double.infinity;
  final ceiling = limit <= 0 ? 0.0 : limit * limit;
  var sum = 0.0;
  for (var i = 0; i < a.length; i++) {
    final delta = a[i] - b[i];
    sum += delta * delta;
    if ((i & 63) == 63 && sum > ceiling) return double.infinity;
  }
  return math.sqrt(sum);
}

/// Khoảng cách Euclid đầy đủ, dùng cho tool đo và bảng chẩn đoán.
double visualDistance(Float32List a, Float32List b) =>
    _distanceWithin(a, b, double.infinity);

/// Cosine giữa hai embedding, dùng cho tool đo và bảng chẩn đoán.
double embeddingCosine(Float32List a, Float32List b) => _cosine(a, b);
