import 'package:flutter/material.dart';

import '../../theme/app_icon.dart';
import '../../theme/app_icons.dart';
import '../../theme/pastel_scheme.dart';
import '../../theme/app_theme.dart';
import '../../theme/tick_dial.dart';
import '../shell/app_dock.dart';

/// Trạng thái của trang chủ. Vòng vạch đổi ý nghĩa theo từng trạng thái:
/// chưa quét thì nó là dung lượng máy, đang quét thì là tiến độ, xong thì là
/// phần thư viện nằm trong nhóm trùng.
enum HomePhase { idle, scanning, done }

/// Mọi số trang chủ cần. Không có gì ở đây phụ thuộc lõi gom ảnh, nên trang này
/// dựng và sửa được mà không cần chạy quét.
@immutable
class HomeData {
  const HomeData({
    this.phase = HomePhase.idle,
    this.photos = 0,
    this.videos = 0,
    this.usedBytes = 0,
    this.totalBytes = 0,
    this.scanned = 0,
    this.groupsFound = 0,
    this.etaText,
    this.stage = 0,
    this.backend,
    this.groups = 0,
    this.groupedPhotos = 0,
    this.exactDuplicates = 0,
    this.reclaimableBytes = 0,
    this.lastScan,
    this.reused = 0,
    this.exactDuplicateBytes = 0,
    this.limitedAccess = false,
  });

  final HomePhase phase;

  /// Thư viện.
  final int photos, videos;

  /// Dung lượng máy.
  final int usedBytes, totalBytes;

  /// Khi đang quét.
  final int scanned, groupsFound;
  final String? etaText;

  /// 0 đọc thư viện, 1 tính đặc trưng, 2 gom nhóm.
  final int stage;

  /// Nhánh tăng tốc đang dùng ("Core ML" / "CPU"), hiện cạnh bước tính đặc trưng.
  final String? backend;

  /// Khi đã có kết quả.
  final int groups, groupedPhotos, exactDuplicates, reclaimableBytes;

  /// Byte thu hồi được riêng từ nhóm trùng từng byte — phần "Dọn nhanh" xóa.
  final int exactDuplicateBytes;

  final DateTime? lastScan;

  /// Số ảnh lần quét vừa rồi lấy thẳng từ bộ nhớ đệm, không chạy lại mô hình.
  final int reused;

  /// Quyền ảnh hạn chế (xem [ScanService.quyenHanChe]): [photos] và mọi con số
  /// dẫn xuất chỉ là tập ảnh người dùng đã chọn, không phải cả thư viện.
  final bool limitedAccess;

  int get freeBytes => (totalBytes - usedBytes).clamp(0, totalBytes).toInt();

  double get usedFraction => totalBytes <= 0 ? 0 : usedBytes / totalBytes;

  double get scanFraction =>
      photos <= 0 ? 0 : (scanned / photos).clamp(0.0, 1.0).toDouble();

  double get groupedFraction =>
      photos <= 0 ? 0 : (groupedPhotos / photos).clamp(0.0, 1.0).toDouble();
}

/// Dấu chấm phân nhóm nghìn kiểu Việt: 1018 -> "1.018".
String _soNguyen(int n) {
  final s = n.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return (n < 0 ? '-' : '') + b.toString();
}

/// Dung lượng với dấu phẩy thập phân: 12,1 GB.
String _dungLuong(int bytes, {int chuSo = 1}) {
  const gb = 1024 * 1024 * 1024;
  const mb = 1024 * 1024;
  if (bytes >= gb) {
    return '${(bytes / gb).toStringAsFixed(chuSo).replaceAll('.', ',')} GB';
  }
  return '${(bytes / mb).toStringAsFixed(0)} MB';
}

String _chiSo(int bytes, {int chuSo = 1}) =>
    (bytes / (1024 * 1024 * 1024)).toStringAsFixed(chuSo).replaceAll('.', ',');

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.data,
    this.hasPhotoAccess = true,
    this.onScan,
    this.onPause,
    this.onCancel,
    this.onOpenResults,
    this.onQuickClean,
    this.onSettings,
    this.khuNhom,
  });

  final HomeData data;

  /// Danh sách nhóm hiện dần, do tầng gọi dựng (trang này không biết gì về lõi).
  final Widget? khuNhom;
  final bool hasPhotoAccess;
  final VoidCallback? onScan;
  final VoidCallback? onPause;
  final VoidCallback? onCancel;
  final VoidCallback? onOpenResults;
  final VoidCallback? onQuickClean;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    final x = PastelScheme.of(context);
    // Phải là Scaffold, không phải Container: trang này nằm trong một Stack nên
    // Container chỉ cao bằng nội dung, phần dưới lộ nền đen mặc định của app.
    // Padding đáy chừa chỗ cho dock, nếu không dock đè lên dòng cuối.
    return Scaffold(
      backgroundColor: x.page,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          primary: false,
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            DockShell.reserve(context) + 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(data: data, onSettings: onSettings),
              const SizedBox(height: 28),
              Text(
                data.phase == HomePhase.scanning
                    ? 'Đang sắp xếp thư viện…'
                    : data.phase == HomePhase.done
                    ? 'Thư viện gọn hơn.\nThêm chỗ cho kỷ niệm.'
                    : 'Giữ kỷ niệm.\nDọn những bản thừa.',
                style: TextStyle(
                  fontSize: 30,
                  height: 1.18,
                  letterSpacing: -1,
                  fontWeight: FontWeight.w800,
                  color: x.ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Tìm ảnh trùng và gần giống trong thư viện của bạn.',
                style: TextStyle(fontSize: 14, height: 1.5, color: x.mute),
              ),
              const SizedBox(height: 24),
              _HeroCard(
                data: data,
                onRescan: data.phase == HomePhase.done ? onScan : null,
                hasPhotoAccess: hasPhotoAccess,
                onScan: onScan,
                onOpenResults: onOpenResults,
                onQuickClean: onQuickClean,
              ),
              if (data.phase == HomePhase.scanning) ...[
                const SizedBox(height: 14),
                _ScanControls(onPause: onPause, onCancel: onCancel),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'Quét chạy tiếp khi bạn rời app. Xong sẽ báo.',
                    style: TextStyle(fontSize: 13, color: x.mute),
                  ),
                ),
              ],
              if (data.phase == HomePhase.done) ...[
                const SizedBox(height: 14),
                _AfterCleanCard(data: data),
              ],
              if (data.phase == HomePhase.idle) ...[
                const SizedBox(height: 24),
                Text(
                  'THƯ VIỆN CỦA BẠN',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w700,
                    color: x.mute,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _LibraryTile(
                        icon: Icons.photo_library_outlined,
                        label: 'Ảnh',
                        value: _soNguyen(data.photos),
                        bg: x.limeBg,
                        fg: x.limeText,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _LibraryTile(
                        icon: Icons.videocam_outlined,
                        label: 'Video',
                        value: _soNguyen(data.videos),
                        bg: x.blueBg,
                        fg: x.blueText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 18,
                      color: x.accent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Bạn luôn được xem và chọn ảnh trước khi xóa.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: x.mute,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (data.phase != HomePhase.scanning) ...[
                const SizedBox(height: 14),
                // Nút quét lại nằm trong thẻ, không đặt thêm ở đây: hai nút
                // cùng một việc cạnh nhau chỉ làm người dùng phải chọn.
                _LastScanRow(when: data.lastScan, reused: data.reused),
              ],
              if (khuNhom != null && data.phase != HomePhase.idle) ...[
                const SizedBox(height: 18),
                khuNhom!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.data, this.onSettings});
  final HomeData data;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    final x = PastelScheme.of(context);
    return Row(
      children: [
        Image.asset(
          'assets/branding/cleanify-icon.png',
          width: 44,
          height: 44,
          excludeFromSemantics: true,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Cleanify',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: x.ink,
            ),
          ),
        ),
        if (data.phase == HomePhase.scanning)
          Container(
            height: 32,
            padding: const EdgeInsets.fromLTRB(10, 0, 12, 0),
            decoration: BoxDecoration(
              color: x.accent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: x.onAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  'Đang quét',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: x.onAccent,
                  ),
                ),
              ],
            ),
          )
        else if (onSettings != null)
          _RoundButton(
            icon: AppIcons.settingsOutlined,
            label: 'Cài đặt',
            onTap: onSettings,
          ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.label, this.onTap});
  final AppIconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final x = PastelScheme.of(context);
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: x.card,
            shape: BoxShape.circle,
            border: Border.all(color: x.line),
          ),
          child: Center(child: AppIcon(icon, size: 20, color: x.ink)),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.data,
    this.onRescan,
    required this.hasPhotoAccess,
    this.onScan,
    this.onOpenResults,
    this.onQuickClean,
  });
  final HomeData data;
  final VoidCallback? onRescan;
  final bool hasPhotoAccess;
  final VoidCallback? onScan;
  final VoidCallback? onOpenResults;
  final VoidCallback? onQuickClean;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [theme.colorScheme.surface, PastelScheme.of(context).limeBg],
        ),
        border: Border.all(color: context.appColors.line),
        boxShadow: [
          BoxShadow(
            color: PastelScheme.of(context).accent.withValues(alpha: 0.06),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          if (data.phase == HomePhase.idle) ...[
            Text('Dung lượng thiết bị', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
          ],
          _Dial(data: data),
          const SizedBox(height: 12),
          Text(
            _chuThich(data),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: context.appColors.text3),
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: context.appColors.line),
          const SizedBox(height: 18),
          ..._phanDuoi(context),
        ],
      ),
    );
  }

  String _chuThich(HomeData d) => switch (d.phase) {
    HomePhase.idle =>
      d.totalBytes == 0
          ? 'Chưa có dữ liệu dung lượng'
          : '${_chiSo(d.usedBytes)} / ${_chiSo(d.totalBytes)} GB đã dùng',
    HomePhase.scanning =>
      '${_soNguyen(d.scanned)} / ${_soNguyen(d.photos)} ảnh'
          '${d.groupsFound > 0 ? ' · đã tìm ${d.groupsFound} nhóm' : ''}',
    HomePhase.done =>
      '${d.groups} nhóm · ${_soNguyen(d.groupedPhotos)} / ${_soNguyen(d.photos)} ảnh trùng hoặc gần giống',
  };

  List<Widget> _phanDuoi(BuildContext context) {
    switch (data.phase) {
      case HomePhase.idle:
        return [
          _StatTrio(data: data, hasPhotoAccess: hasPhotoAccess),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.document_scanner_outlined),
              label: Text(
                hasPhotoAccess && data.photos > 0
                    ? 'Quét ${_soNguyen(data.photos)} ảnh'
                    : 'Quét thư viện ảnh',
              ),
              onPressed: onScan,
            ),
          ),
        ];
      case HomePhase.scanning:
        return [_StageList(data: data)];
      case HomePhase.done:
        return [
          _PrimaryButton(
            icon: AppIcons.layersOutlined,
            label: 'Xem ${data.groups} nhóm',
            onTap: onOpenResults,
          ),
          if (data.exactDuplicates > 0) ...[
            const SizedBox(height: 12),
            _SecondaryButton(
              label:
                  'Dọn nhanh ${_soNguyen(data.exactDuplicates)} ảnh trùng tuyệt đối'
                  '${data.exactDuplicateBytes > 0 ? ' · ${_chiSo(data.exactDuplicateBytes, chuSo: 2)} GB' : ''}',
              onTap: onQuickClean,
            ),
            const SizedBox(height: 12),
            Text(
              'Chỉ xóa ảnh trùng từng byte, giữ lại một bản.\n'
              'Ảnh gần giống luôn cần bạn tự chọn.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                height: 1.45,
                color: PastelScheme.of(context).mute,
              ),
            ),
          ],
          if (onRescan != null) ...[
            const SizedBox(height: 16),
            Container(height: 1, color: PastelScheme.of(context).line),
            _NutChu(
              icon: AppIcons.refreshRounded,
              label: 'Quét lại',
              onTap: onRescan,
            ),
          ],
        ];
    }
  }
}

class _Dial extends StatefulWidget {
  const _Dial({required this.data});
  final HomeData data;

  @override
  State<_Dial> createState() => _DialState();
}

class _DialState extends State<_Dial> with SingleTickerProviderStateMixin {
  /// Con sóng chạy quanh vòng lúc quét.
  ///
  /// Tiến độ thật chỉ nhảy mỗi lô 4 ảnh, mà một lô mất gần một giây, nên nếu
  /// chỉ vẽ tiến độ thì vòng đứng im từng quãng dài và trông như app treo.
  late final AnimationController _song = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  HomeData get data => widget.data;

  @override
  void initState() {
    super.initState();
    _capNhatSong();
  }

  @override
  void didUpdateWidget(covariant _Dial cu) {
    super.didUpdateWidget(cu);
    _capNhatSong();
  }

  void _capNhatSong() {
    final chay = data.phase == HomePhase.scanning;
    if (chay && !_song.isAnimating) {
      _song.repeat();
    } else if (!chay && _song.isAnimating) {
      _song.stop();
      _song.value = 0;
    }
  }

  @override
  void dispose() {
    _song.dispose();
    super.dispose();
  }

  double get _dich => switch (data.phase) {
    HomePhase.idle => data.usedFraction,
    HomePhase.scanning => data.scanFraction,
    HomePhase.done => data.groupedFraction,
  };

  @override
  Widget build(BuildContext context) {
    final x = PastelScheme.of(context);
    final scheme = Theme.of(context).colorScheme;
    final quet = data.phase == HomePhase.scanning;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        // Tiến độ trượt tới giá trị mới thay vì nhảy: mỗi lô 4 ảnh làm phần
        // đã chạy tăng vọt, không có bước đệm thì nhìn giật.
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: _dich.clamp(0.0, 1.0).toDouble()),
          duration: Duration(milliseconds: quet ? 650 : 420),
          curve: Curves.easeOutCubic,
          builder: (context, f, _) => AnimatedBuilder(
            animation: _song,
            builder: (context, _) => TickRing(
              parts: [(f, scheme.primary)],
              size: 196,
              track: x.track,
              sweep: quet ? _song.value : null,
              child: _giuaVong(context, f),
            ),
          ),
        ),
      ),
    );
  }

  Widget _giuaVong(BuildContext context, double f) {
    final x = PastelScheme.of(context);
    final soTo = TextStyle(
      fontSize: 46,
      fontWeight: FontWeight.w700,
      letterSpacing: -1.5,
      color: x.ink,
    );
    final donVi = TextStyle(
      fontSize: 19,
      fontWeight: FontWeight.w600,
      color: x.mute,
    );
    switch (data.phase) {
      case HomePhase.idle:
        if (data.totalBytes == 0) return Text('—', style: soTo);
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('${(f * 100).round()}', style: soTo),
            Text('%', style: donVi),
          ],
        );
      case HomePhase.scanning:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('${(f * 100).round()}', style: soTo),
                Text('%', style: donVi),
              ],
            ),
            if (data.etaText != null)
              Text(
                data.etaText!,
                style: TextStyle(fontSize: 13, color: x.mute),
              ),
          ],
        );
      case HomePhase.done:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(_chiSo(data.reclaimableBytes, chuSo: 2), style: soTo),
                const SizedBox(width: 3),
                Text('GB', style: donVi),
              ],
            ),
            Text('dọn được', style: TextStyle(fontSize: 13, color: x.mute)),
          ],
        );
    }
  }
}

class _StatTrio extends StatelessWidget {
  const _StatTrio({required this.data, required this.hasPhotoAccess});
  final HomeData data;
  final bool hasPhotoAccess;

  @override
  Widget build(BuildContext context) {
    final x = PastelScheme.of(context);
    Widget o(String nhan, String giaTri) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(nhan, style: TextStyle(fontSize: 12, color: x.mute)),
        const SizedBox(height: 3),
        Text(
          giaTri,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: x.ink,
          ),
        ),
      ],
    );
    final vach = Container(width: 1, height: 30, color: x.line);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: o('Ảnh', hasPhotoAccess ? _soNguyen(data.photos) : '—'),
          ),
          vach,
          const SizedBox(width: 8),
          Expanded(
            child: o('Video', hasPhotoAccess ? _soNguyen(data.videos) : '—'),
          ),
          vach,
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: o(
              'Còn trống',
              data.totalBytes > 0 ? _dungLuong(data.freeBytes) : '—',
            ),
          ),
        ],
      ),
    );
  }
}

class _StageList extends StatelessWidget {
  const _StageList({required this.data});
  final HomeData data;

  @override
  Widget build(BuildContext context) {
    final buoc = <(String, String?)>[
      (
        'Đọc thư viện',
        '${_soNguyen(data.photos)} ảnh'
            '${data.limitedAccess ? ' · quyền hạn chế' : ''}',
      ),
      ('Tính đặc trưng ảnh', data.backend),
      ('Gom nhóm', null),
    ];
    return Column(
      children: [
        for (var i = 0; i < buoc.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _StageRow(
            label: buoc[i].$1,
            trailing: buoc[i].$2,
            done: i < data.stage,
            active: i == data.stage,
          ),
        ],
      ],
    );
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.label,
    required this.done,
    required this.active,
    this.trailing,
  });
  final String label;
  final String? trailing;
  final bool done, active;

  @override
  Widget build(BuildContext context) {
    final x = PastelScheme.of(context);
    final mau = done || active ? x.ink : x.mute;
    return Row(
      children: [
        SizedBox(
          width: 18,
          height: 18,
          child: done
              ? AppIcon(AppIcons.check, size: 18, color: x.ink)
              : active
              ? const _ChamDang()
              : Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: x.track, width: 2),
                  ),
                ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              color: mau,
            ),
          ),
        ),
        // Cùng lý do với thẻ nhóm: chữ bên phải phải co được, không thì hàng
        // tràn. Dòng này giờ còn dài thêm vì có thể kèm "· quyền hạn chế".
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            trailing ?? '',
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: x.mute),
          ),
        ),
      ],
    );
  }
}

/// Chấm của bước đang chạy: thở đều để thấy máy còn làm, kể cả khi con số
/// đứng im vì đang xử lý một lô.
class _ChamDang extends StatefulWidget {
  const _ChamDang();

  @override
  State<_ChamDang> createState() => _ChamDangState();
}

class _ChamDangState extends State<_ChamDang>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final x = PastelScheme.of(context);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_c.value);
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: x.ink, width: 2),
              ),
            ),
            Container(
              width: 6 + 4 * t,
              height: 6 + 4 * t,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: x.ink.withValues(alpha: 0.25 + 0.55 * t),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Hành động phụ nhẹ nhất trong thẻ: chỉ chữ và icon, không viền không nền.
/// Đủ thấy để bấm, không tranh chỗ với hai nút chính phía trên.
class _NutChu extends StatelessWidget {
  const _NutChu({required this.icon, required this.label, this.onTap});
  final AppIconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final x = PastelScheme.of(context);
    return SizedBox(
      height: 48,
      width: double.infinity,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: x.ink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(icon, size: 18, color: x.ink),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.icon, required this.label, this.onTap});
  final AppIconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final x = PastelScheme.of(context);
    return SizedBox(
      height: 58,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: x.accent,
          foregroundColor: x.onAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(icon, size: 20, color: x.onAccent, accent: x.onAccent),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({required this.label, this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final x = PastelScheme.of(context);
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: x.ink,
          side: BorderSide(color: x.track),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _ScanControls extends StatelessWidget {
  const _ScanControls({this.onPause, this.onCancel});
  final VoidCallback? onPause;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final x = PastelScheme.of(context);
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 54,
            child: OutlinedButton.icon(
              onPressed: onPause,
              icon: AppIcon(AppIcons.pauseRounded, size: 18, color: x.ink),
              label: const Text(
                'Tạm dừng',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: x.ink,
                backgroundColor: x.card,
                side: BorderSide(color: x.line),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 120,
          height: 54,
          child: TextButton(
            onPressed: onCancel,
            style: TextButton.styleFrom(
              foregroundColor: x.mute,
              backgroundColor: x.chip,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: const Text(
              'Hủy',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}

class _AfterCleanCard extends StatelessWidget {
  const _AfterCleanCard({required this.data});
  final HomeData data;

  @override
  Widget build(BuildContext context) {
    final x = PastelScheme.of(context);
    final sau = data.freeBytes + data.reclaimableBytes;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: x.card,
        borderRadius: BorderRadius.circular(20),
      ),
      // Cả hai bên đều phải co được. Trước đây là Column + Spacer + ba widget
      // bề ngang tự do: trên màn Android hẹp, "80,8 → 80,9 GB" tràn 41px.
      child: Row(
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Còn trống sau khi dọn',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: x.mute),
                ),
                const SizedBox(height: 3),
                Text(
                  _dungLuong(sau),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: x.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Cụm số bên phải thu nhỏ đều thay vì bị cắt: ba phần "cũ → mới"
          // phải đọc được cùng nhau mới có nghĩa.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _chiSo(data.freeBytes),
                    style: TextStyle(fontSize: 14, color: x.mute),
                  ),
                  const SizedBox(width: 8),
                  AppIcon(AppIcons.arrowForwardRounded, size: 18, color: x.ink),
                  const SizedBox(width: 8),
                  Text(
                    _dungLuong(sau),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: x.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LastScanRow extends StatelessWidget {
  const _LastScanRow({this.when, this.reused = 0}) : onRescan = null;
  final DateTime? when;
  final int reused;
  final VoidCallback? onRescan;

  @override
  Widget build(BuildContext context) {
    final x = PastelScheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          AppIcon(AppIcons.schedule, size: 16, color: x.mute),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  when == null
                      ? 'Chưa quét lần nào'
                      : 'Quét gần nhất ${_gio(when!)}',
                  style: TextStyle(fontSize: 13, color: x.mute),
                ),
                // Cho thấy quét lại là rẻ: ảnh cũ lấy thẳng từ đệm, mô hình chỉ
                // chạy cho ảnh mới, và file đệm không to thêm.
                if (reused > 0)
                  Text(
                    'Dùng lại $reused ảnh từ bộ nhớ đệm',
                    style: TextStyle(fontSize: 12, color: x.mute),
                  ),
              ],
            ),
          ),
          if (onRescan != null)
            TextButton.icon(
              onPressed: onRescan,
              icon: AppIcon(AppIcons.refreshRounded, size: 17, color: x.ink),
              label: Text(
                'Quét lại',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: x.ink,
                ),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                visualDensity: VisualDensity.compact,
              ),
            ),
        ],
      ),
    );
  }

  String _gio(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

class _LibraryTile extends StatelessWidget {
  const _LibraryTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.bg,
    required this.fg,
  });
  final IconData icon;
  final String label, value;
  final Color bg, fg;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: fg, size: 26),
        const SizedBox(height: 20),
        Text(
          value,
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: fg,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 13, color: fg)),
      ],
    ),
  );
}
