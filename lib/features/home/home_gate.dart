import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../core/platform/device_storage.dart';
import '../../core/scanner/scan_service.dart';
import '../../theme/pastel_scheme.dart';
import '../nhom/chi_tiet_page.dart';
import '../nhom/nhom_page.dart';
import '../shell/app_dock.dart';
import 'home_page.dart';

/// Nối [HomePage] (thuần giao diện) với [ScanService] (thuần lõi).
class HomeGate extends StatefulWidget {
  const HomeGate({super.key, required this.service});
  final ScanService service;

  @override
  State<HomeGate> createState() => _HomeGateState();
}

class _HomeGateState extends State<HomeGate> with WidgetsBindingObserver {
  int _anh = 0;
  int _video = 0;
  int _tong = 0;
  int _trong = 0;
  bool _dangNap = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _nap();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Người dùng có thể vừa xóa ảnh ở app Ảnh rồi quay lại.
    if (state == AppLifecycleState.resumed) _nap();
  }

  Future<void> _nap() async {
    if (_dangNap) return;
    _dangNap = true;
    try {
      final quyen = await PhotoManager.getPermissionState(
        requestOption: const PermissionRequestOption(),
      );
      if (!quyen.hasAccess) return;
      AppDock.forceHidden.value = false;

      Future<int> dem(RequestType t) async {
        final ps = await PhotoManager.getAssetPathList(onlyAll: true, type: t);
        return ps.isEmpty ? 0 : await ps.first.assetCountAsync;
      }

      final a = await dem(RequestType.image);
      final v = await dem(RequestType.video);
      final d = await DeviceStorage.read();
      if (!mounted) return;
      setState(() {
        _anh = a;
        _video = v;
        _tong = d?.total ?? 0;
        _trong = d?.free ?? 0;
      });
    } catch (_) {
      // Chưa có quyền hoặc chạy trên máy ảo: hiện trang với số đang có.
    } finally {
      _dangNap = false;
    }
  }

  /// "còn khoảng 2 phút" — chỉ hiện khi dịch vụ ước được, xem [ScanService.conLai].
  static String? _conLai(ScanService s) {
    final d = s.conLai;
    if (d == null) return null;
    if (d.inSeconds < 50) return 'còn khoảng ${(d.inSeconds / 10).ceil() * 10} giây';
    final phut = (d.inSeconds / 60).round();
    return 'còn khoảng ${phut < 1 ? 1 : phut} phút';
  }

  HomePhase _pha(ScanService s) => switch (s.pha) {
        PhaQuet.dangQuet => HomePhase.scanning,
        PhaQuet.xong => HomePhase.done,
        _ => HomePhase.idle,
      };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final s = widget.service;
        final data = HomeData(
          phase: _pha(s),
          photos: s.tongAnh > 0 ? s.tongAnh : _anh,
          videos: _video,
          usedBytes: _tong - _trong,
          totalBytes: _tong,
          scanned: s.daQuet,
          groupsFound: s.nhom.length,
          stage: s.buoc,
          etaText: _conLai(s),
          backend: s.backend,
          groups: s.nhom.length,
          groupedPhotos: s.anhTrongNhom,
          exactDuplicates: s.nhomTrungTuyetDoi
              .fold(0, (n, g) => n + g.items.length - 1),
          reclaimableBytes: s.byteXoaDuoc,
          exactDuplicateBytes: s.byteTrungTuyetDoi,
          lastScan: s.lanQuetGanNhat,
          reused: s.taiSuDung,
          limitedAccess: s.quyenHanChe,
        );
        return Stack(
          children: [
            HomePage(
              data: data,
              onScan: s.dangChay ? null : () => s.quet(),
              onPause: s.doiTamDung,
              onCancel: s.huy,
              onOpenResults: () => AppDock.goReplace(AppDock.onResults),
              onSettings: () => AppDock.goReplace(AppDock.onSettings),
              khuNhom: _KhuNhom(service: s),
            ),
            if (s.pha == PhaQuet.loi && s.loi != null)
              Positioned(
                left: 20,
                right: 20,
                bottom: 120,
                child: _Loi(chu: s.loi!),
              )
            else if (s.quyenHanChe && !s.dangChay)
              Positioned(
                left: 20,
                right: 20,
                bottom: 120,
                child: _HanChe(onChon: s.chonThemAnh),
              ),
          ],
        );
      },
    );
  }
}

/// Nhóm hiện dần ngay trong lúc quét: luật nối chuỗi dựng được nhóm nào thì
/// hiện nhóm đó, không chờ quét xong.
class _KhuNhom extends StatelessWidget {
  const _KhuNhom({required this.service});
  final ScanService service;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    final ds = service.nhom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
          child: Row(
            children: [
              Text(
                service.dangChay ? 'ĐANG TÌM THẤY' : 'NHÓM TÌM ĐƯỢC',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: t.mute,
                ),
              ),
              const Spacer(),
              Text(
                ds.isEmpty ? 'chưa có nhóm nào' : '${ds.length} nhóm',
                style: TextStyle(fontSize: 13, color: t.mute),
              ),
            ],
          ),
        ),
        for (var i = 0; i < ds.length && i < 12; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TheNhom(
              nhom: ds[i],
              thuTu: i + 1,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  settings: const RouteSettings(name: 'nodock'),
                  builder: (_) => ChiTietPage(
                    service: service,
                    nhom: ds[i],
                    thuTu: i + 1,
                  ),
                ),
              ),
            ),
          ),
        if (ds.length > 12)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: TextButton(
              onPressed: () => AppDock.goReplace(AppDock.onResults),
              child: Text('Xem tất cả ${ds.length} nhóm'),
            ),
          ),
      ],
    );
  }
}

/// Quyền ảnh hạn chế: nói thẳng là kết quả chỉ phủ tập ảnh đã chọn, kèm đường
/// mở lại bảng chọn. Không tự xin quyền đầy đủ — người dùng đã cố ý giới hạn.
class _HanChe extends StatelessWidget {
  const _HanChe({required this.onChon});
  final Future<void> Function() onChon;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 10, 8),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quyền ảnh đang hạn chế: app chỉ đọc được những ảnh bạn đã chọn, '
            'nên số liệu trên đây không phải của cả thư viện.',
            style: TextStyle(fontSize: 14, height: 1.45, color: t.ink),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => onChon(),
              child: const Text('Chọn thêm ảnh'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Loi extends StatelessWidget {
  const _Loi({required this.chu});
  final String chu;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
      ),
      child: Text(chu,
          style: TextStyle(fontSize: 14, height: 1.45, color: t.ink)),
    );
  }
}
