import 'package:flutter/material.dart';

import '../../core/scanner/scan_service.dart';
import '../../theme/paper.dart';
import '../../theme/pal.dart';
import '../nhom/nhom_chung.dart' show dungLuong;
import '../nhom/nhom_page.dart';
import '../shell/page_kit.dart';

/// Quét hoàn tất: dấu kiểm, số bản trùng, nút xem & chọn dọn, tranh chuyến tàu bên dưới.
class KetQuaPage extends StatelessWidget {
  const KetQuaPage({super.key, required this.service});

  final ScanService service;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final s = service;
    final co = s.anhXoaDuoc > 0;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => PaperPage(
        bottomPad: 40,
        bleed: SizedBox(
          height: 330,
          width: double.infinity,
          child: TornTop(
            height: 28,
            seed: 23,
            child: Image.asset(
              Sceneries.railway,
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
              width: double.infinity,
            ),
          ),
        ),
        children: [
          const ScreenTitle('Quét hoàn tất'),
          Center(
            child: Column(
              children: [
                const SizedBox(height: 14),
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.card,
                    border: Border.all(color: p.line),
                  ),
                  child: Ico('kiem', size: 26, color: p.ink, weight: 2),
                ),
                const SizedBox(height: 20),
                Text(
                  'KẾT QUẢ PHÂN TÍCH',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                    color: p.mute,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  co ? '${s.anhXoaDuoc} bản trùng' : 'Không có bản trùng',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 36,
                    height: 1.15,
                    letterSpacing: -1.5,
                    fontWeight: FontWeight.w800,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  co
                      ? 'Có thể dọn ${dungLuong(s.byteXoaDuoc)} trong ${s.nhom.length} nhóm.'
                      : 'Thư viện đã gọn. Bạn có thể quét lại sau.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, height: 1.5, color: p.mute),
                ),
                const SizedBox(height: 26),
                PrimaryBtn(
                  label: co ? 'Xem & chọn dọn' : 'Về trang chủ',
                  height: 52,
                  radius: 16,
                  onTap: () {
                    if (co) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => NhomPage(service: s),
                        ),
                      );
                    } else {
                      Navigator.of(context).popUntil((r) => r.isFirst);
                    }
                  },
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst),
                  child: Text(
                    'Để sau',
                    style: TextStyle(color: p.mute, fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
