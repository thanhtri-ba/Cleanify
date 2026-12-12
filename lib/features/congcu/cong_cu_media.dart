import 'dart:io' show File;

import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:video_player/video_player.dart';

import '../../core/media/media_store.dart';
import '../../core/scanner/scan_service.dart';
import '../../theme/pal.dart';
import '../nhom/nhom_chung.dart' show dungLuong, xacNhanDon;
import '../shell/anh_nho.dart';
import '../shell/app_toast.dart';
import '../shell/page_kit.dart';
import '../shell/the_quyen.dart';

/// Video lớn: xem và chọn những video chiếm nhiều dung lượng.
class VideoLonPage extends StatelessWidget {
  const VideoLonPage({super.key, required this.service});

  final ScanService service;

  @override
  Widget build(BuildContext context) => _ManMedia(
    service: service,
    tieuDe: 'Video lớn',
    loai: RequestType.video,
    laVideo: true,
    moTa:
        'Video trong phạm vi quyền đã được cấp, video nặng nhất nằm trên đầu. '
        'Bấm ảnh nhỏ để xem trước.',
    rong: 'Không có video nào trong phạm vi được phép đọc.',
    nhacQuyen: 'Cleanify cần quyền đọc thư viện để tìm video lớn.',
  );
}

/// Ảnh màn hình: tập hợp ảnh chụp màn hình để xem lại và dọn thủ công.
class AnhManHinhPage extends StatelessWidget {
  const AnhManHinhPage({super.key, required this.service});

  final ScanService service;

  @override
  Widget build(BuildContext context) => _ManMedia(
    service: service,
    tieuDe: 'Ảnh màn hình',
    loai: RequestType.image,
    laVideo: false,
    locThem: locAnhManHinh,
    // Nghiệp vụ: ảnh màn hình KHÔNG mặc nhiên là ảnh thừa hay ảnh trùng. Nói
    // thẳng ở đây để danh sách không bị đọc thành danh sách đề xuất xóa.
    moTa:
        'Ảnh chụp màn hình trong phạm vi quyền đã được cấp. Có mặt trong danh '
        'sách này không có nghĩa là ảnh nên bị xóa — bạn tự chọn từng ảnh.',
    rong: 'Không nhận ra ảnh chụp màn hình nào trong phạm vi được phép đọc.',
    nhacQuyen: 'Cleanify cần quyền đọc ảnh để tìm ảnh chụp màn hình.',
  );
}

String _hai(int n) => n.toString().padLeft(2, '0');

String _thoiLuong(Duration d) {
  final g = d.inHours;
  final ph = d.inMinutes.remainder(60);
  final gi = d.inSeconds.remainder(60);
  return g > 0 ? '$g:${_hai(ph)}:${_hai(gi)}' : '$ph:${_hai(gi)}';
}

/// Thân chung của hai màn công cụ: cùng các trạng thái, cùng luồng chọn và dọn.
///
/// Xóa đi qua `xacNhanDon` -> `ScanService.xoa()` như mọi đường dọn khác, nên
/// quy tắc bảo vệ và cách đọc kết quả của hệ điều hành giống hệt phần ảnh.
class _ManMedia extends StatefulWidget {
  const _ManMedia({
    required this.service,
    required this.tieuDe,
    required this.loai,
    required this.laVideo,
    required this.moTa,
    required this.rong,
    required this.nhacQuyen,
    this.locThem,
  });

  final ScanService service;
  final String tieuDe;
  final RequestType loai;
  final bool laVideo;

  /// Một dòng nói rõ màn này đọc gì, để danh sách không bị hiểu sai.
  final String moTa;

  /// Câu hiện khi ĐÃ đọc xong mà không có mục nào.
  final String rong;

  /// Câu xin quyền, theo đúng loại dữ liệu màn này cần.
  final String nhacQuyen;

  final Future<List<AssetEntity>> Function(List<AssetEntity>)? locThem;

  @override
  State<_ManMedia> createState() => _ManMediaState();
}

class _ManMediaState extends State<_ManMedia> with WidgetsBindingObserver {
  late final MediaStore _kho = MediaStore(
    loai: widget.loai,
    locThem: widget.locThem,
  );
  bool _dangDon = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Người dùng vừa chủ động mở công cụ này nên lần đầu được phép xin quyền.
    _nap(xin: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Quay lại app thì kiểm tra lại quyền và đọc lại dữ liệu: quyền có thể đã
    // đổi trong Cài đặt, và sau hộp thoại xóa của hệ điều hành thì thư viện đã
    // khác. Không xin quyền ở đây, chỉ đọc trạng thái hiện tại.
    if (state == AppLifecycleState.resumed && !_dangDon) _nap();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _kho.dispose();
    super.dispose();
  }

  /// Đọc lại danh sách, rồi đồng bộ trạng thái quyền sang [ScanService].
  ///
  /// `MediaStore` tự hỏi hệ điều hành nên `ScanService.trangThaiQuyen` không
  /// tự biết; thiếu bước này thì thẻ xin quyền ở màn này đọc trạng thái cũ và
  /// hiện sai nút.
  Future<void> _nap({bool xin = false}) async {
    await _kho.tai(xinQuyen: xin);
    await widget.service.kiemQuyen();
  }

  Future<void> _don() async {
    final s = widget.service;
    if (_dangDon || s.dangXoa) return;
    final ds = [
      for (final a in _kho.muc)
        if (_kho.chon.contains(a.id) && !s.biChanXoa(a)) a,
    ];
    if (ds.isEmpty) return;
    setState(() => _dangDon = true);
    final kq = await xacNhanDon(context, s, ds);
    if (!mounted) return;
    setState(() => _dangDon = false);
    // Chỉ bỏ khỏi danh sách đúng những mục hệ điều hành xác nhận đã xóa; mục
    // chưa xóa ở lại để người dùng kiểm tra lại hoặc thử lại.
    if (kq != null) _kho.boDaXoa(kq.daXoa);
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([_kho, widget.service]),
      builder: (context, _) => PaperPage(
        slivers: _kho.pha == PhaDanhSach.xong && _kho.muc.isNotEmpty
            ? [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList.builder(
                    itemCount: _kho.muc.length,
                    itemBuilder: (context, i) => _Dong(
                      asset: _kho.muc[i],
                      kho: _kho,
                      service: widget.service,
                      laVideo: widget.laVideo,
                    ),
                  ),
                ),
              ]
            : const [],
        children: [
          ScreenTitle(widget.tieuDe, back: true),
          ..._than(context, p),
        ],
      ),
    );
  }

  Widget _the(Pal p, String tieu, String noi) => PalCard(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tieu,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: p.ink,
          ),
        ),
        const SizedBox(height: 8),
        Text(noi, style: TextStyle(fontSize: 13, height: 1.6, color: p.mute)),
      ],
    ),
  );

  Widget _ghiChu(Pal p, String noi) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Text(
      noi,
      style: TextStyle(fontSize: 12, height: 1.5, color: p.mute),
    ),
  );

  List<Widget> _than(BuildContext context, Pal p) {
    final s = widget.service;
    final kho = _kho;
    switch (kho.pha) {
      case PhaDanhSach.chuaTai:
      case PhaDanhSach.dangTai:
        return [
          _the(
            p,
            'Đang đọc danh sách',
            'Đang đọc dữ liệu trong phạm vi quyền đã được cấp.',
          ),
        ];
      case PhaDanhSach.chuaCapQuyen:
        // Dùng thẻ chung với phần ảnh: một cách nói, một chỗ sửa.
        return [
          TheQuyen(
            noi: widget.nhacQuyen,
            service: s,
            onDeSau: () => Navigator.of(context).maybePop(),
            sauKhiCap: _nap,
          ),
        ];
      case PhaDanhSach.loi:
        return [
          _the(
            p,
            'Không tải được danh sách',
            kho.loi ?? 'Lỗi không xác định khi đọc dữ liệu.',
          ),
          const SizedBox(height: 14),
          PrimaryBtn(label: 'Thử lại', icon: 'quet', onTap: () => kho.tai()),
        ];
      case PhaDanhSach.xong:
        return _thanXong(context, p);
    }
  }

  List<Widget> _thanXong(BuildContext context, Pal p) {
    final s = widget.service;
    final kho = _kho;
    // Chỉ những mục ĐỦ ĐIỀU KIỆN dọn: mục được bảo vệ không vào nhãn nút,
    // không vào dung lượng ước tính và không vào yêu cầu xóa.
    final donDuoc = [
      for (final a in kho.muc)
        if (kho.chon.contains(a.id) && !s.biChanXoa(a)) a,
    ];
    final byteDon = donDuoc.fold<int>(
      0,
      (n, a) => n + (kho.kichThuoc(a.id) ?? 0),
    );
    final chanTrongChon = kho.chon.length - donDuoc.length;
    final dangDon = _dangDon || s.dangXoa;
    return [
      PalCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.moTa,
              style: TextStyle(fontSize: 13, height: 1.55, color: p.mute),
            ),
            const SizedBox(height: 12),
            Text(
              '${kho.muc.length} mục'
              '${kho.chon.isEmpty ? '' : ' · đã chọn ${kho.chon.length}'}'
              '${donDuoc.isEmpty ? '' : ' · ước tính dọn ${dungLuong(byteDon)}'}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: p.ink,
              ),
            ),
            if (kho.quyenHanChe)
              _ghiChu(
                p,
                'Cleanify chỉ có thể xử lý những mục bạn đã cho phép truy cập.',
              ),
            if (kho.conChuaDoc > 0)
              _ghiChu(
                p,
                'Lần này chỉ đọc ${kho.muc.length} mục đầu; còn '
                '${kho.conChuaDoc} mục chưa đọc trong bản thử nghiệm.',
              ),
            if (kho.khongDocKichThuoc > 0)
              _ghiChu(
                p,
                '${kho.khongDocKichThuoc} mục chưa đọc được dung lượng nên nằm '
                'ở cuối danh sách.',
              ),
            if (chanTrongChon > 0)
              _ghiChu(
                p,
                '$chanTrongChon mục đang chọn được bảo vệ nên không nằm trong '
                'yêu cầu xóa.',
              ),
          ],
        ),
      ),
      if (kho.quyenHanChe) ...[
        const SizedBox(height: 10),
        GhostBtn(
          label: 'Quản lý mục được chọn',
          height: 48,
          onTap: () async {
            // Không mở được bảng chọn của hệ thống thì chỉ tiếp sang Cài đặt,
            // đừng để bấm nút rồi không thấy gì xảy ra. Dùng moBangChon của
            // kho, không dùng chonThemAnh của service: ở đây không được kéo
            // theo một lần quét ảnh.
            if (!await kho.moBangChon() && !await s.moCaiDatQuyen()) {
              AppToast.show(
                'Không mở được Cài đặt. Hãy vào Cài đặt > Cleanify > Ảnh.',
                warn: true,
              );
            }
          },
        ),
      ],
      if (kho.muc.isEmpty) ...[
        const SizedBox(height: 14),
        _the(p, 'Không có mục nào', widget.rong),
      ] else ...[
        const SizedBox(height: 12),
        Row(
          children: [
            if (kho.chon.isNotEmpty) ...[
              Expanded(
                child: GhostBtn(
                  label: 'Bỏ chọn tất cả',
                  height: 52,
                  onTap: kho.boChonHet,
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              flex: 2,
              child: PrimaryBtn(
                label: dangDon
                    ? 'Đang dọn…'
                    : donDuoc.isEmpty
                    ? 'Chưa chọn mục nào'
                    : 'Xóa ${donDuoc.length} mục · ${dungLuong(byteDon)}',
                icon: 'thung',
                height: 52,
                radius: 16,
                onTap: dangDon || donDuoc.isEmpty ? null : _don,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GhostBtn(label: 'Làm mới', icon: 'quet', onTap: () => kho.tai()),
      ],
      const SizedBox(height: 16),
    ];
  }
}

/// Một dòng trong danh sách: ảnh nhỏ (bấm để xem), tên, dung lượng, và hai nút
/// chọn / bảo vệ.
class _Dong extends StatelessWidget {
  const _Dong({
    required this.asset,
    required this.kho,
    required this.service,
    required this.laVideo,
  });

  final AssetEntity asset;
  final MediaStore kho;
  final ScanService service;
  final bool laVideo;

  Future<void> _xem(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => laVideo ? _XemVideo(asset) : _XemAnh(asset),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final bv = service.duocBaoVe(asset.id);
    final yt = service.baoVeYeuThich && asset.isFavorite;
    final chan = bv || yt;
    final dangChon = kho.chon.contains(asset.id);
    final co = kho.kichThuoc(asset.id);
    final phan = <String>[
      if (co != null) dungLuong(co) else 'chưa đọc được dung lượng',
      if (laVideo && asset.videoDuration.inSeconds > 0)
        _thoiLuong(asset.videoDuration),
    ];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: dangChon ? p.ink : p.line,
          width: dangChon ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _xem(context),
            child: Stack(
              children: [
                AnhNho(asset, canh: 64, banKinh: 12),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    alignment: Alignment.center,
                    color: const Color(0x99111111),
                    child: const Text(
                      'Xem',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  asset.title ?? (laVideo ? 'Video' : 'Ảnh'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  phan.join('  ·  '),
                  style: TextStyle(fontSize: 11, color: p.mute),
                ),
                if (chan) ...[
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: p.chip,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      bv ? 'Được bảo vệ' : 'Yêu thích — được bảo vệ',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              _NutNho(
                label: dangChon ? 'Đã chọn' : 'Chọn',
                on: dangChon,
                onTap: chan ? null : () => kho.doiChon(asset.id),
              ),
              const SizedBox(height: 6),
              _NutNho(
                label: bv ? 'Đã bảo vệ' : 'Bảo vệ',
                on: bv,
                onTap: () {
                  service.doiBaoVe(asset.id);
                  // Vừa bật bảo vệ thì bỏ khỏi lựa chọn, nếu không nhãn nút và
                  // phần thực sự gửi đi sẽ lệch nhau.
                  if (!bv && kho.chon.contains(asset.id)) {
                    kho.doiChon(asset.id);
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NutNho extends StatelessWidget {
  const _NutNho({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final tat = onTap == null;
    return SizedBox(
      width: 84,
      height: 30,
      child: Material(
        color: on ? p.ink : p.chip,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: on
                    ? p.onAccent
                    : (tat ? p.mute.withValues(alpha: .6) : p.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Xem trước một video bằng tệp gốc trong thư viện.
class _XemVideo extends StatefulWidget {
  const _XemVideo(this.asset);

  final AssetEntity asset;

  @override
  State<_XemVideo> createState() => _XemVideoState();
}

class _XemVideoState extends State<_XemVideo> {
  VideoPlayerController? _dieuKhien;
  String? _loi;

  @override
  void initState() {
    super.initState();
    _mo();
  }

  Future<void> _mo() async {
    try {
      final f = await widget.asset.file;
      if (f == null) {
        if (mounted) setState(() => _loi = 'Không đọc được tệp video này.');
        return;
      }
      final c = VideoPlayerController.file(f);
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() => _dieuKhien = c);
      await c.play();
    } catch (e) {
      if (mounted) setState(() => _loi = 'Không mở được video: $e');
    }
  }

  @override
  void dispose() {
    _dieuKhien?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _dieuKhien;
    return _KhungXem(
      con: c == null
          ? _ChuTrang(_loi ?? 'Đang mở video…')
          : GestureDetector(
              onTap: () =>
                  setState(() => c.value.isPlaying ? c.pause() : c.play()),
              child: AspectRatio(
                aspectRatio: c.value.aspectRatio,
                child: VideoPlayer(c),
              ),
            ),
    );
  }
}

/// Xem một ảnh ở khổ lớn, phóng to được.
class _XemAnh extends StatelessWidget {
  const _XemAnh(this.asset);

  final AssetEntity asset;

  @override
  Widget build(BuildContext context) => _KhungXem(
    con: FutureBuilder<File?>(
      future: asset.file,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const _ChuTrang('Đang mở ảnh…');
        }
        final f = snap.data;
        if (f == null) return const _ChuTrang('Không đọc được tệp ảnh này.');
        return InteractiveViewer(
          maxScale: 5,
          child: Image.file(f, fit: BoxFit.contain),
        );
      },
    ),
  );
}

/// Khung nền tối cho hai màn xem, có nút quay lại.
class _KhungXem extends StatelessWidget {
  const _KhungXem({required this.con});

  final Widget con;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: SafeArea(
      child: Stack(
        children: [
          Positioned.fill(child: Center(child: con)),
          Positioned(
            left: 16,
            top: 8,
            child: RoundBtn(
              icon: 'lui',
              label: 'Quay lại',
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
        ],
      ),
    ),
  );
}

class _ChuTrang extends StatelessWidget {
  const _ChuTrang(this.noi);

  final String noi;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Text(
      noi,
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.6),
    ),
  );
}
