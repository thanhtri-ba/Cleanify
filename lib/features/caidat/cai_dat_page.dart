import 'package:flutter/material.dart';

import '../../core/scanner/scan_service.dart';
import '../../theme/appearance.dart';
import '../../theme/paper.dart';
import '../../theme/pal.dart';
import '../onboarding/gioi_thieu.dart';
import 'chuyen_ngay_dem.dart';
import '../shell/page_kit.dart';
import '../shell/the_quyen.dart';

String _sp(double x, [int d = 1]) => x.toStringAsFixed(d).replaceAll('.', ',');

/// Một câu nói rõ app đang đọc được tới đâu, để người dùng không phải đoán.
String _moTaQuyen(TrangThaiQuyen q) => switch (q) {
  TrangThaiQuyen.daCap => 'Đã cấp cho toàn bộ thư viện.',
  TrangThaiQuyen.hanChe => 'Chỉ đọc được những ảnh bạn đã chọn.',
  TrangThaiQuyen.chuaHoi => 'Chưa hỏi lần nào.',
  TrangThaiQuyen.chuaCap => 'Chưa được cấp.',
  TrangThaiQuyen.chuaBiet => 'Đang kiểm tra…',
};

/// Hộp chọn khung cảnh trượt từ trái, giống `.scenery-picker`.
Future<void> moChonKhungCanh(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Đóng',
    barrierColor: const Color(0x88242019),
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (ctx, _, _) =>
        const Align(alignment: Alignment.centerLeft, child: _KhungCanhPicker()),
    transitionBuilder: (ctx, anim, _, child) => SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(-1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
      child: child,
    ),
  );
}

class _KhungCanhPicker extends StatelessWidget {
  const _KhungCanhPicker();

  static const _ten = {
    'town': 'Phố kỷ niệm',
    'japan': 'Nắng Nhật Bản',
    'tram': 'Phố cổ châu Âu',
    'railway': 'Chuyến tàu mùa hạ',
  };

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final rong = MediaQuery.sizeOf(context).width;
    final ds = Sceneries.all.where((x) => _ten.containsKey(x.id)).toList();
    return ValueListenableBuilder<String>(
      valueListenable: Sceneries.chon,
      builder: (_, cur, _) => Material(
        color: Colors.transparent,
        child: Container(
          width: rong * .84 > 330 ? 330 : rong * .84,
          height: double.infinity,
          padding: EdgeInsets.fromLTRB(
            22,
            MediaQuery.paddingOf(context).top + 18,
            22,
            22,
          ),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(26),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Khung cảnh',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.7,
                      color: p.ink,
                    ),
                  ),
                  const Spacer(),
                  RoundBtn(
                    icon: 'dong',
                    label: 'Đóng',
                    size: 34,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Một góc mới cho kỷ niệm.',
                style: TextStyle(fontSize: 13, color: p.mute),
              ),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: .8,
                children: [
                  for (final x in ds)
                    GestureDetector(
                      onTap: () {
                        Sceneries.set(x.id);
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: p.chip,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: x.id == cur ? p.ink : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  x.asset,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(4, 10, 4, 6),
                              child: Text(
                                _ten[x.id]!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: p.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cài đặt: xem lại giới thiệu, khung cảnh, chế độ màu, mức gom nhóm, bảo vệ, về app.
class CaiDatPage extends StatefulWidget {
  const CaiDatPage({super.key, required this.service});

  final ScanService service;

  @override
  State<CaiDatPage> createState() => _CaiDatPageState();
}

class _CaiDatPageState extends State<CaiDatPage> {
  bool _phanGiaiCao = true;
  bool _tuDong = true;
  bool _chanDoan = false;

  int get _cheDoIndex => switch (Appearance.mode.value) {
    ThemeMode.system => 0,
    ThemeMode.light => 1,
    ThemeMode.dark => 2,
  };

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final s = widget.service;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final nguong = s.nguong;
        final mucIndex = nguong >= .90
            ? 2
            : nguong >= .73
            ? 1
            : 0;
        final mucTen = const ['Rộng', 'Vừa', 'Chặt'][mucIndex];
        return PaperPage(
          bleed: SizedBox(
            height: 320,
            width: double.infinity,
            child: TornTop(
              height: 28,
              seed: 19,
              child: Image.asset(
                'assets/scenes/railway.webp',
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
                width: double.infinity,
              ),
            ),
          ),
          children: [
            const ScreenTitle('Cài đặt'),
            GestureDetector(
              onTap: () => moGioiThieu(context, xemLai: true),
              child: PalCard(
                padding: const EdgeInsets.all(17),
                radius: 20,
                margin: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.chip,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Ico('quet', size: 22, color: p.ink),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Xem lại giới thiệu',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: p.ink,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Chạy lại màn chào của Cleanify.',
                            style: TextStyle(fontSize: 12, color: p.mute),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ValueListenableBuilder<String>(
              valueListenable: Sceneries.chon,
              builder: (_, id, _) => GestureDetector(
                onTap: () => moChonKhungCanh(context),
                child: PalCard(
                  padding: const EdgeInsets.all(17),
                  radius: 20,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Khung cảnh trang chủ',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: p.ink,
                          ),
                        ),
                      ),
                      Text(
                        Sceneries.hienTai.name,
                        style: TextStyle(fontSize: 13, color: p.mute),
                      ),
                      const SizedBox(width: 6),
                      Ico('muiTen', size: 18, color: p.mute),
                    ],
                  ),
                ),
              ),
            ),
            const SectionLabel('Giao diện'),
            ValueListenableBuilder<ThemeMode>(
              valueListenable: Appearance.mode,
              builder: (_, _, _) => PalCard(
                padding: const EdgeInsets.all(18),
                radius: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chế độ màu',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Segment(
                      labels: const ['Tự động', 'Sáng', 'Tối'],
                      selected: _cheDoIndex,
                      onChanged: (i) => chuyenNgayDem(
                        context,
                        const [
                          ThemeMode.system,
                          ThemeMode.light,
                          ThemeMode.dark,
                        ][i],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SectionLabel('Mức gom nhóm'),
            PalCard(
              padding: const EdgeInsets.all(18),
              radius: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Độ giống',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: p.ink,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _sp(nguong, 2),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: p.mute,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Segment(
                    labels: const ['Rộng', 'Vừa', 'Chặt'],
                    selected: mucIndex,
                    onChanged: (i) => s.datNguong(const [.65, .73, .90][i]),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    mucTen == 'Chặt'
                        ? 'Ít nhóm hơn, giống nhau hơn.'
                        : mucTen == 'Vừa'
                        ? 'Cân bằng độ giống và số nhóm.'
                        : 'Nhiều nhóm hơn, cần xem kỹ hơn.',
                    style: TextStyle(fontSize: 13, height: 1.5, color: p.mute),
                  ),
                  Theme(
                    data: Theme.of(
                      context,
                    ).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      childrenPadding: const EdgeInsets.only(bottom: 8),
                      iconColor: p.mute,
                      collapsedIconColor: p.mute,
                      title: Text(
                        'Tìm hiểu thêm',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: p.ink,
                        ),
                      ),
                      children: [
                        _Giai(
                          'Rộng · 0,65',
                          'Tìm thêm ảnh gần giống; có thể gom cả ảnh khác góc chụp.',
                          p,
                        ),
                        _Giai(
                          'Vừa · 0,73',
                          'Cân bằng số nhóm và độ giống, phù hợp để bắt đầu.',
                          p,
                        ),
                        _Giai(
                          'Chặt · 0,90',
                          'Chỉ gom ảnh rất giống nhau; có thể bỏ sót một số ảnh gần giống.',
                          p,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Giá trị càng cao, yêu cầu giống nhau càng chặt. Đây là điểm so sánh, không phải phần trăm chính xác. Mức này chỉ thay đổi cách gom ảnh gần giống. Ảnh trùng hoàn toàn vẫn được nhận diện; thay đổi cài đặt không tự xóa ảnh.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.55,
                            color: p.mute,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SectionLabel('Quyền truy cập'),
            _Hop(
              p: p,
              children: [
                _Dong('Quyền đọc ảnh', _moTaQuyen(s.trangThaiQuyen), null, p),
              ],
            ),
            // Chỗ cố định để xem và sửa quyền, thay vì chỉ hiện khi có chuyện
            // ở trang chủ. Trang chủ không còn khối này nữa.
            if (s.thieuQuyen) ...[
              const SizedBox(height: 12),
              TheQuyen(
                gon: true,
                noi: 'Cleanify cần quyền đọc ảnh để quét thư viện.',
                service: s,
                sauKhiCap: () => s.quet(),
              ),
            ] else if (s.trangThaiQuyen == TrangThaiQuyen.hanChe) ...[
              const SizedBox(height: 12),
              GhiChuHanChe(gon: true, service: s),
            ],
            const SectionLabel('Bảo vệ'),
            _Hop(
              p: p,
              children: [
                _Dong(
                  'Không xóa ảnh yêu thích',
                  'Ảnh đánh dấu tim luôn được giữ.',
                  SwitchBtn(on: s.baoVeYeuThich, onChanged: s.doiBaoVeYeuThich),
                  p,
                ),
                _Dong(
                  'Giữ ảnh độ phân giải cao',
                  'Ưu tiên ảnh có độ phân giải cao.',
                  SwitchBtn(
                    on: _phanGiaiCao,
                    onChanged: (v) => setState(() => _phanGiaiCao = v),
                  ),
                  p,
                ),
                _Dong(
                  'Quét tự động',
                  'Mỗi tuần một lần, lúc đang sạc và có Wi-Fi.',
                  SwitchBtn(
                    on: _tuDong,
                    onChanged: (v) => setState(() => _tuDong = v),
                  ),
                  p,
                ),
              ],
            ),
            const SectionLabel('Nâng cao'),
            _Hop(
              p: p,
              children: [
                _Dong(
                  'Ghi chẩn đoán',
                  'Lưu thông tin lần quét để kiểm tra lỗi.',
                  SwitchBtn(
                    on: _chanDoan,
                    onChanged: (v) => setState(() => _chanDoan = v),
                  ),
                  p,
                ),
              ],
            ),
            const SectionLabel('Về ứng dụng'),
            _Hop(
              p: p,
              children: [
                _Dong('Mô hình', 'DINOv2 Small, ONNX, chạy trên máy.', null, p),
                _Dong(
                  'Riêng tư',
                  'Ảnh và đặc trưng không rời khỏi máy. Không có máy chủ.',
                  null,
                  p,
                ),
                _Dong('Phiên bản', '0.1.0', null, p),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Hop extends StatelessWidget {
  const _Hop({required this.children, required this.p});

  final List<Widget> children;
  final Pal p;

  @override
  Widget build(BuildContext context) => PalCard(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
    radius: 18,
    child: Column(children: children),
  );
}

class _Dong extends StatelessWidget {
  const _Dong(this.ten, this.phu, this.dieuKhien, this.p);

  final String ten, phu;
  final Widget? dieuKhien;
  final Pal p;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ten,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  phu,
                  style: TextStyle(fontSize: 12, height: 1.5, color: p.mute),
                ),
              ],
            ),
          ),
          if (dieuKhien != null) ...[const SizedBox(width: 12), dieuKhien!],
        ],
      ),
    );
  }
}

class _Giai extends StatelessWidget {
  const _Giai(this.ten, this.noiDung, this.p);

  final String ten, noiDung;
  final Pal p;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: RichText(
      text: TextSpan(
        style: TextStyle(fontSize: 12, height: 1.55, color: p.mute),
        children: [
          TextSpan(
            text: ten,
            style: TextStyle(fontWeight: FontWeight.w700, color: p.ink),
          ),
          TextSpan(text: ' — $noiDung'),
        ],
      ),
    ),
  );
}
