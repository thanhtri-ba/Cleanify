import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../core/platform/device_text.dart';
import '../../core/scanner/scan_service.dart';
import '../../core/scanner/scan_session.dart';
import '../../theme/app_icon.dart';
import '../../theme/app_icons.dart';
import '../../theme/pastel_scheme.dart';
import '../shell/anh_nho.dart';
import '../shell/page_kit.dart';
import 'chi_tiet_page.dart';

enum LocNhom { tatCa, trungTuyetDoi, ganGiong }

class NhomPage extends StatefulWidget {
  const NhomPage({super.key, required this.service});
  final ScanService service;

  @override
  State<NhomPage> createState() => _NhomPageState();
}

class _NhomPageState extends State<NhomPage> {
  LocNhom _loc = LocNhom.tatCa;

  List<DuplicateGroup> get _nhom {
    final tatCa = widget.service.nhom;
    return switch (_loc) {
      LocNhom.tatCa => tatCa,
      LocNhom.trungTuyetDoi => [
        for (final g in tatCa)
          if (g.allExact) g,
      ],
      LocNhom.ganGiong => [
        for (final g in tatCa)
          if (!g.allExact) g,
      ],
    };
  }

  int get _anhXoaDuoc => _nhom.fold(0, (n, g) => n + g.items.length - 1);

  Future<void> _xoa() async {
    final ds = <AssetEntity>[];
    for (final g in _nhom) {
      for (var i = 1; i < g.items.length; i++) {
        ds.add(g.items[i].asset);
      }
    }
    if (ds.isEmpty) return;
    final dong = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Xóa ${ds.length} ảnh?'),
        content: Text('Mỗi nhóm giữ lại một ảnh. ${deleteNote('ảnh')}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Thôi'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (dong != true || !mounted) return;
    final n = await widget.service.xoa(ds);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(n == 0 ? 'Không xóa được ảnh nào.' : 'Đã xóa $n ảnh.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final s = widget.service;
        final ds = _nhom;
        return PageScaffold(
          title: 'Nhóm ảnh',
          subtitle: ds.isEmpty
              ? 'Chưa có nhóm nào'
              : '${ds.length} nhóm · ${s.anhTrongNhom} ảnh',
          showBack: false,
          listCount: ds.length,
          listBuilder: (context, i) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TheNhom(
              nhom: ds[i],
              thuTu: i + 1,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  settings: const RouteSettings(name: 'nodock'),
                  builder: (_) =>
                      ChiTietPage(service: s, nhom: ds[i], thuTu: i + 1),
                ),
              ),
            ),
          ),
          bottomBar: _anhXoaDuoc == 0
              ? null
              : FilledButton(
                  onPressed: _xoa,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    'Xóa $_anhXoaDuoc ảnh'
                    '${s.byteXoaDuoc > 0 ? ' · ${dungLuong(s.byteXoaDuoc)}' : ''}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
          children: [
            const SizedBox(height: 16),
            _TomTat(service: s, soNhom: ds.length),
            const SizedBox(height: 16),
            _HangLoc(
              dang: _loc,
              doi: (v) => setState(() => _loc = v),
              soTrung: s.nhomTrungTuyetDoi.length,
            ),
            const SizedBox(height: 12),
            _ChonMuc(gia: s.nguong, doi: s.datNguong),
            if (ds.isEmpty) ...[
              const SizedBox(height: 28),
              _TrongRong(loc: _loc, daQuet: s.pha == PhaQuet.xong),
            ],
            const SizedBox(height: 18),
          ],
        );
      },
    );
  }
}

String dungLuong(int bytes) {
  const gb = 1024 * 1024 * 1024;
  const mb = 1024 * 1024;
  if (bytes >= gb) {
    return '${(bytes / gb).toStringAsFixed(2).replaceAll('.', ',')} GB';
  }
  return '${(bytes / mb).toStringAsFixed(0)} MB';
}

class _TomTat extends StatelessWidget {
  const _TomTat({required this.service, required this.soNhom});
  final ScanService service;
  final int soNhom;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    Widget o(String so, String nhan) => Expanded(
      child: Column(
        children: [
          Text(
            so,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: t.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(nhan, style: TextStyle(fontSize: 12, color: t.mute)),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          o('$soNhom', 'nhóm'),
          o('${service.anhTrongNhom}', 'ảnh'),
          o(
            service.byteXoaDuoc > 0 ? dungLuong(service.byteXoaDuoc) : '—',
            'dọn được',
          ),
        ],
      ),
    );
  }
}

class _HangLoc extends StatelessWidget {
  const _HangLoc({
    required this.dang,
    required this.doi,
    required this.soTrung,
  });
  final LocNhom dang;
  final ValueChanged<LocNhom> doi;
  final int soTrung;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final x in const [
          (LocNhom.tatCa, 'Tất cả'),
          (LocNhom.trungTuyetDoi, 'Trùng tuyệt đối'),
          (LocNhom.ganGiong, 'Gần giống'),
        ])
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: PillChip(x.$2, on: dang == x.$1, onTap: () => doi(x.$1)),
          ),
      ],
    ),
  );
}

class _ChonMuc extends StatelessWidget {
  const _ChonMuc({required this.gia, required this.doi});
  final double gia;
  final ValueChanged<double> doi;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    final dang = mucTu(gia);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Độ giống tối thiểu',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: t.ink,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final m in mucGom) ...[
                if (m != mucGom.first) const SizedBox(width: 8),
                Expanded(
                  child: _OMuc(
                    muc: m,
                    chon: m == dang,
                    onTap: () => doi(m.cosine),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              moTaNguong(gia),
              style: TextStyle(fontSize: 12, height: 1.4, color: t.mute),
            ),
          ),
        ],
      ),
    );
  }
}

class _OMuc extends StatelessWidget {
  const _OMuc({required this.muc, required this.chon, required this.onTap});
  final SimilarLevel muc;
  final bool chon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    return Semantics(
      button: true,
      selected: chon,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: chon ? t.accent : t.chip,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Text(
                muc.label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: chon ? t.onAccent : t.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                muc.cosine.toStringAsFixed(2).replaceAll('.', ','),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: chon ? t.onAccent.withValues(alpha: 0.72) : t.mute,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Một dòng cho mỗi mức. Số đi kèm là con số lõi thật sự dùng, không phải
/// nhãn marketing: 0,90 và 0,94 có precision đo trên UKBench, 0,73 là
/// `sessionCosine` của bước quét, 0,65 là `memberFloor`.
String moTaNguong(double v) {
  if (v >= 0.94) return 'Gần như trùng. Precision 0,98 trên UKBench.';
  if (v >= 0.90) return 'Chặt. Precision 0,97 trên UKBench.';
  if (v >= 0.80) return 'Vừa. Precision 0,83; loạt chụp dài có thể bị cắt đôi.';
  if (v >= 0.65) return 'Rộng. Sàn giống tâm nhóm, mức lỏng nhất lõi còn giữ.';
  return 'Dưới sàn của lõi — chỉ để xem thử.';
}

/// Ba mức gom, theo thứ tự lỏng -> chặt.
///
/// KHÔNG định nghĩa lại bộ số ở đây: lấy thẳng [SimilarLevel] trong
/// `scan_session.dart`, nơi ba ngưỡng 0,65 / 0,73 / 0,90 đã được hiệu chỉnh
/// khi chuyển từ thang cosine centered sang cosine thô. Một bản sao thứ hai
/// là một chỗ nữa để hai bên lệch nhau.
const mucGom = [SimilarLevel.wide, SimilarLevel.normal, SimilarLevel.strict];

SimilarLevel mucTu(double cosine) {
  if (cosine >= SimilarLevel.strict.cosine) return SimilarLevel.strict;
  if (cosine >= SimilarLevel.normal.cosine) return SimilarLevel.normal;
  return SimilarLevel.wide;
}

class _TrongRong extends StatelessWidget {
  const _TrongRong({required this.loc, required this.daQuet});
  final LocNhom loc;
  final bool daQuet;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    final chu = switch (loc) {
      LocNhom.trungTuyetDoi =>
        'Chưa tìm thấy ảnh trùng hoàn toàn trong kết quả hiện tại.',
      LocNhom.ganGiong => 'Không nhóm gần giống nào ở mức này.',
      LocNhom.tatCa =>
        daQuet
            ? 'Không nhóm nào đạt mức này. Kéo thanh độ giống xuống thấp hơn.'
            : 'Chưa quét. Về trang chủ và bấm quét.',
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: t.line),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: t.limeBg, shape: BoxShape.circle),
            child: Icon(
              daQuet
                  ? Icons.check_circle_outline
                  : Icons.photo_library_outlined,
              size: 32,
              color: t.limeText,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            daQuet ? 'Chưa có nhóm phù hợp' : 'Bắt đầu với thư viện của bạn',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: t.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            chu,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, height: 1.6, color: t.mute),
          ),
        ],
      ),
    );
  }
}

/// Thẻ một nhóm: dải ảnh, số ảnh, và bằng chứng vì sao chúng cùng nhóm.
class TheNhom extends StatelessWidget {
  const TheNhom({
    super.key,
    required this.nhom,
    required this.thuTu,
    this.onTap,
  });

  final DuplicateGroup nhom;
  final int thuTu;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    final hien = nhom.items.length > 4 ? 4 : nhom.items.length;
    return Semantics(
      button: onTap != null,
      label: 'Nhóm $thuTu, ${nhom.items.length} ảnh',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: t.card,
            border: Border.all(color: t.line),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Tên nhóm giữ nguyên bề rộng tự nhiên; dòng bằng chứng co
                  // lại và cắt bằng "…" nếu không đủ chỗ.
                  //
                  // Trước đây là `Spacer()` + `Text` không giới hạn: trên
                  // Android, chữ Roboto rộng hơn San Francisco của iOS nên
                  // "cách nhau 1 ngày" đẩy hàng tràn 40px — ra sọc vàng-đen
                  // RenderFlex và hai dòng chữ đè lên nhau.
                  Text(
                    'Nhóm $thuTu · ${nhom.items.length} ảnh',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: t.ink,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _bangChung(nhom),
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: t.mute),
                    ),
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: 6),
                    AppIcon(AppIcons.chevronRight, size: 18, color: t.mute),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, box) {
                  final canh = (box.maxWidth - 6 * (hien - 1)) / hien;
                  return Row(
                    children: [
                      for (var i = 0; i < hien; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        Stack(
                          children: [
                            AnhNho(nhom.items[i].asset, canh: canh),
                            if (i == hien - 1 && nhom.items.length > hien)
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0x8C111111),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '+${nhom.items.length - hien + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Vì sao nhóm này tồn tại: trùng byte, hay chụp cách nhau bao lâu.
  static String _bangChung(DuplicateGroup g) {
    if (g.allExact) return 'trùng từng byte';
    var dau = g.items.first.asset.createDateTime;
    var cuoi = dau;
    for (final e in g.items) {
      final t = e.asset.createDateTime;
      if (t.isBefore(dau)) dau = t;
      if (t.isAfter(cuoi)) cuoi = t;
    }
    final giay = cuoi.difference(dau).inSeconds;
    if (giay <= 0) return 'cùng lúc';
    if (giay < 60) return 'cách nhau $giay giây';
    final phut = cuoi.difference(dau).inMinutes;
    if (phut < 60) return 'cách nhau $phut phút';
    return 'cách nhau ${cuoi.difference(dau).inHours} giờ';
  }
}
