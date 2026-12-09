// Màn hình thử nghiệm đầu tiên, giữ lại làm công cụ chẩn đoán: bảng ngưỡng
// chỉnh tay, hộp "Ảnh gần nhất" xem vì sao hai ảnh không cùng nhóm, và bảng số
// liệu tự kiểm tra. Vào từ Cài đặt > Nâng cao.
//
// Nó chạy pipeline riêng của nó chứ không qua ScanService, nên dùng để đối
// chiếu khi nghi dịch vụ mới gom khác màn hình cũ.
import 'dart:io' show Platform;
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../core/dino_engine.dart';
import '../../core/feature_cache.dart';
import '../../core/grouping.dart';
import '../../core/scanner/scan_session.dart' show isScreenshotAsset;
import '../../theme/app_theme.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key, this.onCompleted});

  final VoidCallback? onCompleted;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  static const _vision = MethodChannel('cleanify_new/vision');
  bool scanning = false;
  int done = 0;
  int total = 0;
  String status = '';
  List<List<AssetEntity>> groups = [];
  List<AssetEntity> ungrouped = [];
  int unreadable = 0;
  int noVisual = 0;
  int reused = 0;
  String backend = '';
  ScanReport? report;

  /// Số ảnh của lần gom đã hiển thị, để kết quả cũ không ghi đè kết quả mới.
  int _appliedCount = 0;
  bool _regrouping = false;

  /// Đặc trưng của lần quét gần nhất, giữ lại để gom lại mà không quét lại.
  List<PhotoFeatures> _features = [];
  List<AssetEntity> _analyzed = [];

  double _sessionCosine = 0.73;
  double _anyTimeCosine = 0.94;
  double _memberFloor = 0.65;
  double _meanGuard = 0.55;
  double _visionLimit = 1.10;
  bool _useVision = true;
  Duration _gap = const Duration(seconds: 15);

  /// Luật gom: nối hai ảnh liền nhau về thời gian khi đủ giống, và nối bất kể
  /// thời gian khi gần như trùng.
  GroupingConfig get _config => GroupingConfig(
    sessionGap: _gap,
    sessionCosine: _sessionCosine,
    anyTimeCosine: _anyTimeCosine,
    screenshotCosine: _anyTimeCosine,
    memberFloor: _memberFloor,
    meanGuard: _meanGuard,
    useVisionGate: _useVision,
    visionLimit: _visionLimit,
  );

  /// Hiển thị kết quả của một lần gom. [source] là danh sách ảnh đã phân tích
  /// ứng với lần gom đó, nên chỉ số trong [partitions] luôn khớp.
  void _publish(
    List<List<int>> partitions,
    List<AssetEntity> source,
    int count,
  ) {
    if (!mounted || count < _appliedCount) return;
    _appliedCount = count;
    final next = [
      for (final group in partitions) [for (final i in group) source[i]],
    ];
    final groupedIds = next.expand((group) => group).map((a) => a.id).toSet();
    setState(() {
      groups = next;
      ungrouped = [
        for (final asset in source)
          if (!groupedIds.contains(asset.id)) asset,
      ];
    });
  }

  Future<void> _regroup(
    List<PhotoFeatures> features,
    List<AssetEntity> accepted,
  ) async {
    final snapshot = List.of(features);
    final source = List.of(accepted);
    final config = _config; // lấy ra trước: closure không được giữ State
    final result = await Isolate.run(
      () => groupPhotosWithReport(snapshot, config: config),
    );
    if (snapshot.length >= _appliedCount) {
      _features = snapshot;
      _analyzed = source;
      report = result.report;
    }
    _publish(result.groups, source, snapshot.length);
  }

  /// Gom lại trên đặc trưng đã quét, dùng ngưỡng hiện tại.
  Future<void> _regroupStored() async {
    if (_regrouping || _features.length < 2) return;
    setState(() {
      _regrouping = true;
      status = 'Đang gom lại';
    });
    try {
      _appliedCount = 0;
      await _regroup(_features, _analyzed);
      if (mounted) setState(() => status = 'Đã gom lại với ngưỡng mới');
    } catch (e) {
      if (mounted) setState(() => status = e.toString());
    } finally {
      _regrouping = false;
      if (mounted) setState(() {});
    }
  }

  /// Ba ảnh gần nhất của một ảnh, kèm con số của từng điều kiện. Đây là cách
  /// xem vì sao một cặp ảnh trùng lại không được gom.
  Future<void> _showNeighbours(AssetEntity asset) async {
    final target = _features.indexWhere((f) => f.id == asset.id);
    if (target < 0) return;
    final config = _config;
    final rows = _nearest(_features, target);
    final theme = Theme.of(context);
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ảnh gần nhất', style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Ngưỡng: ảnh liền nhau ≥'
                ' ${_sessionCosine.toStringAsFixed(2)} trong'
                ' ${_gap.inSeconds} giây, hoặc bất kể lúc nào ≥'
                ' ${_anyTimeCosine.toStringAsFixed(2)}. Nối chuỗi chỉ xét hai'
                ' ảnh liền nhau về thời gian, nên một cặp đạt ngưỡng vẫn có thể'
                ' không cùng nhóm.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              for (final row in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Thumb(_analyzed[row.index]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'cosine ${row.cosine.toStringAsFixed(3)}'
                              ' · vision ${row.visual.toStringAsFixed(3)}',
                            ),
                            Text('cách ${_gapText(row.gap)}'),
                            const SizedBox(height: 4),
                            Text(
                              _verdict(
                                _features[target],
                                _features[row.index],
                                row,
                                config,
                              ),
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Gom lại trên số ảnh đã đọc được tới lúc này, chạy song song với việc đọc
  /// tiếp. Mỗi lúc chỉ có một lần gom, nên bước quét không bị dồn việc.
  void _scheduleRegroup(
    List<PhotoFeatures> features,
    List<AssetEntity> accepted,
  ) {
    if (_regrouping || features.length < 2) return;
    if (features.length <= _appliedCount) return; // chưa có ảnh mới nào
    _regrouping = true;
    _regroup(
      features,
      accepted,
    ).catchError((Object _) {}).whenComplete(() => _regrouping = false);
  }

  Future<void> scan() async {
    if (scanning || _regrouping) return;
    setState(() {
      scanning = true;
      done = 0;
      total = 0;
      status = 'Đang xin quyền truy cập ảnh';
      groups = [];
      ungrouped = [];
      unreadable = 0;
      noVisual = 0;
      reused = 0;
      report = null;
      _appliedCount = 0;
    });
    _Thumb.clearCache();
    DinoEmbedder? model;
    try {
      final permission = await PhotoManager.requestPermissionExtend();
      if (!permission.hasAccess) {
        throw StateError('Cần cấp quyền đọc ảnh trong phần Cài đặt.');
      }
      // `limited` cũng là hasAccess: quét chạy nhưng chỉ trên tập ảnh đã chọn.
      final hanChe = permission == PermissionState.limited;
      final albums = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        onlyAll: true,
        // PHẢI khai thứ tự, dù mình không quan tâm sắp xếp thế nào.
        //
        // `FilterOptionGroup.orders` mặc định là danh sách RỖNG. Phía Android
        // của photo_manager vẫn ghép chuỗi "ORDER BY" vào câu truy vấn rồi mới
        // nối LIMIT/OFFSET, nên khi orders rỗng nó sinh ra
        //     ... ORDER BY LIMIT 332 OFFSET 0
        // SQLite từ chối ngay: near "LIMIT": syntax error. Máy nào dính thì
        // getAssetListRange ném PlatformException và lần quét chết từ đầu.
        // Bản vá upstream chưa ra, 3.12.0 vẫn còn lỗi, nên tự khai ở đây.
        filterOption: FilterOptionGroup(
          orders: [
            const OrderOption(type: OrderOptionType.createDate, asc: false),
          ],
        ),
      );
      if (albums.isEmpty) {
        if (mounted) setState(() => status = 'Không tìm thấy ảnh.');
        return;
      }
      final count = await albums.first.assetCountAsync;
      if (count > 2000) {
        throw StateError(
          'Thư viện có $count ảnh. Bản thử nghiệm hiện hỗ trợ tối đa 2.000 ảnh.',
        );
      }
      final assets = await albums.first.getAssetListRange(start: 0, end: count);
      if (mounted) {
        setState(() {
          total = assets.length;
          status = 'Đang đọc mô hình';
        });
      }
      model = DinoEmbedder(useDinoV2: true);
      await model.load();
      final loaded = model;
      if (mounted) setState(() => backend = loaded.backend);
      final features = <PhotoFeatures>[];
      final accepted = <AssetEntity>[];
      final cache = await FeatureCache.open();
      const batchSize = 4;
      for (var start = 0; start < assets.length; start += batchSize) {
        if (!mounted) return;
        final batch = assets.skip(start).take(batchSize).toList();

        // Ảnh đã có trong bộ nhớ đệm thì khỏi chạy model lần nữa.
        final pending = <AssetEntity>[];
        for (final asset in batch) {
          final saved = cache.get(asset.id);
          if (saved == null) {
            pending.add(asset);
            continue;
          }
          accepted.add(asset);
          features.add(saved);
          reused++;
        }

        if (pending.isNotEmpty) {
          // Feature print là API của Apple Vision; Android không có.
          Map<String, Uint8List> rawVision = const {};
          if (Platform.isIOS) {
            try {
              rawVision =
                  await _vision.invokeMapMethod<String, Uint8List>(
                    'featurePrints',
                    pending.map((a) => a.id).toList(),
                  ) ??
                  const {};
            } on PlatformException {
              rawVision = const {};
            } on MissingPluginException {
              rawVision = const {};
            }
          }
          // Ảnh cho DINOv2: cắt giữa thành vuông (fill) thay vì co méo tỉ lệ,
          // và lấy bản chất lượng cao thay vì bản tạm của opportunistic.
          final bytes = await Future.wait(
            pending.map(
              (a) => a.thumbnailDataWithOption(
                Platform.isIOS
                    ? ThumbnailOption.ios(
                        size: const ThumbnailSize(dinoSize, dinoSize),
                        quality: 100,
                        deliveryMode: DeliveryMode.highQualityFormat,
                        resizeMode: ResizeMode.exact,
                        resizeContentMode: ResizeContentMode.fill,
                      )
                    // Android không cắt giữa được ở tầng này; dinoPreprocess cắt.
                    : ThumbnailOption(
                        size: const ThumbnailSize(dinoSize * 2, dinoSize * 2),
                        quality: 100,
                      ),
              ),
            ),
          );
          final inputs = await dinoPreprocessBatch(
            bytes,
            kho: [
              for (final a in pending)
                (w: a.width, h: a.height, orientation: a.orientation),
            ],
          );
          final valid = <int>[
            for (var i = 0; i < pending.length; i++)
              if (inputs[i].input != null) i,
          ];
          if (valid.isNotEmpty) {
            final vectors = await model.embed([
              for (final i in valid) inputs[i].input!,
            ]);
            for (var k = 0; k < valid.length; k++) {
              final i = valid[k];
              final asset = pending[i];
              // Thiếu feature print thì vẫn nhận ảnh, gom bằng cosine.
              final data = rawVision[asset.id];
              var visual = Float32List(0);
              if (data != null && data.lengthInBytes % 4 == 0) {
                final view = ByteData.sublistView(data);
                visual = Float32List(data.lengthInBytes ~/ 4);
                for (var j = 0; j < visual.length; j++) {
                  visual[j] = view.getFloat32(j * 4, Endian.little);
                }
              } else {
                noVisual++;
              }
              final item = PhotoFeatures(
                id: asset.id,
                embedding: vectors[k],
                visual: visual,
                taken: asset.createDateTime,
                screenshot: isScreenshotAsset(asset),
                perceptualHash: inputs[i].hash,
              );
              accepted.add(asset);
              features.add(item);
              cache.put(item);
            }
          }
        }

        if (mounted) {
          setState(() {
            done = start + batch.length;
            unreadable = done - accepted.length;
            status = 'Đang phân tích ảnh';
          });
        }
        _scheduleRegroup(features, accepted);
      }
      cache.retain(assets.map((a) => a.id).toSet());
      await cache.save();
      if (mounted) setState(() => status = 'Đang gom nhóm lần cuối');
      await _regroup(features, accepted);
      if (mounted) {
        setState(() {
          unreadable = assets.length - accepted.length;
          status = hanChe
              ? 'Hoàn tất — quyền hạn chế, chỉ gồm ảnh đã chọn'
              : 'Hoàn tất phân tích';
        });
        widget.onCompleted?.call();
      }
    } catch (e) {
      if (mounted) {
        setState(() => status = e.toString().replaceFirst('Bad state: ', ''));
      }
    } finally {
      await model?.close();
      if (mounted) setState(() => scanning = false);
    }
  }

  /// Số liệu tự kiểm tra, gấp lại được: chỗ đầu tiên cần xem khi gom sai.
  Widget _selfCheck(BuildContext context, ScanReport data) {
    final theme = Theme.of(context);
    final vision = <String>[];
    final p50 = data.visualP50;
    final p90 = data.visualP90;
    if (p50 != null) vision.add('p50 ${p50.toStringAsFixed(3)}');
    if (p90 != null) vision.add('p90 ${p90.toStringAsFixed(3)}');

    var pairLine =
        '${data.nearDuplicatePairs} cặp gần như trùng'
        ' · ${data.sessionLinks} mối nối theo chuỗi thời gian';
    if (vision.isNotEmpty) {
      pairLine = '$pairLine · vision ${vision.join(' · ')}';
    }
    final cosineLine =
        'cosine cặp ngẫu nhiên: TB ${data.meanCosine.toStringAsFixed(3)}'
        ' · p95 ${data.p95Cosine.toStringAsFixed(3)}'
        ' (ảnh khác nhau thường 0,03 tới 0,28)';

    return _Panel(
      title: 'Tự kiểm tra',
      summary: data.featuresLookBroken
          ? 'đặc trưng có vẻ sai'
          : 'cosine nền ${data.meanCosine.toStringAsFixed(2)}'
                ' · ${data.sessionLinks} mối nối',
      warning: data.featuresLookBroken
          ? 'Cosine giữa các cặp ngẫu nhiên quá cao: đặc trưng ảnh đang sai,'
                ' đổi ngưỡng sẽ không cứu được.'
          : null,
      children: [
        Text(cosineLine, style: theme.textTheme.bodySmall),
        Text(pairLine, style: theme.textTheme.bodySmall),
      ],
    );
  }

  /// Áp một mức chặt lỏng có sẵn rồi gom lại ngay.
  void _applyPreset(_Preset preset) {
    setState(() {
      _sessionCosine = preset.cosine;
      _gap = preset.gap;
      _meanGuard = preset.mean;
      _anyTimeCosine = preset.anyTime;
      _memberFloor = preset.floor;
    });
    _regroupStored();
  }

  /// Hộp ngưỡng, gấp lại được để nhường chỗ cho danh sách nhóm.
  Widget _thresholdPanel(BuildContext context) => _Panel(
    title: 'Ngưỡng gom',
    summary:
        'liền nhau ≥ ${_sessionCosine.toStringAsFixed(2)}'
        ' trong ${_gap.inSeconds} giây'
        ' · bất kể lúc nào ≥ ${_anyTimeCosine.toStringAsFixed(2)}',
    children: [
      const Text(
        'Giữ nguyên ảnh đã quét, chỉ gom lại. Nhấn giữ một ảnh để xem con số'
        ' của ba ảnh gần nhất.',
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Wrap(
          spacing: 8,
          children: [
            for (final preset in _presets)
              ActionChip(
                label: Text(preset.label),
                onPressed: _regrouping ? null : () => _applyPreset(preset),
              ),
          ],
        ),
      ),
      Row(
        children: [
          SizedBox(
            width: 150,
            child: Text('ảnh liền nhau ≥ ${_sessionCosine.toStringAsFixed(2)}'),
          ),
          Expanded(
            child: Slider(
              value: _sessionCosine,
              min: 0.4,
              max: 0.95,
              divisions: 55,
              onChanged: (v) => setState(() => _sessionCosine = v),
            ),
          ),
        ],
      ),
      Row(
        children: [
          SizedBox(
            width: 150,
            child: Text(
              'bất kể lúc nào ≥ ${_anyTimeCosine.toStringAsFixed(2)}',
            ),
          ),
          Expanded(
            child: Slider(
              value: _anyTimeCosine,
              min: 0.8,
              max: 1,
              divisions: 20,
              onChanged: (v) => setState(() => _anyTimeCosine = v),
            ),
          ),
        ],
      ),
      Row(
        children: [
          SizedBox(
            width: 150,
            child: Text(
              'giống ảnh đại diện ≥ ${_memberFloor.toStringAsFixed(2)}',
            ),
          ),
          Expanded(
            child: Slider(
              value: _memberFloor,
              min: 0,
              max: 0.9,
              divisions: 18,
              onChanged: (v) => setState(() => _memberFloor = v),
            ),
          ),
        ],
      ),
      Wrap(
        spacing: 8,
        children: [
          for (final option in _gapOptions)
            ChoiceChip(
              label: Text(option.label),
              selected: _gap == option.value,
              onSelected: (_) => setState(() => _gap = option.value),
            ),
        ],
      ),
      SwitchListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: const Text('Bắt buộc khoảng cách Vision'),
        subtitle: Text('ngưỡng ${_visionLimit.toStringAsFixed(2)}'),
        value: _useVision,
        onChanged: (v) => setState(() => _useVision = v),
      ),
      if (_useVision)
        Slider(
          value: _visionLimit,
          min: 0.05,
          max: 5,
          divisions: 99,
          onChanged: (v) => setState(() => _visionLimit = v),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton.tonal(
          onPressed: _regrouping ? null : _regroupStored,
          child: Text(_regrouping ? 'Đang gom lại' : 'Gom lại'),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        key: const PageStorageKey('scan-results'),
        primary: false,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Nhóm ảnh', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 20),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report == null
                                ? 'Tìm ảnh gần giống'
                                : '${groups.length} nhóm ảnh',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            report == null
                                ? 'Quét thư viện để tìm những ảnh có nội dung tương tự.'
                                : 'Mở từng nhóm để xem và so sánh ảnh.',
                            style: TextStyle(color: context.appColors.text3),
                          ),
                          if (status.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              total > 0 && scanning
                                  ? '$status · $done/$total ảnh'
                                  : status,
                            ),
                          ],
                          if (scanning) ...[
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: total > 0
                                  ? (done / total).clamp(0.0, 1.0)
                                  : null,
                            ),
                            if (groups.isNotEmpty)
                              Text('Đã tìm thấy ${groups.length} nhóm'),
                          ] else ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: _regrouping ? null : scan,
                                icon: const Icon(
                                  Icons.document_scanner_outlined,
                                ),
                                label: Text(
                                  report == null
                                      ? 'Quét thư viện ảnh'
                                      : 'Quét lại',
                                ),
                              ),
                            ),
                          ],
                          if (unreadable > 0)
                            Text('$unreadable ảnh chưa phân tích được.'),
                          if (noVisual > 0)
                            Text(
                              '$noVisual ảnh không có feature print, gom bằng cosine.',
                            ),
                          if (reused > 0)
                            Text('$reused ảnh được lấy từ bộ nhớ đệm.'),
                          if (backend.isNotEmpty && scanning)
                            Text('Model chạy trên $backend.'),
                          if (!scanning && report != null)
                            _selfCheck(context, report!),
                          if (!scanning && _features.length >= 2)
                            _thresholdPanel(context),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverList.builder(
            itemCount: groups.length + (ungrouped.isEmpty ? 0 : 1),
            itemBuilder: (context, index) => index < groups.length
                ? _GroupCard(
                    key: ValueKey('nhom-${groups[index].first.id}'),
                    number: index + 1,
                    assets: groups[index],
                    onInspect: _showNeighbours,
                  )
                : _GroupCard(
                    key: const ValueKey('chua-xep-nhom'),
                    number: null,
                    assets: ungrouped,
                    onInspect: _showNeighbours,
                  ),
          ),
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    super.key,
    required this.number,
    required this.assets,
    required this.onInspect,
  });
  final int? number;
  final List<AssetEntity> assets;
  final Future<void> Function(AssetEntity asset) onInspect;

  String get _title => number == null ? 'Ảnh chưa xếp nhóm' : 'Nhóm $number';

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      minTileHeight: 84,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: SizedBox(width: 54, height: 54, child: _Thumb(assets.first)),
      title: Text(_title),
      subtitle: Text('${assets.length} ảnh'),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => _GroupDetail(
              title: _title,
              assets: assets,
              onInspect: onInspect,
            ),
          ),
        );
      },
    ),
  );
}

class _GroupDetail extends StatefulWidget {
  const _GroupDetail({
    required this.title,
    required this.assets,
    required this.onInspect,
  });

  final String title;
  final List<AssetEntity> assets;
  final Future<void> Function(AssetEntity asset) onInspect;

  @override
  State<_GroupDetail> createState() => _GroupDetailState();
}

class _GroupDetailState extends State<_GroupDetail> {
  int _selected = 0;
  late Future<Uint8List?> _preview = _loadPreview();

  AssetEntity get _asset => widget.assets[_selected];

  Future<Uint8List?> _loadPreview() =>
      _asset.thumbnailDataWithSize(const ThumbnailSize(1200, 1200));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              'Ảnh ${_selected + 1} / ${widget.assets.length}',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: ColoredBox(
                  color: context.appColors.surfaceAlt,
                  child: FutureBuilder<Uint8List?>(
                    key: ValueKey(_asset.id),
                    future: _preview,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final bytes = snapshot.data;
                      if (bytes == null) {
                        return const Center(child: Text('Không tải được ảnh'));
                      }
                      return InteractiveViewer(
                        child: Image.memory(bytes, fit: BoxFit.contain),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.assets.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) => Semantics(
                  label: 'Ảnh ${index + 1}',
                  button: true,
                  selected: index == _selected,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      if (_selected == index) return;
                      setState(() {
                        _selected = index;
                        _preview = _loadPreview();
                      });
                    },
                    child: Container(
                      width: 76,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: index == _selected
                              ? theme.colorScheme.primary
                              : context.appColors.line,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _Thumb(widget.assets[index]),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => widget.onInspect(_asset),
              icon: const Icon(Icons.compare_outlined),
              label: const Text('Kiểm tra ảnh tương tự'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hộp gấp lại được: nhấn tiêu đề để mở hoặc đóng.
class _Panel extends StatefulWidget {
  const _Panel({
    required this.title,
    required this.children,
    this.summary,
    this.warning,
  });
  final String title;
  final String? summary;
  final String? warning;
  final List<Widget> children;

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = widget.summary;
    final warning = widget.warning;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.title, style: theme.textTheme.titleSmall),
                        if (summary != null && !_open)
                          Text(summary, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Icon(_open ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
          ),
          if (warning != null)
            Text(
              warning,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          if (_open) ...widget.children,
        ],
      ),
    );
  }
}

const _gapOptions = <({String label, Duration value})>[
  (label: '3 giây', value: Duration(seconds: 3)),
  (label: '5 giây', value: Duration(seconds: 5)),
  (label: '15 giây', value: Duration(seconds: 15)),
  (label: '30 giây', value: Duration(seconds: 30)),
  (label: '2 phút', value: Duration(minutes: 2)),
];

typedef _Preset = ({
  String label,
  double cosine,
  Duration gap,
  double mean,
  double anyTime,
  double floor,
});

/// Ba mức chặt lỏng. Gom dư nguy hiểm hơn gom thiếu nên mức mặc định là Vừa,
/// còn Chặt dành cho lúc định xóa thật.
const _presets = <_Preset>[
  (
    label: 'Chặt',
    cosine: 0.80,
    gap: Duration(seconds: 5),
    mean: 0.65,
    anyTime: 0.97,
    floor: 0.70,
  ),
  (
    label: 'Vừa',
    cosine: 0.73,
    gap: Duration(seconds: 15),
    mean: 0.55,
    anyTime: 0.94,
    floor: 0.65,
  ),
  (
    label: 'Lỏng',
    cosine: 0.60,
    gap: Duration(seconds: 30),
    mean: 0.50,
    anyTime: 0.90,
    floor: 0.45,
  ),
];

class _Neighbour {
  const _Neighbour(this.index, this.cosine, this.visual, this.gap);
  final int index;
  final double cosine;
  final double visual;
  final Duration gap;
}

/// Các ảnh giống nhất với ảnh thứ [target], xếp theo cosine giảm dần.
List<_Neighbour> _nearest(
  List<PhotoFeatures> photos,
  int target, {
  int take = 3,
}) {
  final a = photos[target];
  final rows = <_Neighbour>[];
  for (var i = 0; i < photos.length; i++) {
    if (i == target) continue;
    final b = photos[i];
    rows.add(
      _Neighbour(
        i,
        embeddingCosine(a.embedding, b.embedding),
        visualDistance(a.visual, b.visual),
        a.taken.difference(b.taken).abs(),
      ),
    );
  }
  rows.sort((x, y) => y.cosine.compareTo(x.cosine));
  return rows.take(take).toList();
}

/// Điều kiện nào đang chặn cặp ảnh này, theo ngưỡng [config].
String _verdict(
  PhotoFeatures a,
  PhotoFeatures b,
  _Neighbour row,
  GroupingConfig config,
) {
  final hash = a.contentHash;
  if (hash != null && hash.isNotEmpty && hash == b.contentHash) {
    return 'trùng từng byte';
  }
  if (a.screenshot != b.screenshot) return 'khác loại ảnh';
  if (a.screenshot) {
    return row.cosine >= config.screenshotCosine
        ? 'đạt: ảnh màn hình gần như trùng'
        : 'bị chặn: ảnh màn hình cần cosine ≥'
              ' ${config.screenshotCosine.toStringAsFixed(2)},'
              ' còn thiếu'
              ' ${(config.screenshotCosine - row.cosine).toStringAsFixed(3)}';
  }
  if (row.cosine >= config.anyTimeCosine) {
    return 'đạt: gần như trùng nên nối bất kể thời gian';
  }
  final blocked = <String>[];
  if (row.cosine < config.sessionCosine) {
    blocked.add(
      'cosine thiếu ${(config.sessionCosine - row.cosine).toStringAsFixed(3)}',
    );
  }
  if (row.gap > config.sessionGap) {
    blocked.add('chụp cách nhau quá ${config.sessionGap.inSeconds} giây');
  }
  if (config.useVisionGate && row.visual > config.visionLimit) {
    blocked.add(
      'vision vượt ${(row.visual - config.visionLimit).toStringAsFixed(3)}',
    );
  }
  if (blocked.isNotEmpty) return 'bị chặn: ${blocked.join(' · ')}';
  return 'đạt điều kiện nối chuỗi, nếu hai ảnh liền nhau về thời gian';
}

String _gapText(Duration gap) {
  if (gap.inSeconds < 60) return '${gap.inSeconds} giây';
  if (gap.inMinutes < 60) return '${gap.inMinutes} phút';
  if (gap.inHours < 48) return '${gap.inHours} giờ';
  return '${gap.inDays} ngày';
}

/// Ảnh nhỏ trong lưới, có cache theo id.
///
/// Trong lúc quét, danh sách nhóm được vẽ lại mỗi lần có kết quả gom mới. Nếu
/// gọi lại PhotoKit ở mỗi lần build thì ảnh sẽ nháy liên tục, nên future được
/// giữ lại theo id ảnh.
class _Thumb extends StatelessWidget {
  const _Thumb(this.asset);
  final AssetEntity asset;

  static final _cache = <String, Future<Uint8List?>>{};
  static const _cacheLimit = 400;

  static Future<Uint8List?> _load(AssetEntity asset) {
    final cached = _cache[asset.id];
    if (cached != null) return cached;
    if (_cache.length >= _cacheLimit) _cache.remove(_cache.keys.first);
    final future = asset.thumbnailDataWithSize(const ThumbnailSize(240, 240));
    _cache[asset.id] = future;
    return future;
  }

  static void clearCache() => _cache.clear();

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
    future: _load(asset),
    builder: (context, snapshot) => ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: snapshot.data == null
          ? Container(
              width: 110,
              height: 120,
              color: context.appColors.surfaceAlt,
              child: const Center(child: Icon(Icons.image_outlined, size: 18)),
            )
          : Image.memory(
              snapshot.data!,
              width: 110,
              height: 120,
              fit: BoxFit.cover,
            ),
    ),
  );
}
