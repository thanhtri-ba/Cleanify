import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../core/scanner/scan_service.dart';
import '../../core/scanner/scan_session.dart';
import '../../theme/paper.dart';
import '../../theme/pal.dart';
import '../nhom/nhom_chung.dart';
import '../nhom/chi_tiet_page.dart';
import '../shell/anh_nho.dart';
import '../shell/page_kit.dart';
import '../shell/the_quyen.dart';

/// Thư viện kiểu bản HTML: nền núi tuyết, tổng quan, lưới ảnh có Bảo vệ /
/// Chọn dọn / Bản giữ lại, và ngăn tùy chọn trượt từ phải.
class ThuVienPage extends StatefulWidget {
  const ThuVienPage({super.key, required this.service});

  final ScanService service;

  @override
  State<ThuVienPage> createState() => _ThuVienPageState();
}

class _ThuVienPageState extends State<ThuVienPage> {
  int _loc = 0; // 0 tất cả, 1 ảnh trùng, 2 đã bảo vệ
  bool _chiThua =
      false; // chế độ Chọn bản thừa: mỗi nhóm chỉ hiện 1 ảnh đại diện
  int _sort = 0; // 0 tên, 1 dung lượng, 2 mới nhất
  String _query = '';
  final Set<String> _chon = {};

  ScanService get s => widget.service;

  Map<String, DuplicateGroup> _nhomCua() {
    final m = <String, DuplicateGroup>{};
    for (final g in s.nhom) {
      for (final it in g.items) {
        m[it.asset.id] = g;
      }
    }
    return m;
  }

  bool _laGiu(DuplicateGroup g, AssetEntity a) =>
      g.items.first.asset.id == a.id;

  bool _choDon(AssetEntity a, Map<String, DuplicateGroup> nc) {
    final g = nc[a.id];
    // biChanXoa thay cho duocBaoVe: còn tính cả ảnh yêu thích khi đang bật
    // "không xóa ảnh yêu thích", nên nhãn nút không hứa nhiều hơn phần gửi đi.
    return g != null && !_laGiu(g, a) && !s.biChanXoa(a);
  }

  List<AssetEntity> _ds(Map<String, DuplicateGroup> nc) {
    final q = _query.toLowerCase();
    final ds = s.tatCaAnh.where((a) {
      if (q.isNotEmpty && !(a.title ?? '').toLowerCase().contains(q)) {
        return false;
      }
      if (_loc == 1) return nc.containsKey(a.id);
      if (_loc == 2) return s.duocBaoVe(a.id);
      return true;
    }).toList();
    ds.sort((a, b) {
      if (_sort == 1) {
        return (s.kichThuoc(b.id) ?? 0).compareTo(s.kichThuoc(a.id) ?? 0);
      }
      if (_sort == 2) return b.createDateTime.compareTo(a.createDateTime);
      return (a.title ?? '').compareTo(b.title ?? '');
    });
    return ds;
  }

  void _moTuyChon() {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Đóng',
      barrierColor: const Color(0x52242019),
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (ctx, _, _) => PalOverride(
        light: Pal.thuVienSang,
        dark: Pal.thuVienToi,
        child: Align(
          alignment: Alignment.centerRight,
          child: _TuyChonDrawer(
            loc: _loc,
            sort: _sort,
            query: _query,
            onApply: (loc, sort, q) => setState(() {
              _loc = loc;
              _sort = sort;
              _query = q;
            }),
          ),
        ),
      ),
      transitionBuilder: (ctx, anim, _, child) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
    );
  }

  Future<void> _xoaChon(Map<String, DuplicateGroup> nc) async {
    if (s.dangXoa) return;
    final ds = [
      for (final a in s.tatCaAnh)
        if (_chon.contains(a.id) && _choDon(a, nc)) a,
    ];
    if (ds.isEmpty) return;
    final kq = await xacNhanDon(context, s, ds);
    if (!mounted || kq == null) return;
    // Chỉ bỏ chọn những ảnh hệ điều hành xác nhận đã xóa: ảnh chưa xóa phải
    // còn trong lựa chọn để người dùng thử lại.
    setState(() => _chon.removeAll(kq.daXoa));
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return PalOverride(
      light: Pal.thuVienSang,
      dark: Pal.thuVienToi,
      child: ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          final nc = _nhomCua();
          final dsGoc = _ds(nc);
          final ds = _chiThua
              ? dsGoc
                    .where((a) => nc[a.id]?.items.first.asset.id == a.id)
                    .toList()
              : dsGoc;
          final dang = s.pha == PhaQuet.dangQuet;
          final chuaQuet = s.pha == PhaQuet.chuaQuet && s.tongAnh == 0;
          // Dọn an toàn: ảnh trùng từng byte, trừ ảnh đại diện và ảnh bị chặn
          // xóa (được bảo vệ, hoặc ảnh yêu thích khi đang bật bảo vệ).
          final anToan = [
            for (final g in s.nhomTrungTuyetDoi)
              for (final e in g.items.skip(1))
                if (!s.biChanXoa(e.asset)) e.asset,
          ];
          final chonList = [
            for (final a in s.tatCaAnh)
              if (_chon.contains(a.id) && _choDon(a, nc)) a,
          ];
          final thuaDs = [
            for (final a in ds)
              if (_choDon(a, nc)) a,
          ];
          // Theo công việc, không theo số ảnh: xem ScanService.tienDo.
          final f = s.tienDo.clamp(0.0, 1.0).toDouble();

          return PaperPage(
            backdrop: Sceneries.fuji,
            // children phải đứng trước slivers để đọc theo thứ tự dựng trang:
            // PaperPage vẽ children rồi mới tới slivers.
            // ignore: sort_child_properties_last
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 18),
                child: Row(
                  children: [
                    Text(
                      'Thư viện',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        color: p.ink,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: dang ? null : () => s.chonThemAnh(),
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: p.card,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: p.line),
                        ),
                        child: Text(
                          '+ Thêm ảnh',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: p.ink,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    RoundBtn(
                      icon: 'locKe',
                      label: 'Tùy chọn',
                      size: 40,
                      onTap: _moTuyChon,
                    ),
                  ],
                ),
              ),
              // Thiếu quyền thì hiện thẳng thẻ xin quyền: danh sách rỗng ở
              // đây KHÔNG phải kết quả đọc dữ liệu, nên không được để người
              // dùng hiểu là thư viện không có ảnh.
              if (s.thieuQuyen) ...[
                TheQuyen(
                  // Chỉ nêu LÝ DO cần quyền; câu hướng dẫn bấm vào đâu do
                  // TheQuyen tự thêm theo trạng thái, vì "chưa hỏi" và "đã từ
                  // chối" phải chỉ sang hai chỗ khác nhau.
                  noi: 'Cleanify cần quyền đọc ảnh để tìm các ảnh gần giống.',
                  service: s,
                  sauKhiCap: () => s.quet(),
                ),
                const SizedBox(height: 16),
              ] else if (s.trangThaiQuyen == TrangThaiQuyen.hanChe) ...[
                GhiChuHanChe(service: s),
                const SizedBox(height: 16),
              ],
              PalCard(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                radius: 22,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${s.tongAnh} ảnh',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1,
                                color: p.ink,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dang
                                ? 'Đang phân tích'
                                : (s.tongAnh == 0 ? 'Chưa quét' : 'Đã quét'),
                            style: TextStyle(fontSize: 12, color: p.mute),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${s.anhXoaDuoc}',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1,
                            color: p.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'bản trùng',
                          style: TextStyle(fontSize: 12, color: p.mute),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (dang)
                PalCard(
                  padding: const EdgeInsets.all(20),
                  radius: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${(f * 100).round()}%',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: p.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: f,
                          minHeight: 6,
                          color: p.ink,
                          backgroundColor: p.track,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Đang phân tích ảnh…',
                        style: TextStyle(fontSize: 12, color: p.mute),
                      ),
                    ],
                  ),
                )
              else if (chuaQuet)
                PrimaryBtn(
                  label: 'Quét ảnh',
                  icon: 'quet',
                  onTap: () => s.quet(),
                )
              else
                GhostBtn(
                  label: 'Quét lại',
                  icon: 'quet',
                  onTap: () => s.quet(),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (anToan.isNotEmpty && chonList.isEmpty) ...[
                    Expanded(
                      flex: 2,
                      child: PrimaryBtn(
                        label: s.dangXoa
                            ? 'Đang dọn…'
                            : 'Dọn an toàn (${anToan.length})',
                        icon: 'thung',
                        height: 52,
                        radius: 16,
                        onTap: s.dangXoa
                            ? null
                            : () => xacNhanDon(context, s, anToan),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  if (nc.isNotEmpty && chonList.isEmpty)
                    Expanded(
                      child: GhostBtn(
                        label: 'Chọn bản thừa',
                        onTap: () => setState(() {
                          _chon
                            ..clear()
                            ..addAll(thuaDs.map((a) => a.id));
                          _chiThua = true;
                        }),
                      ),
                    ),
                  if (chonList.isNotEmpty) ...[
                    Expanded(
                      child: GhostBtn(
                        label: 'Bỏ chọn',
                        onTap: () => setState(() {
                          _chon.clear();
                          _chiThua = false;
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: PrimaryBtn(
                        label: s.dangXoa
                            ? 'Đang dọn…'
                            : 'Xóa ${chonList.length} ảnh',
                        icon: 'thung',
                        height: 52,
                        radius: 16,
                        onTap: s.dangXoa ? null : () => _xoaChon(nc),
                      ),
                    ),
                  ],
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
                child: Text(
                  ds.isEmpty
                      ? (s.tatCaAnh.isEmpty
                            ? 'Chưa có ảnh đã quét. Bấm “+ Thêm ảnh” rồi quét.'
                            : 'Không có ảnh phù hợp.')
                      : '${ds.length} ảnh${chonList.isEmpty ? '' : ' · ${chonList.length} đã chọn'}',
                  style: TextStyle(fontSize: 12, color: p.mute),
                ),
              ),
            ],
            slivers: [
              if (ds.isNotEmpty && _chiThua)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList.builder(
                    itemCount: ds.length,
                    itemBuilder: (_, i) => _NhomThua(
                      asset: ds[i],
                      nc: nc,
                      onChanged: () => setState(() {}),
                    ),
                  ),
                ),
              if (ds.isNotEmpty && !_chiThua)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: .62,
                        ),
                    itemCount: ds.length,
                    itemBuilder: (_, i) => _The(
                      asset: ds[i],
                      nc: nc,
                      onChanged: () => setState(() {}),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Một ô ảnh: Bảo vệ, Chọn dọn, và nhãn Bản giữ lại / Được bảo vệ.
class _The extends StatelessWidget {
  const _The({required this.asset, required this.nc, required this.onChanged});

  final AssetEntity asset;
  final Map<String, DuplicateGroup> nc;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final s = context.findAncestorStateOfType<_ThuVienPageState>()!;
    final g = nc[asset.id];
    final giu = g != null && g.items.first.asset.id == asset.id;
    final bv = s.s.duocBaoVe(asset.id);
    final chon = s._chon.contains(asset.id);
    final choDuoc = g != null && !giu && !bv;
    final bytes = s.s.kichThuoc(asset.id);
    return Container(
      height: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: p.card.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: chon ? p.ink : p.line, width: chon ? 1.5 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: AnhNho(asset, canh: 160, banKinh: 10),
              ),
              if (giu || bv)
                Positioned(
                  left: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: p.chip,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      giu ? 'Bản giữ lại' : 'Được bảo vệ',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            asset.title ?? 'Ảnh',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: p.ink,
            ),
          ),
          // Luôn có dòng dung lượng (để trống khi chưa biết) để các nút ở
          // cùng một độ cao trên mọi thẻ; Spacer đẩy nút xuống đáy thẻ.
          Text(
            bytes == null
                ? ' '
                : '${(bytes / (1024 * 1024)).toStringAsFixed(2).replaceAll('.', ',')} MB',
            maxLines: 1,
            style: TextStyle(fontSize: 10, color: p.mute),
          ),
          const Spacer(),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _NhoBtn(
                  label: bv ? 'Đã bảo vệ' : 'Bảo vệ',
                  on: bv,
                  onTap: () {
                    s.s.doiBaoVe(asset.id);
                    onChanged();
                  },
                ),
              ),
              if (choDuoc) ...[
                const SizedBox(width: 6),
                Expanded(
                  child: _NhoBtn(
                    label: chon ? 'Đã chọn dọn' : 'Chọn dọn',
                    on: chon,
                    onTap: () {
                      chon ? s._chon.remove(asset.id) : s._chon.add(asset.id);
                      onChanged();
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _NhoBtn extends StatelessWidget {
  const _NhoBtn({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 30,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: on ? p.accent : p.page,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: on ? p.accent : p.line),
        ),
        child: FittedBox(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: on ? p.onAccent : p.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _TuyChonDrawer extends StatefulWidget {
  const _TuyChonDrawer({
    required this.loc,
    required this.sort,
    required this.query,
    required this.onApply,
  });

  final int loc, sort;
  final String query;
  final void Function(int loc, int sort, String q) onApply;

  @override
  State<_TuyChonDrawer> createState() => _TuyChonDrawerState();
}

class _TuyChonDrawerState extends State<_TuyChonDrawer> {
  late int _loc = widget.loc;
  late int _sort = widget.sort;
  late final TextEditingController _q = TextEditingController(
    text: widget.query,
  );

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _day() => widget.onApply(_loc, _sort, _q.text);

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final rong = MediaQuery.sizeOf(context).width;
    return Material(
      color: Colors.transparent,
      child: Container(
        width: rong * .76 > 310 ? 310 : rong * .76,
        height: double.infinity,
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.paddingOf(context).top + 22,
          16,
          22,
        ),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(24),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 32,
              offset: Offset(-12, 0),
            ),
          ],
        ),
        child: ListView(
          children: [
            Row(
              children: [
                Text(
                  'Tùy chọn',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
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
            const SizedBox(height: 18),
            TextField(
              controller: _q,
              onChanged: (_) => _day(),
              style: TextStyle(fontSize: 14, color: p.ink),
              decoration: InputDecoration(
                hintText: 'Tìm theo tên ảnh',
                hintStyle: TextStyle(color: p.mute),
                filled: true,
                fillColor: p.page,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: p.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: p.line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: p.ink),
                ),
              ),
            ),
            const SectionLabel('Hiển thị'),
            Segment(
              labels: const ['Tất cả', 'Ảnh trùng', 'Đã bảo vệ'],
              selected: _loc,
              onChanged: (i) {
                setState(() => _loc = i);
                _day();
              },
            ),
            const SectionLabel('Sắp xếp'),
            for (var i = 0; i < 3; i++)
              GestureDetector(
                onTap: () {
                  setState(() => _sort = i);
                  _day();
                },
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: _sort == i ? p.chip : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          const [
                            'Tên ảnh A–Z',
                            'Dung lượng lớn nhất',
                            'Mới nhập trước',
                          ][i],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: _sort == i
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: p.ink,
                          ),
                        ),
                      ),
                      if (_sort == i)
                        Ico('kiem', size: 16, color: p.ink, weight: 2.2),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Một nhóm trong chế độ Chọn bản thừa: 1 ảnh đại diện, bấm để xem các ảnh trùng bên trong.
class _NhomThua extends StatelessWidget {
  const _NhomThua({
    required this.asset,
    required this.nc,
    required this.onChanged,
  });

  final AssetEntity asset;
  final Map<String, DuplicateGroup> nc;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final s = context.findAncestorStateOfType<_ThuVienPageState>()!;
    final g = nc[asset.id]!;
    final thua = [
      for (final it in g.items.skip(1))
        if (s._choDon(it.asset, nc)) it.asset,
    ];
    final chon = thua.isNotEmpty && thua.every((a) => s._chon.contains(a.id));
    final bytes = thua.fold<int>(0, (t, a) => t + (s.s.kichThuoc(a.id) ?? 0));
    final mb = (bytes / (1024 * 1024)).toStringAsFixed(2).replaceAll('.', ',');
    final so = s.s.nhom.indexOf(g) + 1;

    void xem() {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => GroupDetailPage(service: s.s, group: g, index: so),
        ),
      );
    }

    void chonCaNhom() {
      if (chon) {
        for (final a in thua) {
          s._chon.remove(a.id);
        }
      } else {
        s._chon.addAll(thua.map((a) => a.id));
      }
      onChanged();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: xem,
            child: SizedBox(
              width: 84,
              height: 84,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: AnhNho(asset, canh: 160, banKinh: 16),
                    ),
                  ),
                  if (g.items.length > 1)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: p.card.withValues(alpha: .92),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: p.line),
                        ),
                        child: Text(
                          '+${g.items.length - 1}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nhóm $so',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${g.items.length} ảnh · ${thua.length} ảnh thừa',
                  style: TextStyle(fontSize: 12, color: p.mute),
                ),
                Text(
                  '$mb MB có thể dọn',
                  style: TextStyle(fontSize: 12, color: p.mute),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: xem,
                  child: Text(
                    'Xem ảnh trùng ›',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: p.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _NhoBtn(
            label: chon ? 'Đã chọn' : 'Chọn dọn',
            on: chon,
            onTap: chonCaNhom,
          ),
        ],
      ),
    );
  }
}
