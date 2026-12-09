import 'package:flutter/material.dart';

import '../../theme/paper.dart';
import '../../theme/pal.dart';

/// Màn "Cá nhân hóa" theo bản HTML: xem trước khung cảnh trang chủ và chọn
/// một trong các khung cảnh. Chỉ Android.
class CaNhanHoaPage extends StatelessWidget {
  const CaNhanHoaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Scaffold(
      backgroundColor: p.page,
      body: SafeArea(
        child: ValueListenableBuilder<String>(
          valueListenable: Sceneries.chon,
          builder: (context, id, _) {
            final dangChon = Sceneries.hienTai;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: p.card,
                          shape: BoxShape.circle,
                          border: Border.all(color: p.line),
                        ),
                        child: Ico('lui', size: 20, color: p.ink),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Cá nhân hóa',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.5,
                        color: p.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                // Xem trước: đúng khung cảnh đang chọn.
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox(
                    height: 190,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(dangChon.asset, fit: BoxFit.cover),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: .45),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'HOME CỦA BẠN',
                                style: TextStyle(
                                  fontSize: 11,
                                  letterSpacing: 2,
                                  color: Colors.white70,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Giữ điều đáng nhớ.',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Chọn khung cảnh',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: .86,
                  children: [
                    for (final s in Sceneries.all)
                      _OKhungCanh(
                        scene: s,
                        chon: s.id == id,
                        pal: p,
                        onTap: () => Sceneries.set(s.id),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OKhungCanh extends StatelessWidget {
  const _OKhungCanh({
    required this.scene,
    required this.chon,
    required this.pal,
    required this.onTap,
  });

  final Scenery scene;
  final bool chon;
  final Pal pal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: pal.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: chon ? pal.ink : pal.line,
            width: chon ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(scene.asset, fit: BoxFit.cover),
                  ),
                  if (chon)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: pal.accent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          size: 15,
                          color: pal.onAccent,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              scene.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: pal.ink),
            ),
          ],
        ),
      ),
    );
  }
}
