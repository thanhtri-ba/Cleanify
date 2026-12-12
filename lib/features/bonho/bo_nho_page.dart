import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/platform/device_storage.dart';
import '../../core/platform/file_share.dart';
import '../../core/scanner/scan_service.dart';
import '../../theme/paper.dart';
import '../../theme/pal.dart';
import '../shell/app_dock.dart';
import '../shell/app_toast.dart';
import '../shell/hop_thoai.dart';
import '../shell/page_kit.dart';

String _sp(double x, [int d = 1]) => x.toStringAsFixed(d).replaceAll('.', ',');

// Màu cố định cho bảng dung lượng: đã dùng, ảnh trùng có thể dọn, còn trống.
const _mauDung = Color(0xFF2F6F73);
const _mauDon = Color(0xFFD9824B);
const _mauTrong = Color(0xFFCFE2D6);

String _csvO(String v) {
  var x = v;
  if (RegExp(r'^[=+@\-]').hasMatch(x)) x = "'$x";
  return '"${x.replaceAll('"', '""')}"';
}

/// Bộ nhớ: vòng dung lượng máy, thanh phân đoạn, nút dọn và xuất CSV.
class BoNhoPage extends StatelessWidget {
  const BoNhoPage({super.key, required this.service});

  final ScanService service;

  Future<void> _xuatCsv() async {
    final s = service;
    // Không có dữ liệu thì PHẢI nói ra. Trước đây nút chỉ đổi sang hàm rỗng
    // nên bấm vào không thấy gì xảy ra.
    if (s.nhom.isEmpty) {
      await hopThoaiTB(
        tieuDe: 'Chưa có dữ liệu để xuất',
        than:
            'Báo cáo CSV lấy từ kết quả của phiên quét hiện tại. Hãy quét '
            'thư viện trước khi xuất báo cáo.',
      );
      return;
    }
    final rows = <List<String>>[
      ['Nhóm', 'Số ảnh', 'Ảnh đề xuất dọn', 'Dung lượng dọn (MB)'],
    ];
    for (var i = 0; i < s.nhom.length; i++) {
      final g = s.nhom[i];
      var bytes = 0;
      for (final it in g.items.skip(1)) {
        bytes += s.kichThuoc(it.asset.id) ?? 0;
      }
      rows.add([
        '${i + 1}',
        '${g.items.length}',
        '${g.items.length - 1}',
        (bytes / (1024 * 1024)).toStringAsFixed(2),
      ]);
    }
    final csv = '﻿${rows.map((r) => r.map(_csvO).join(',')).join('\r\n')}';
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/cleanify-bao-cao.csv');
      await file.writeAsString(csv);
      final ok = await FileShare.share(file.path);
      // Hủy hộp thoại chia sẻ KHÔNG được báo là đã lưu thành công, nên chỉ
      // nói khi không mở được bảng chia sẻ.
      if (!ok) AppToast.show('Không mở được bảng chia sẻ.', warn: true);
    } catch (e) {
      AppToast.show('Không tạo được tệp báo cáo: $e', warn: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) => FutureBuilder<({int total, int free})?>(
        future: DeviceStorage.read(),
        builder: (context, snap) {
          final o = snap.data;
          final total = o?.total ?? 0;
          final free = o?.free ?? 0;
          final used = total - free;
          final don = service.byteXoaDuoc;
          final donGb = don / (1024 * 1024 * 1024);
          final dungKhac = (used - don).clamp(0, used).toInt();
          double gb(int b) => b / (1024 * 1024 * 1024);
          final f = total == 0 ? 0.0 : used / total;
          return PaperPage(
            bleed: SizedBox(
              height: 330,
              width: double.infinity,
              child: TornTop(
                height: 34,
                seed: 11,
                child: Image.asset(
                  Sceneries.tram,
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                  width: double.infinity,
                ),
              ),
            ),
            children: [
              const ScreenTitle('Bộ nhớ'),
              if (total > 0) ...[
                const SizedBox(height: 14),
                PalCard(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  radius: 28,
                  child: Column(
                    children: [
                      TickRing(
                        progress: f,
                        size: 196,
                        segments: [
                          (dungKhac / total, _mauDung),
                          (don / total, _mauDon),
                          (free / total, _mauTrong),
                        ],
                        center: Text(
                          '${(f * 100).round()}%',
                          style: TextStyle(
                            fontSize: 46,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1.5,
                            color: p.ink,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '${_sp(gb(used))} / ${_sp(gb(total))} GB đã dùng',
                        style: TextStyle(fontSize: 14, color: p.mute),
                      ),
                      const SizedBox(height: 18),
                      _Muc(
                        color: _mauDung,
                        ten: 'Đã dùng',
                        mota: 'ảnh, app và hệ thống',
                        gia: '${_sp(gb(dungKhac))} GB',
                        p: p,
                      ),
                      _Muc(
                        color: _mauDon,
                        ten: 'Dọn được',
                        mota: 'ảnh trùng trong nhóm',
                        gia: '${_sp(donGb, 2)} GB',
                        p: p,
                      ),
                      _Muc(
                        color: _mauTrong,
                        ten: 'Trống',
                        mota: 'theo số iOS hiện trong Cài đặt',
                        gia: '${_sp(gb(free))} GB',
                        p: p,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                'Dung lượng của ảnh bạn đã nhập, không phải bộ nhớ toàn thiết bị.',
                style: TextStyle(fontSize: 12, height: 1.5, color: p.mute),
              ),
              const SizedBox(height: 18),
              if (don > 0)
                PrimaryBtn(
                  label: 'Dọn ${_sp(donGb, 2)} GB ảnh trùng',
                  icon: 'o',
                  onTap: () => AppDock.goTab('thuvien'),
                )
              else
                Text(
                  'Quét thư viện để biết bao nhiêu trong phần "Ảnh" là ảnh trùng.',
                  style: TextStyle(fontSize: 13, height: 1.5, color: p.mute),
                ),
              const SizedBox(height: 12),
              GhostBtn(label: 'Xuất báo cáo CSV', onTap: _xuatCsv),
            ],
          );
        },
      ),
    );
  }
}

/// Một mục trong bảng dung lượng: chấm màu, tên, mô tả ngắn và số GB.
class _Muc extends StatelessWidget {
  const _Muc({
    required this.color,
    required this.ten,
    required this.mota,
    required this.gia,
    required this.p,
  });

  final Color color;
  final String ten, mota, gia;
  final Pal p;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ten,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  mota,
                  style: TextStyle(fontSize: 12, height: 1.4, color: p.mute),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            gia,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: p.ink,
            ),
          ),
        ],
      ),
    );
  }
}
