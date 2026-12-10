import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'lan_quet.dart';
import 'home_android.dart';

import '../../core/scanner/scan_service.dart';
import '../../theme/paper.dart';
import '../../theme/pal.dart';
// moChonKhungCanh có hai bản; trang chủ dùng bản trong paper.dart.
import '../nhom/nhom_chung.dart';
import '../shell/page_kit.dart';

/// Trang chủ kiểu dán đáy của bản HTML: con số lớn, ba ô thống kê,
/// nút hành động và tranh khung cảnh có mép xé + con tem.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.service});

  final ScanService service;

  @override
  Widget build(BuildContext context) {
    // Android có bố cục riêng theo bản HTML; iOS giữ nguyên.
    if (Platform.isAndroid) return HomeAndroid(service: service);
    final p = Pal.of(context);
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
        final baoVe = coPhien ? s.anhBaoVe.length : (cu?.baoVe ?? 0);
        final daQuet = s.daQuet;

        final String cta;
        final VoidCallback? onTap;
        // Nút luôn quét: có kết quả cũ thì là "Quét lại", chưa có thì "Quét ảnh".
        if (dang) {
          cta = 'Đang quét…';
          onTap = null;
        } else {
          cta = tong > 0 ? 'Quét lại' : 'Quét ảnh';
          onTap = () => s.quet();
        }

        final Widget hero;
        if (!dang && tong == 0) {
          hero = Row(
            children: [
              Container(
                width: 70,
                height: 84,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.card.withValues(alpha: .7),
                  border: Border.all(color: p.line),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Ico('quet', size: 32, color: p.ink, weight: 1.5),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: _Caption(
                  title: 'Sẵn sàng quét',
                  sub: 'Chọn ảnh để tìm bản trùng.',
                  pal: p,
                ),
              ),
            ],
          );
        } else {
          // Phần trăm theo công việc (s.tienDo), không theo số ảnh đã đi qua:
          // ảnh lấy từ đệm chạy vụt qua nên đếm theo ảnh sẽ nhảy vọt rồi đứng.
          // Dòng "$daQuet / $tong ảnh" bên dưới vẫn là số ảnh thật.
          final so = dang ? (s.tienDo * 100).round() : trong;
          hero = Row(
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$so',
                    style: TextStyle(
                      fontSize: 118,
                      height: 1.05,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -7,
                      color: p.ink,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: dang
                    ? _Caption(
                        title: 'đang quét',
                        sub: '$daQuet / $tong ảnh',
                        pal: p,
                      )
                    : _Caption(
                        title: 'bản trùng',
                        sub: 'có thể dọn ${dungLuong(bytes)}',
                        pal: p,
                      ),
              ),
            ],
          );
        }

        return PaperPage(
          padH: 24,
          padTop: 26,
          cuonDuoc: false,
          bleed: ValueListenableBuilder<String>(
            valueListenable: Sceneries.chon,
            builder: (_, _, _) => _Scene(asset: Sceneries.hienTai.asset),
          ),
          children: [
            Row(
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Cleanify',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.4,
                        color: p.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            hero,
            const SizedBox(height: 26),
            Row(
              children: [
                _Stat(
                  icon: 'o',
                  value: '$tong',
                  label: 'Ảnh đã nhập',
                  pal: p,
                  first: true,
                ),
                _Stat(
                  icon: 'lop',
                  value: dungLuong(bytes),
                  label: 'Dung lượng',
                  pal: p,
                ),
                _Stat(
                  icon: 'khien',
                  value: '$baoVe',
                  label: 'Được bảo vệ',
                  pal: p,
                ),
              ],
            ),
            const SizedBox(height: 28),
            PrimaryBtn(
              label: cta,
              icon: null,
              onTap: onTap,
              height: 54,
              radius: 19,
              leftAlign: false,
            ),
            if (s.loi != null) ...[
              const SizedBox(height: 14),
              Text(
                s.loi!,
                style: TextStyle(fontSize: 13, color: p.mute, height: 1.5),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.title, required this.sub, required this.pal});

  final String title, sub;
  final Pal pal;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 21,
            height: 1.2,
            letterSpacing: -.6,
            fontWeight: FontWeight.w700,
            color: pal.ink,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          sub,
          style: TextStyle(
            fontSize: 16,
            height: 1.4,
            letterSpacing: -.2,
            color: pal.ink,
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.value,
    required this.label,
    required this.pal,
    this.first = false,
  });

  final String icon, value, label;
  final Pal pal;
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.only(left: first ? 0 : 12, right: 12),
        decoration: first
            ? null
            : BoxDecoration(
                border: Border(left: BorderSide(color: pal.line)),
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Ico(icon, size: 18, color: pal.ink),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 21,
                  height: 1.15,
                  letterSpacing: -.7,
                  fontWeight: FontWeight.w700,
                  color: pal.ink,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: pal.ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tranh khung cảnh tràn viền, mép xé trên, con tem xoay 5°.
class _Scene extends StatelessWidget {
  const _Scene({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 30),
      child: SizedBox(
        height: 370,
        child: Stack(
          children: [
            Positioned.fill(
              child: TornTop(
                height: 38,
                child: Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  width: double.infinity,
                ),
              ),
            ),
            Positioned(
              right: 16,
              top: 38,
              child: Transform.rotate(
                angle: 5 * math.pi / 180,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xAAFAF4E3)),
                    borderRadius: BorderRadius.circular(4),
                    color: const Color(0x38183D44),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CLEANIFY',
                        style: TextStyle(
                          fontSize: 7,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFFFFAF0),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Giữ kỷ niệm.',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFFFFAF0),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
