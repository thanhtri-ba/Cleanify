import 'package:flutter/material.dart';

import '../../core/scanner/scan_service.dart';
import '../../theme/paper.dart';
import '../../theme/pal.dart';
import '../nhom/nhom_chung.dart';
import '../shell/app_dock.dart';
import '../shell/app_toast.dart';
import '../shell/page_kit.dart';
import 'lan_quet.dart';
import '../album/album_page.dart';
import '../caidat/ca_nhan_hoa_page.dart';

/// Trang chủ Android theo bản HTML: đầu trang hai nút tròn, lời chào đè lên
/// tranh phong cảnh lớn mờ dần xuống nền, khối tổng quan, hai nút phụ và dãy
/// chức năng. Chỉ Android dùng màn này; iOS vẫn dùng [HomePage].
class HomeAndroid extends StatelessWidget {
  const HomeAndroid({super.key, required this.service});

  final ScanService service;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final mq = MediaQuery.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([service, LanQuet.value]),
      builder: (context, _) {
        final s = service;
        final dang = s.pha == PhaQuet.dangQuet;
        final cu = LanQuet.value.value;
        final coPhien = s.pha == PhaQuet.dangQuet || s.pha == PhaQuet.xong;
        final tong = coPhien ? s.tongAnh : (cu?.tong ?? 0);
        final trong = coPhien ? s.anhXoaDuoc : (cu?.trong ?? 0);
        final bytes = coPhien ? s.byteXoaDuoc : (cu?.bytes ?? 0);
        final chuaCo = tong == 0 && !dang;

        final cta = dang ? 'Đang quét…' : (tong > 0 ? 'Quét lại' : 'Quét ảnh');
        final VoidCallback? onTap = dang ? null : () => s.quet();

        return Material(
          // Nền giấy của bản HTML; Material còn cho chữ có ngữ cảnh đúng.
          color: p.page,
          type: MaterialType.canvas,
          child: MediaQuery(
            // Không cho cỡ chữ hệ thống phóng to làm vỡ bố cục trang chủ.
            data: mq.copyWith(
              textScaler: TextScaler.linear(
                mq.textScaler.scale(1).clamp(0.85, 1.0).toDouble(),
              ),
            ),
            child: Stack(
              children: [
                // Tranh phong cảnh tràn mép, mờ dần xuống nền trang.
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 440,
                  child: ValueListenableBuilder<String>(
                    valueListenable: Sceneries.chon,
                    builder: (_, _, _) => Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          Sceneries.hienTai.asset,
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                p.page.withValues(alpha: .55),
                                p.page,
                              ],
                              stops: const [0.0, 0.55, 1.0],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    mq.padding.top + 12,
                    20,
                    130,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Đầu trang: album bên trái, cá nhân hóa bên phải.
                      SizedBox(
                        height: 44,
                        child: Row(
                          children: [
                            _NutTron(
                              icon: 'o',
                              pal: p,
                              onTap: () =>
                                  _mo(context, AlbumPage(service: service)),
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  'Cleanify',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: p.ink,
                                  ),
                                ),
                              ),
                            ),
                            // Android không có nút FAB ở dock (xem _DockLayer),
                            // nên lớp công cụ — Video lớn, Ảnh màn hình, Chẩn
                            // đoán — chỉ mở được từ đây. Thiếu nút này thì trên
                            // Android không có đường nào tới ba màn đó.
                            _NutTron(
                              icon: 'cong',
                              pal: p,
                              onTap: () => AppDock.toolsOpen.value = true,
                            ),
                            const SizedBox(width: 10),
                            _NutTron(
                              icon: 'anh',
                              pal: p,
                              onTap: () => _mo(context, const CaNhanHoaPage()),
                            ),
                          ],
                        ),
                      ),
                      // Khoảng trống để tranh phong cảnh hiện ra phía sau.
                      const Spacer(),
                      // Khối tổng quan.
                      Container(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                        decoration: BoxDecoration(
                          color: p.card,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: p.line),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Thư viện của bạn',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: p.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    chuaCo ? 'Chưa có ảnh' : 'Đã quét xong',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: p.mute,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                _SoLieu(
                                  value: '$tong',
                                  label: 'Ảnh đã nhập',
                                  pal: p,
                                  dau: true,
                                ),
                                _SoLieu(
                                  value: '$trong',
                                  label: 'Bản trùng',
                                  pal: p,
                                ),
                                _SoLieu(
                                  value: dungLuong(bytes),
                                  label: 'Dung lượng',
                                  pal: p,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      PrimaryBtn(
                        label: cta,
                        icon: null,
                        onTap: onTap,
                        height: 58,
                        radius: 999,
                        leftAlign: false,
                      ),
                      if (s.loi != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          s.loi!,
                          style: TextStyle(
                            fontSize: 13,
                            color: p.mute,
                            height: 1.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      // Hai nút phụ. Ứng dụng đọc ảnh trực tiếp từ máy, nên cả
                      // hai đều mở thư viện để xem và chọn ảnh.
                      Row(
                        children: [
                          Expanded(
                            child: _NutVien(
                              icon: 'o',
                              label: 'Thêm ảnh',
                              pal: p,
                              onTap: () => AppDock.goTab('thuvien'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _NutVien(
                              icon: 'lop',
                              label: 'Xem ảnh trùng',
                              pal: p,
                              onTap: () => AppDock.goTab('thuvien'),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Divider(height: 1, color: p.line),
                      ),
                      // Dãy chức năng.
                      Row(
                        children: [
                          _ChucNang(
                            icon: 'khien',
                            label: 'Đã bảo vệ',
                            pal: p,
                            onTap: () => AppDock.goTab('thuvien'),
                          ),
                          _ChucNang(
                            icon: 'quet',
                            label: 'Lịch sử',
                            pal: p,
                            noiBat: true,
                            onTap: () => _chuaCo(),
                          ),
                          _ChucNang(
                            icon: 'o',
                            label: 'Thùng tạm',
                            pal: p,
                            onTap: () => _chuaCo(),
                          ),
                          _ChucNang(
                            icon: 'lop',
                            label: 'Báo cáo',
                            pal: p,
                            onTap: () => _chuaCo(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _mo(BuildContext context, Widget trang) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => trang));
  }

  void _chuaCo() {
    AppToast.show('Tính năng này chưa có trong bản hiện tại.', warn: true);
  }
}

class _NutTron extends StatelessWidget {
  const _NutTron({required this.icon, required this.pal, required this.onTap});

  final String icon;
  final Pal pal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: pal.card,
          shape: BoxShape.circle,
          border: Border.all(color: pal.line),
        ),
        child: Ico(icon, size: 20, color: pal.ink),
      ),
    );
  }
}

class _SoLieu extends StatelessWidget {
  const _SoLieu({
    required this.value,
    required this.label,
    required this.pal,
    this.dau = false,
  });

  final String value, label;
  final Pal pal;
  final bool dau;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.fromLTRB(dau ? 0 : 12, 0, 8, 0),
        decoration: BoxDecoration(
          border: Border(
            left: dau ? BorderSide.none : BorderSide(color: pal.line),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: pal.ink,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: pal.mute),
            ),
          ],
        ),
      ),
    );
  }
}

class _NutVien extends StatelessWidget {
  const _NutVien({
    required this.icon,
    required this.label,
    required this.pal,
    required this.onTap,
  });

  final String icon, label;
  final Pal pal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: pal.card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: pal.line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Ico(icon, size: 18, color: pal.ink),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: pal.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChucNang extends StatelessWidget {
  const _ChucNang({
    required this.icon,
    required this.label,
    required this.pal,
    required this.onTap,
    this.noiBat = false,
  });

  final String icon, label;
  final Pal pal;
  final VoidCallback onTap;
  final bool noiBat;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: noiBat ? pal.chip : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Ico(icon, size: 22, color: pal.ink),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: pal.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
