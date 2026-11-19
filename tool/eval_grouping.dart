// Đo chất lượng hàm gom ảnh ngoài thiết bị.
//
//   dart run tool/eval_grouping.dart dump.json
//   dart run tool/eval_grouping.dart dump.json --grid
//   dart run tool/eval_grouping.dart dump.json --grid-screenshots
//
// Định dạng dump.json (xem tool/README.md):
// {
//   "photos": [
//     {"id": "...", "taken": "2026-01-02T03:04:05Z", "screenshot": false,
//      "hash": null, "embedding": [384 số], "visual": [N số]}
//   ],
//   "reference": [["id1", "id2"], ["id3", "id4", "id5"]]
// }
//
// Số đo theo cặp ảnh, cùng cách tính đã dùng cho bộ 153 ảnh:
//   đúng   = cặp cùng nhóm tham chiếu và được gom cùng nhóm
//   bỏ sót = cặp cùng nhóm tham chiếu nhưng không được gom
//   thêm   = cặp được gom cùng nhóm nhưng không cùng nhóm tham chiếu

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cleanify_new/core/grouping.dart';

void main(List<String> args) {
  final positional = args.where((a) => !a.startsWith('-')).toList();
  if (positional.isEmpty) {
    stderr.writeln('Cách dùng: dart run tool/eval_grouping.dart <dump.json> '
        '[--grid] [--grid-screenshots]');
    exitCode = 64;
    return;
  }
  final file = File(positional.first);
  if (!file.existsSync()) {
    stderr.writeln('Không thấy file ${file.path}');
    exitCode = 66;
    return;
  }
  final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final dataset = _Dataset.parse(data);
  stdout.writeln('Đã đọc ${dataset.photos.length} ảnh, '
      '${dataset.referenceGroups} nhóm tham chiếu, '
      '${dataset.truePairs.length} cặp cùng nhóm tham chiếu.');

  if (args.contains('--grid')) {
    _grid(dataset, screenshots: false);
    return;
  }
  if (args.contains('--grid-screenshots')) {
    _grid(dataset, screenshots: true);
    return;
  }

  _report(dataset, 'mặc định hiện tại', const GroupingConfig());
}

void _report(_Dataset dataset, String label, GroupingConfig config) {
  final score = dataset.score(config);
  stdout.writeln('');
  stdout.writeln('--- $label ---');
  stdout.writeln('nhóm: ${score.groups}'
      ' · đúng: ${score.truePositive}'
      ' · bỏ sót: ${score.falseNegative}'
      ' · thêm: ${score.falsePositive}');
  stdout.writeln('precision: ${score.precision.toStringAsFixed(3)}'
      ' · recall: ${score.recall.toStringAsFixed(3)}'
      ' · F1: ${score.f1.toStringAsFixed(3)}');
}

void _grid(_Dataset dataset, {required bool screenshots}) {
  const cosines = [0.45, 0.50, 0.55, 0.60, 0.62, 0.65, 0.70, 0.75, 0.80];
  const anyTime = [0.88, 0.90, 0.92, 0.94, 0.96];
  const gaps = [
    Duration(seconds: 10),
    Duration(seconds: 30),
    Duration(minutes: 2),
    Duration(minutes: 10),
  ];
  final rows = <({String label, _Score score})>[];
  if (screenshots) {
    for (final cosine in anyTime) {
      final config = GroupingConfig(screenshotCosine: cosine);
      rows.add((
        label: 'ảnh màn hình ≥ ${cosine.toStringAsFixed(2)}',
        score: dataset.score(config),
      ));
    }
  } else {
    for (final cosine in cosines) {
      for (final gap in gaps) {
        for (final any in anyTime) {
          final config = GroupingConfig(
            sessionCosine: cosine,
            sessionGap: gap,
            anyTimeCosine: any,
          );
          rows.add((
            label: 'liền nhau ≥ ${cosine.toStringAsFixed(2)}'
                ' trong ${gap.inSeconds}s'
                ' · bất kể lúc nào ≥ ${any.toStringAsFixed(2)}',
            score: dataset.score(config),
          ));
        }
      }
    }
  }
  rows.sort((a, b) => b.score.f1.compareTo(a.score.f1));
  stdout.writeln('');
  stdout.writeln('15 cấu hình tốt nhất theo F1:');
  for (final row in rows.take(15)) {
    stdout.writeln('F1 ${row.score.f1.toStringAsFixed(3)}'
        ' · P ${row.score.precision.toStringAsFixed(3)}'
        ' · R ${row.score.recall.toStringAsFixed(3)}'
        ' · đúng ${row.score.truePositive}'
        ' · sót ${row.score.falseNegative}'
        ' · thêm ${row.score.falsePositive}'
        ' · ${row.label}');
  }
  stdout.writeln('');
  stdout.writeln('Lưu ý: dò ngưỡng trên chính bộ ảnh đang đo nên con số này lạc '
      'quan hơn thực tế. Cần một bộ ảnh khác để kiểm chứng.');
}

class _Score {
  const _Score({
    required this.groups,
    required this.truePositive,
    required this.falsePositive,
    required this.falseNegative,
  });
  final int groups;
  final int truePositive;
  final int falsePositive;
  final int falseNegative;

  double get precision {
    final predicted = truePositive + falsePositive;
    return predicted == 0 ? 0 : truePositive / predicted;
  }

  double get recall {
    final actual = truePositive + falseNegative;
    return actual == 0 ? 0 : truePositive / actual;
  }

  double get f1 {
    final p = precision;
    final r = recall;
    return p + r == 0 ? 0 : 2 * p * r / (p + r);
  }
}

class _Dataset {
  _Dataset(this.photos, this.truePairs, this.referenceGroups);

  final List<PhotoFeatures> photos;
  final Set<String> truePairs;
  final int referenceGroups;

  static _Dataset parse(Map<String, dynamic> data) {
    final rawPhotos = (data['photos'] as List).cast<Map<String, dynamic>>();
    final photos = [
      for (final row in rawPhotos)
        PhotoFeatures(
          id: row['id'] as String,
          embedding: _floats(row['embedding']),
          visual: _floats(row['visual']),
          taken: DateTime.parse(row['taken'] as String),
          screenshot: row['screenshot'] == true,
          contentHash: row['hash'] as String?,
        ),
    ];
    final index = <String, int>{};
    for (var i = 0; i < photos.length; i++) {
      index[photos[i].id] = i;
    }
    final reference = (data['reference'] as List? ?? const [])
        .map((group) => (group as List).cast<String>())
        .toList();
    final truePairs = <String>{};
    for (final group in reference) {
      final ids = <int>[];
      for (final id in group) {
        final i = index[id];
        if (i == null) {
          stderr.writeln('Bỏ qua id không có trong dump: $id');
          continue;
        }
        ids.add(i);
      }
      for (var p = 0; p < ids.length; p++) {
        for (var q = p + 1; q < ids.length; q++) {
          truePairs.add(_key(ids[p], ids[q]));
        }
      }
    }
    return _Dataset(photos, truePairs, reference.length);
  }

  _Score score(GroupingConfig config) {
    final groups = groupPhotos(photos, config: config);
    final predicted = <String>{};
    for (final group in groups) {
      for (var p = 0; p < group.length; p++) {
        for (var q = p + 1; q < group.length; q++) {
          predicted.add(_key(group[p], group[q]));
        }
      }
    }
    var truePositive = 0;
    for (final pair in predicted) {
      if (truePairs.contains(pair)) truePositive++;
    }
    return _Score(
      groups: groups.length,
      truePositive: truePositive,
      falsePositive: predicted.length - truePositive,
      falseNegative: truePairs.length - truePositive,
    );
  }

  static String _key(int a, int b) => a < b ? '$a-$b' : '$b-$a';

  static Float32List _floats(Object? value) => Float32List.fromList([
    for (final x in (value as List).cast<num>()) x.toDouble(),
  ]);
}
