import 'dart:typed_data';

import 'package:photo_manager/photo_manager.dart';

import '../grouping.dart';
import 'scan_session.dart';

/// Dữ liệu của một lần quét, giữ trong RAM để gom nhóm lại khi người dùng đổi
/// ngưỡng mà KHÔNG phải quét lại.
///
/// Đây là bản thay cho `PdqIndex` của lõi cũ. Lõi này không băm PDQ: tín hiệu
/// duy nhất là cosine embedding DINOv2 cộng thời gian chụp, nên không có cạnh
/// nào phải dựng trước — [features] đủ để gọi lại [groupPhotos] ở ngưỡng bất kỳ.
/// Vì vậy cũng không còn giới hạn kiểu `maxEdgeHamming`: ngưỡng kéo xuống thấp
/// bao nhiêu cũng gom lại được.
class CosineIndex {
  CosineIndex({
    required this.assets,
    required this.features,
    this.config = const GroupingConfig(),
  });

  /// Song song với [features]: cùng chỉ số là cùng một ảnh.
  final List<AssetEntity> assets;
  final List<PhotoFeatures> features;

  /// Ngưỡng của lần quét. [regroupDuplicates] chỉ ghi đè [GroupingConfig.sessionCosine].
  final GroupingConfig config;

  /// Ảnh đã bị xóa sau lúc quét: bỏ qua khi gom lại.
  final Set<String> removed = {};
}

/// Gom lại nhóm ở ngưỡng cosine [minCosine].
///
/// Chỉ ghi đè `sessionCosine` (ngưỡng nối hai ảnh liền nhau về thời gian).
/// `anyTimeCosine` giữ nguyên theo [CosineIndex.config]: đó là luật riêng cho
/// cặp gần như trùng nối ngoài loạt chụp, không phải thứ thanh kéo này điều khiển.
///
/// Ảnh đại diện chọn cùng quy tắc với lõi cũ để giao diện không đổi hành vi:
/// nhiều điểm ảnh nhất, rồi cũ nhất.
List<DuplicateGroup> regroupDuplicates(CosineIndex idx, double minCosine) {
  final keep = <int>[];
  for (var i = 0; i < idx.assets.length; i++) {
    if (!idx.removed.contains(idx.assets[i].id)) keep.add(i);
  }
  if (keep.length < 2) return [];

  final features = [for (final i in keep) idx.features[i]];
  final phanHoach = groupPhotos(
    features,
    config: nguongMoi(idx.config, minCosine),
  );
  return dungNhom([for (final i in keep) idx.assets[i]], features, phanHoach);
}

/// [GroupingConfig] cũ nhưng thay mỗi `sessionCosine`.
///
/// `anyTimeCosine` giữ nguyên: đó là luật riêng cho cặp gần như trùng nối ngoài
/// loạt chụp, không phải thứ thanh kéo điều khiển.
GroupingConfig nguongMoi(GroupingConfig g, double sessionCosine) =>
    GroupingConfig(
      sessionGap: g.sessionGap,
      screenshotGap: g.screenshotGap,
      screenshotSessionCosine: g.screenshotSessionCosine,
      sessionCosine: sessionCosine,
      meanGuard: g.meanGuard,
      memberFloor: g.memberFloor,
      anyTimeCosine: g.anyTimeCosine,
      anyTimeStrongCosine: g.anyTimeStrongCosine,
      anyTimeWindow: g.anyTimeWindow,
      screenshotHashDistance: g.screenshotHashDistance,
      screenshotCosine: g.screenshotCosine,
      maxSpan: g.maxSpan,
      exhaustiveLimit: g.exhaustiveLimit,
      useVisionGate: g.useVisionGate,
      visionLimit: g.visionLimit,
    );

/// Dựng [DuplicateGroup] từ kết quả phân hoạch của [groupPhotos].
///
/// Tách riêng khỏi [regroupDuplicates] vì bước gom nặng phải chạy trong isolate,
/// mà [AssetEntity] thì không gửi qua isolate được: isolate trả về phân hoạch
/// theo chỉ số, hàm này ghép lại với asset ở isolate chính.
///
/// Ảnh đại diện chọn cùng quy tắc với lõi cũ để giao diện không đổi hành vi:
/// nhiều điểm ảnh nhất, rồi cũ nhất.
List<DuplicateGroup> dungNhom(
  List<AssetEntity> assets,
  List<PhotoFeatures> features,
  List<List<int>> phanHoach,
) {
  final groups = <DuplicateGroup>[];
  for (final part in phanHoach) {
    if (part.length < 2) continue;
    final members = List<int>.of(part);
    members.sort((a, b) {
      final pa = assets[a].width * assets[a].height;
      final pb = assets[b].width * assets[b].height;
      if (pa != pb) return pb.compareTo(pa);
      return assets[a].createDateTime.compareTo(assets[b].createDateTime);
    });
    final rep = members.first;
    final repFeat = features[rep];
    final items = <DuplicateItem>[];
    for (final m in members) {
      final f = features[m];
      final cos = m == rep
          ? 1.0
          : embeddingCosine(f.embedding, repFeat.embedding);
      // Ảnh đại diện trùng chính nó, nên điều kiện duy nhất là CÓ hash để đối
      // chiếu. Điều kiện `m != rep` cũ làm `allExact` không bao giờ đúng, kéo
      // theo nhóm "Trùng tuyệt đối" và "Dọn an toàn" luôn rỗng (ISS-14).
      //
      // Lõi hiện tại CHƯA tính contentHash (ISS-09) nên hash còn null và exact
      // vẫn là false: sửa ở đây để khi đường hash được bật thì phân loại đúng,
      // không phải để quảng bá kết quả trùng từng byte ngay bây giờ.
      final exact =
          f.contentHash != null && f.contentHash == repFeat.contentHash;
      items.add(
        DuplicateItem(
          assets[m],
          exact: exact,
          similarity: cos < 0 ? null : cos * 100,
          byModel: true,
          modelCosine: cos < 0 ? null : cos,
          // Lõi này không băm PDQ. Null được scan_session cho qua, nên bộ lọc
          // Hamming của giao diện tự thành vô hiệu thay vì loại sạch ảnh.
          pdqHamming: null,
        ),
      );
    }
    if (items.length >= 2) groups.add(DuplicateGroup(items));
  }
  groups.sort((a, b) => b.items.length.compareTo(a.items.length));
  return groups;
}

/// Thanh kéo của giao diện đi theo phần trăm; đây là chỗ quy đổi sang cosine.
/// Thay cho `hammingForSimilarity` của lõi cũ.
double cosineForSimilarity(double percent) => (percent / 100).clamp(0.0, 1.0);

double similarityForCosine(double cosine) => cosine * 100;

/// Cosine chịu được null, cho các chỗ chỉ có embedding tùy chọn (vd.
/// [mergeSimilarIntoDuplicates]). Thay cho `cosineOf` của `dino_matcher` cũ.
double? cosineOf(Float32List? a, Float32List? b) {
  if (a == null || b == null) return null;
  final c = embeddingCosine(a, b);
  return c < 0 ? null : c;
}
