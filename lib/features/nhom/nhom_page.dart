import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../core/scanner/scan_service.dart';
import '../../core/scanner/scan_session.dart';
import '../../theme/pal.dart';
import '../shell/page_kit.dart';
import 'nhom_chung.dart';

String _sp(double x, [int d = 1]) => x.toStringAsFixed(d).replaceAll('.', ',');

/// Danh sách nhóm: thống kê, lọc, độ giống, và nút dọn các nhóm đang hiện.
class NhomPage extends StatefulWidget {
  const NhomPage({super.key, required this.service});

  final ScanService service;

  @override
  State<NhomPage> createState() => _NhomPageState();
}

class _NhomPageState extends State<NhomPage> {
  int _loc = 0; // 0 tất cả, 1 trùng tuyệt đối, 2 gần giống
  double? _nguongTam;

  List<DuplicateGroup> _hienThi(ScanService s) {
    return [
      for (final g in s.nhom)
        if (_loc == 0 ||
            (_loc == 1 && g.allExact) ||
            (_loc == 2 && !g.allExact))
          g,
    ];
  }

  /// Nhãn mức lấy thẳng từ [SimilarLevel]: chép số tay ở đây từng làm mức
  /// "Vừa" lệch (0,73 so với 0,80 của lõi) nên bảng lọc nói khác kết quả.
  String _moTa(double v) {
    if (v >= SimilarLevel.strict.cosine) {
      return 'Mức Chặt: chỉ gom những ảnh rất giống nhau.';
    }
    if (v >= SimilarLevel.normal.cosine) {
      return 'Mức Vừa: cân bằng số nhóm và độ giống.';
    }
    return 'Mức Rộng: tìm thêm ảnh gần giống để bạn xem lại.';
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final s = widget.service;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final ds = _hienThi(s);
        // Chỉ bản thừa ĐỦ ĐIỀU KIỆN dọn: ảnh được bảo vệ (và ảnh yêu thích khi
        // đang bật bảo vệ) bị loại ngay từ đây, nên nhãn nút không hứa nhiều
        // hơn phần thực sự gửi đi.
        final xoaDs = <AssetEntity>[
          for (final g in ds)
            for (final it in g.items.skip(1))
              if (!s.biChanXoa(it.asset)) it.asset,
        ];
        final chanDs = <AssetEntity>[
          for (final g in ds)
            for (final it in g.items.skip(1))
              if (s.biChanXoa(it.asset)) it.asset,
        ];
        // Dung lượng của ĐÚNG danh sách đang xem (bộ lọc đang áp), không phải
        // của cả lần quét: hai số đó khác nhau ngay khi lọc bớt nhóm.
        final byteXoaDs = xoaDs.fold<int>(
          0,
          (n, a) => n + (s.kichThuoc(a.id) ?? 0),
        );
        final bytes = s.byteXoaDuoc;
        final nguong = _nguongTam ?? s.nguong;
        return PaperPage(
          children: [
            const ScreenTitle('Nhóm ảnh', back: true),
            PalCard(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 18),
              radius: 22,
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    _Cell(value: '${s.nhom.length}', label: 'nhóm', p: p),
                    VerticalDivider(width: 1, thickness: 1, color: p.line),
                    _Cell(value: '${s.anhXoaDuoc}', label: 'ảnh', p: p),
                    VerticalDivider(width: 1, thickness: 1, color: p.line),
                    _Cell(value: dungLuong(bytes), label: 'dọn được', p: p),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Segment(
              labels: const ['Tất cả', 'Trùng tuyệt đối', 'Gần giống'],
              selected: _loc,
              onChanged: (i) => setState(() => _loc = i),
            ),
            const SizedBox(height: 12),
            PalCard(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              radius: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Độ giống tối thiểu',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: p.ink,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: p.chip,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _sp(nguong, 2),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      activeTrackColor: p.ink,
                      thumbColor: p.ink,
                      inactiveTrackColor: p.track,
                      overlayColor: p.ink.withValues(alpha: .08),
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 9,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 18,
                      ),
                    ),
                    child: Slider(
                      min: .6,
                      max: .99,
                      value: nguong.clamp(.6, .99),
                      onChanged: (v) => setState(() => _nguongTam = v),
                      onChangeEnd: (v) async {
                        await s.datNguong(v);
                        if (mounted) setState(() => _nguongTam = null);
                      },
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        'Rộng',
                        style: TextStyle(fontSize: 11, color: p.mute),
                      ),
                      const Spacer(),
                      Text(
                        'Chặt',
                        style: TextStyle(fontSize: 11, color: p.mute),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _moTa(nguong),
                    style: TextStyle(fontSize: 12, height: 1.45, color: p.mute),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Text(
                  'Các nhóm',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
                const Spacer(),
                Text(
                  '${ds.length} nhóm',
                  style: TextStyle(fontSize: 12, color: p.mute),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (ds.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Text(
                  s.nhom.isEmpty
                      ? 'Chưa có kết quả. Quét ảnh ở trang chủ để xem nhóm.'
                      : _loc == 1
                      // Lõi hiện tại không băm nội dung file, nên không nhóm
                      // nào được XÁC NHẬN trùng từng byte. Nói rõ lý do, đừng
                      // để người dùng hiểu là thư viện không có ảnh trùng.
                      ? 'Bản quét này chưa đối chiếu từng byte, nên chưa có '
                            'nhóm nào được xác nhận trùng tuyệt đối. Xem tab '
                            '"Gần giống".'
                      : 'Không có nhóm phù hợp với mức đang chọn.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: p.mute, height: 1.6),
                ),
              ),
            for (var i = 0; i < ds.length; i++)
              GroupTile(
                group: ds[i],
                index: s.nhom.indexOf(ds[i]) + 1,
                service: s,
              ),
            if (xoaDs.isNotEmpty) ...[
              const SizedBox(height: 14),
              PrimaryBtn(
                label: s.dangXoa
                    ? 'Đang dọn…'
                    : 'Xóa ${xoaDs.length} ảnh · ${dungLuong(byteXoaDs)}',
                icon: 'thung',
                // Vô hiệu trong lúc xử lý: nhấn nhiều lần không gửi lặp.
                onTap: s.dangXoa ? null : () => xacNhanDon(context, s, xoaDs),
              ),
            ],
            if (chanDs.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                '${chanDs.length} ảnh trong các nhóm đang hiện được bảo vệ nên '
                'không nằm trong yêu cầu xóa.',
                style: TextStyle(fontSize: 12, height: 1.5, color: p.mute),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.value, required this.label, required this.p});

  final String value, label;
  final Pal p;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: p.ink,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 12, color: p.mute)),
        ],
      ),
    );
  }
}
