import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';

import '../shell/app_dock.dart';

/// Màn chào của Cleanify: một trang nhận diện trên nền phố kỷ niệm, rồi ba
/// trang làm quen. Lấy nguyên bố cục và câu chữ từ bản thiết kế web.
class Onboarding {
  Onboarding._();

  /// Đã xem lần chào chưa. Mặc định coi như đã xem để chưa đọc được file thì
  /// app không chặn người đang dùng.
  static final ValueNotifier<bool> daXem = ValueNotifier<bool>(true);

  static Future<File?> _file() async {
    try {
      final d = await getApplicationSupportDirectory();
      return File('${d.path}/onboarding.txt');
    } catch (_) {
      return null;
    }
  }

  static Future<void> load() async {
    try {
      final f = await _file();
      if (f == null) return;
      daXem.value = await f.exists();
    } catch (_) {}
  }

  static Future<void> danhDauDaXem() async {
    daXem.value = true;
    try {
      final f = await _file();
      await f?.writeAsString('v1');
    } catch (_) {}
  }
}

/// Mở màn chào. [xemLai] = true thì bỏ qua trang nhận diện, vào ngay ba bước.
/// [chiChao] = true: chỉ chạy màn nhận diện rồi tự đóng (mỗi lần mở app).
Future<void> moGioiThieu(
  BuildContext context, {
  bool xemLai = false,
  bool chiChao = false,
}) {
  AppDock.forceHidden.value = true;
  // Dùng navigator gốc của app: context của chính Navigator không tìm được
  // Navigator đó, nên gọi từ postFrame ở main.dart sẽ lỗi và intro không hiện.
  final nav = AppDock.navigatorKey.currentState ?? Navigator.of(context);
  return nav
      .push<void>(
        PageRouteBuilder<void>(
          settings: const RouteSettings(name: 'nodock'),
          opaque: true,
          transitionDuration: const Duration(milliseconds: 420),
          pageBuilder: (context, _, _) =>
              GioiThieuFlow(xemLai: xemLai, chiChao: chiChao),
          transitionsBuilder: (context, a, _, child) =>
              FadeTransition(opacity: a, child: child),
        ),
      )
      .then((_) => AppDock.forceHidden.value = false);
}

@immutable
class _Trang {
  const _Trang(this.eyebrow, this.title, this.description, this.asset);
  final String eyebrow, title, description, asset;
}

const _cacTrang = <_Trang>[
  _Trang(
    'KHÔNG GIAN CHO KỶ NIỆM',
    'Giữ điều đáng nhớ.',
    'Gọn thư viện ảnh để những khoảnh khắc yêu thích luôn dễ tìm.',
    'assets/scenes/town.jpg',
  ),
  _Trang(
    'QUÉT & KHÁM PHÁ',
    'Tìm bản trùng.\nNhẹ thư viện.',
    'Cleanify đọc ảnh ngay trên máy, gom những bản trùng và gần giống thành từng nhóm.',
    'assets/scenes/japan.jpg',
  ),
  _Trang(
    'BẠN LUÔN QUYẾT ĐỊNH',
    'Chọn giữ.\nRồi dọn.',
    'Xem lại từng nhóm, bảo vệ ảnh yêu thích. Chỉ khi bạn bấm xóa thì ảnh mới rời thư viện.',
    'assets/scenes/railway.webp',
  ),
];

class GioiThieuFlow extends StatefulWidget {
  const GioiThieuFlow({super.key, this.xemLai = false, this.chiChao = false});
  final bool xemLai;
  final bool chiChao;

  @override
  State<GioiThieuFlow> createState() => _GioiThieuFlowState();
}

class _GioiThieuFlowState extends State<GioiThieuFlow> {
  /// -1 là trang nhận diện, 0..2 là ba bước làm quen.
  late int _buoc = widget.xemLai ? 0 : -1;

  Future<void> _xong() async {
    await Onboarding.danhDauDaXem();
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: _buoc < 0
          ? _TrangVideo(
              onDone: () => widget.chiChao
                  ? Navigator.of(context).maybePop()
                  : setState(() => _buoc = 0),
            )
          : _TrangLamQuen(
              buoc: _buoc,
              onBack: () => setState(() => _buoc -= 1),
              onNext: () {
                if (_buoc >= _cacTrang.length - 1) {
                  _xong();
                } else {
                  setState(() => _buoc += 1);
                }
              },
              onSkip: _xong,
              onChon: (i) => setState(() => _buoc = i),
            ),
    );
  }
}

/// Trang nhận diện: phố kỷ niệm phía dưới, giấy sáng phía trên.
class _TrangNhanDien extends StatefulWidget {
  const _TrangNhanDien({required this.onNext});
  final VoidCallback onNext;

  @override
  State<_TrangNhanDien> createState() => _TrangNhanDienState();
}

class _TrangNhanDienState extends State<_TrangNhanDien>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hien = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return Stack(
      fit: StackFit.expand,
      children: [
        // Ảnh phóng nhẹ rồi lắng lại, như mở cửa vào thành phố.
        AnimatedBuilder(
          animation: hien,
          builder: (context, child) =>
              Transform.scale(scale: 1.10 - 0.10 * hien.value, child: child),
          child: Image.asset(
            'assets/scenes/town.jpg',
            fit: BoxFit.cover,
            alignment: const Alignment(0, 0.24),
            excludeFromSemantics: true,
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 0.17, 0.32, 0.58, 0.77, 1],
              colors: [
                Color(0xFFFBF5E9),
                Color(0xF5FBF5E9),
                Color(0xBBFBF5E9),
                Color(0x00FBF5E9),
                Color(0x40102E34),
                Color(0xCF102E34),
              ],
            ),
          ),
          child: SizedBox.expand(),
        ),
        SafeArea(
          child: FadeTransition(
            opacity: hien,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 0),
              child: Column(
                children: [
                  const Spacer(flex: 14),
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: const Color(0xD9FFFCF3),
                      border: Border.all(color: const Color(0xFFFFF9ED)),
                      borderRadius: BorderRadius.circular(23),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Image.asset(
                        'assets/branding/cleanify-icon.png',
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Cleanify',
                    style: TextStyle(
                      fontSize: 48,
                      height: 1.08,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -2.8,
                      color: Color(0xFF25352E),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Không gian cho kỷ niệm',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Color(0xFF4D5E54),
                    ),
                  ),
                  const Spacer(flex: 26),
                  const Text(
                    'MỞ LỐI CHO KỶ NIỆM',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 2.4,
                      fontWeight: FontWeight.w600,
                      color: Color(0xE6FFF9EC),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Gọn ảnh. Giữ điều đáng nhớ.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 23,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.6,
                      color: Color(0xFFFFF9EC),
                    ),
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      onPressed: widget.onNext,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xEDFFF7E8),
                        foregroundColor: const Color(0xFF263B36),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text(
                        'Bắt đầu',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Ba trang làm quen: tranh trên, chữ dưới, dấu trang và hai nút.
class _TrangLamQuen extends StatelessWidget {
  const _TrangLamQuen({
    required this.buoc,
    required this.onBack,
    required this.onNext,
    required this.onSkip,
    required this.onChon,
  });

  final int buoc;
  final VoidCallback onBack, onNext, onSkip;
  final ValueChanged<int> onChon;

  @override
  Widget build(BuildContext context) {
    final t = _cacTrang[buoc];
    final cao = MediaQuery.sizeOf(context).height;
    final tranh = cao < 740 ? 0.43 : 0.52;
    return GestureDetector(
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v < -120 && buoc < _cacTrang.length - 1) {
          onNext();
        } else if (v > 120 && buoc > 0) {
          onBack();
        }
      },
      child: ColoredBox(
        color: const Color(0xFFF8F4EB),
        child: Column(
          children: [
            SizedBox(
              height: cao * tranh,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    t.asset,
                    key: ValueKey<String>(t.asset),
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, 0.16),
                    excludeFromSemantics: true,
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: -1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00F8F4EB), Color(0xFFF8F4EB)],
                        ),
                      ),
                      child: SizedBox(height: 70, width: double.infinity),
                    ),
                  ),
                  // Dải giấy mờ ở mép trên.
                  //
                  // Tên app (#25352E) và nút "Bỏ qua" nằm thẳng trên tranh, mà
                  // cả ba tranh đều có chỗ sáng chỗ tối ngay vùng đó — tường
                  // xanh, tán lá, vòm đá — nên chữ chìm hẳn, không đọc được.
                  // Mép dưới đã có dải chuyển sang màu giấy rồi; mép trên thì
                  // chưa có gì. Phủ cùng màu giấy #F8F4EB, đậm ở sát mép rồi
                  // tắt dần, để header luôn tách khỏi tranh dù đổi trang.
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0, 0.55, 1],
                          colors: [
                            Color(0xF2F8F4EB),
                            Color(0x8FF8F4EB),
                            Color(0x00F8F4EB),
                          ],
                        ),
                      ),
                      child: SizedBox(
                        height: MediaQuery.paddingOf(context).top + 92,
                        width: double.infinity,
                      ),
                    ),
                  ),
                  // Ghim header lên mép trên.
                  //
                  // SafeArea trước đây là con KHÔNG positioned của Stack
                  // StackFit.expand, nên bị ép cao bằng cả dải tranh. Row
                  // mặc định căn giữa theo trục dọc, thành ra tên app và
                  // nút "Bỏ qua" rơi xuống đúng GIỮA tấm tranh thay vì nằm
                  // trên đầu. Positioned top: 0 cho nó tự cao theo nội dung
                  // và dính mép trên; bottom: false để SafeArea không chừa
                  // thêm lề dưới vô ích ở đây.
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(25, 10, 25, 0),
                        child: Row(
                          children: [
                            const Text(
                              'Cleanify',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.8,
                                color: Color(0xFF25352E),
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: onSkip,
                              style: TextButton.styleFrom(
                                backgroundColor: const Color(0xF2FFFCF3),
                                foregroundColor: const Color(0xFF4A544D),
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                    color: Color(0xFFC8C3B4),
                                  ),
                                  borderRadius: BorderRadius.circular(22),
                                ),
                              ),
                              child: const Text(
                                'Bỏ qua',
                                style: TextStyle(fontSize: 12),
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
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 15, 28, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.eyebrow,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.7,
                        color: Color(0xFF65808A),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      t.title,
                      style: TextStyle(
                        fontSize: cao < 740 ? 28 : 32,
                        height: 1.13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.2,
                        color: const Color(0xFF242522),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      t.description,
                      style: TextStyle(
                        fontSize: cao < 740 ? 14 : 15,
                        height: 1.6,
                        color: const Color(0xFF68716D),
                      ),
                    ),
                    const Spacer(),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < _cacTrang.length; i++)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3.5,
                              ),
                              child: Semantics(
                                button: true,
                                label: 'Trang ${i + 1}',
                                child: GestureDetector(
                                  onTap: () => onChon(i),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    width: i == buoc ? 25 : 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: i == buoc
                                          ? const Color(0xFF2D4449)
                                          : const Color(0xFFD5D8D0),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        if (buoc > 0) ...[
                          OutlinedButton(
                            onPressed: onBack,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF526260),
                              side: const BorderSide(color: Color(0xFFD7D8CF)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: const Text(
                              'Quay lại',
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: SizedBox(
                            height: 54,
                            child: FilledButton(
                              onPressed: onNext,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF263B40),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: Text(
                                buoc == _cacTrang.length - 1
                                    ? 'Bắt đầu'
                                    : 'Tiếp tục',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: MediaQuery.paddingOf(context).bottom + 20),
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

/// Intro video: phát một lần trên toàn màn hình. Chạm bất kỳ đâu để bỏ qua.
class _TrangVideo extends StatefulWidget {
  const _TrangVideo({required this.onDone});
  final VoidCallback onDone;

  @override
  State<_TrangVideo> createState() => _TrangVideoState();
}

class _TrangVideoState extends State<_TrangVideo> {
  late final VideoPlayerController _vc = VideoPlayerController.asset(
    'assets/intro/intro.mp4',
  );
  bool _xong = false;

  @override
  void initState() {
    super.initState();
    _vc.addListener(_theoDoi);
    // Video chỉ là phần trang trí của màn chào, nên dựng không được thì đi tiếp.
    //
    // Thiếu nhánh lỗi thì một lần initialize() thất bại — thiếu codec, asset
    // hỏng, hoặc nền chưa đăng ký plugin — vừa ném lỗi ra ngoài, vừa TREO màn
    // chào vĩnh viễn: onDone chỉ được gọi từ _theoDoi khi video chạy tới hết,
    // mà video không bao giờ chạy. Người dùng ngồi trước màn đen, không đường ra.
    _vc
        .initialize()
        .then((_) {
          if (!mounted) return;
          setState(() {});
          _vc.play();
        })
        .catchError((Object _) {
          if (mounted) _ketThuc();
        });
  }

  void _theoDoi() {
    final v = _vc.value;
    if (v.isInitialized &&
        v.duration > Duration.zero &&
        v.position >= v.duration) {
      _ketThuc();
    }
  }

  void _ketThuc() {
    if (_xong) return;
    _xong = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _vc.removeListener(_theoDoi);
    _vc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = _vc.value;
    return SizedBox.expand(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _ketThuc,
        child: ColoredBox(
          color: const Color(0xFF1B4D63),
          child: v.isInitialized
              ? FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: v.size.width,
                    height: v.size.height,
                    child: VideoPlayer(_vc),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}
