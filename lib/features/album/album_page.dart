import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../core/scanner/scan_service.dart';
import '../../theme/pal.dart';
import '../shell/anh_nho.dart';
import 'album_store.dart';

String _ngay(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}';

/// Màn "Không gian kỷ niệm": danh sách album của người dùng. Chỉ Android.
class AlbumPage extends StatelessWidget {
  const AlbumPage({super.key, required this.service});

  final ScanService service;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Scaffold(
      backgroundColor: p.page,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: ValueListenableBuilder<List<Album>>(
            valueListenable: Albums.value,
            builder: (context, ds, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DauTrang(
                  tieu: 'Không gian kỷ niệm',
                  pal: p,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(height: 18),
                _TheGioiThieu(pal: p),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Text(
                      '${ds.length} album',
                      style: TextStyle(fontSize: 15, color: p.mute),
                    ),
                    const Spacer(),
                    _NutDen(
                      label: 'Tạo album',
                      pal: p,
                      onTap: () => _hoiTen(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ds.isEmpty
                      ? Center(
                          child: Text(
                            'Chưa có album nào. Bấm "Tạo album" để bắt đầu.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: p.mute),
                          ),
                        )
                      : GridView.builder(
                          itemCount: ds.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                                childAspectRatio: .78,
                              ),
                          itemBuilder: (context, i) => _TheAlbum(
                            album: ds[i],
                            service: service,
                            pal: p,
                          ),
                        ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Album lưu trên máy này, riêng với thư viện quét và dọn. '
                  'Xóa dữ liệu ứng dụng sẽ xóa album; tệp gốc vẫn ở trên máy.',
                  style: TextStyle(fontSize: 12, height: 1.5, color: p.mute),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _hoiTen(BuildContext context) async {
    final ten = await showDialog<String>(
      context: context,
      builder: (ctx) => const _HoiTenAlbum(),
    );
    if (ten == null || ten.trim().isEmpty) return;
    await Albums.tao(ten.trim());
  }
}

/// Màn chi tiết một album: ảnh trong album và nút thêm ảnh từ thư viện đã quét.
class AlbumChiTietPage extends StatelessWidget {
  const AlbumChiTietPage({
    super.key,
    required this.service,
    required this.albumId,
  });

  final ScanService service;
  final String albumId;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Scaffold(
      backgroundColor: p.page,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: ValueListenableBuilder<List<Album>>(
            valueListenable: Albums.value,
            builder: (context, ds, _) {
              final a = ds.cast<Album?>().firstWhere(
                (x) => x?.id == albumId,
                orElse: () => null,
              );
              if (a == null) {
                return Center(
                  child: Text(
                    'Album này đã không còn.',
                    style: TextStyle(color: p.mute),
                  ),
                );
              }
              final theoId = {for (final x in service.tatCaAnh) x.id: x};
              final anh = [
                for (final id in a.ids)
                  if (theoId[id] != null) theoId[id]!,
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DauTrang(
                    tieu: a.ten,
                    pal: p,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        '${a.ids.length} ảnh · ${_ngay(a.tao)}',
                        style: TextStyle(fontSize: 14, color: p.mute),
                      ),
                      const Spacer(),
                      _NutDen(
                        label: 'Thêm ảnh',
                        pal: p,
                        onTap: () => _chonAnh(context, a, theoId.values.toList()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: anh.isEmpty
                        ? Center(
                            child: Text(
                              'Album chưa có ảnh. Bấm "Thêm ảnh" để chọn từ '
                              'những ảnh đã quét.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 14, color: p.mute),
                            ),
                          )
                        : GridView.builder(
                            itemCount: anh.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                            itemBuilder: (_, i) => AnhNho(
                              anh[i],
                              canh: 120,
                              banKinh: 12,
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _chonAnh(
    BuildContext context,
    Album a,
    List<AssetEntity> nguon,
  ) async {
    if (nguon.isEmpty) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('Chưa có ảnh đã quét. Hãy quét thư viện trước.'),
        ),
      );
      return;
    }
    final chon = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _ChonAnhSheet(nguon: nguon, daCo: a.ids.toSet()),
    );
    if (chon == null || chon.isEmpty) return;
    await Albums.themAnh(a, chon);
  }
}

class _ChonAnhSheet extends StatefulWidget {
  const _ChonAnhSheet({required this.nguon, required this.daCo});

  final List<AssetEntity> nguon;
  final Set<String> daCo;

  @override
  State<_ChonAnhSheet> createState() => _ChonAnhSheetState();
}

class _ChonAnhSheetState extends State<_ChonAnhSheet> {
  final Set<String> _chon = {};

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final cao = MediaQuery.sizeOf(context).height * 0.75;
    return SizedBox(
      height: cao,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  'Chọn ảnh (${_chon.length})',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
                const Spacer(),
                _NutDen(
                  label: 'Thêm',
                  pal: p,
                  onTap: _chon.isEmpty
                      ? null
                      : () => Navigator.of(context).pop(_chon),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                itemCount: widget.nguon.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                    ),
                itemBuilder: (_, i) {
                  final a = widget.nguon[i];
                  final da = widget.daCo.contains(a.id);
                  final dang = _chon.contains(a.id);
                  return GestureDetector(
                    onTap: da
                        ? null
                        : () => setState(() {
                            dang ? _chon.remove(a.id) : _chon.add(a.id);
                          }),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AnhNho(a, canh: 100, banKinh: 10),
                        if (da || dang)
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0x66000000),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              da ? Icons.check_circle : Icons.check_circle_outline,
                              color: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TheAlbum extends StatelessWidget {
  const _TheAlbum({
    required this.album,
    required this.service,
    required this.pal,
  });

  final Album album;
  final ScanService service;
  final Pal pal;

  @override
  Widget build(BuildContext context) {
    AssetEntity? bia;
    if (album.ids.isNotEmpty) {
      for (final a in service.tatCaAnh) {
        if (a.id == album.ids.first) {
          bia = a;
          break;
        }
      }
    }
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              AlbumChiTietPage(service: service, albumId: album.id),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: bia != null
                  ? AnhNho(bia, canh: 220, banKinh: 18)
                  : ColoredBox(
                      color: pal.chip,
                      child: Center(
                        child: Icon(Icons.photo_outlined, color: pal.mute),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            album.ten,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: pal.ink,
            ),
          ),
          Text(
            '${album.ids.length} ảnh · ${_ngay(album.tao)}',
            style: TextStyle(fontSize: 12, color: pal.mute),
          ),
        ],
      ),
    );
  }
}

class _TheGioiThieu extends StatelessWidget {
  const _TheGioiThieu({required this.pal});

  final Pal pal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: pal.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ALBUM CÁ NHÂN',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
              color: pal.mute,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Những điều muốn giữ.',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -.6,
              color: pal.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Gom khoảnh khắc theo cách của bạn.',
            style: TextStyle(fontSize: 14, color: pal.mute),
          ),
        ],
      ),
    );
  }
}

class _DauTrang extends StatelessWidget {
  const _DauTrang({
    required this.tieu,
    required this.pal,
    required this.onBack,
  });

  final String tieu;
  final Pal pal;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onBack,
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: pal.card,
              shape: BoxShape.circle,
              border: Border.all(color: pal.line),
            ),
            child: Ico('lui', size: 20, color: pal.ink),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            tieu,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -.5,
              color: pal.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _NutDen extends StatelessWidget {
  const _NutDen({required this.label, required this.pal, required this.onTap});

  final String label;
  final Pal pal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final on = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? pal.accent : pal.chip,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: on ? pal.onAccent : pal.mute,
          ),
        ),
      ),
    );
  }
}

class _HoiTenAlbum extends StatefulWidget {
  const _HoiTenAlbum();

  @override
  State<_HoiTenAlbum> createState() => _HoiTenAlbumState();
}

class _HoiTenAlbumState extends State<_HoiTenAlbum> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tạo album'),
      content: TextField(
        controller: _c,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Tên album'),
        onSubmitted: (v) => Navigator.of(context).pop(v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_c.text),
          child: const Text('Tạo'),
        ),
      ],
    );
  }
}
