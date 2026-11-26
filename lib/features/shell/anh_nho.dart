import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../theme/app_icon.dart';
import '../../theme/app_icons.dart';
import '../../theme/pastel_scheme.dart';

/// Ảnh nhỏ từ thư viện, có bộ nhớ đệm chung.
///
/// PhotoKit trả thumbnail bất đồng bộ, và một trang kết quả có thể hỏi vài trăm
/// ảnh trong lúc model vẫn đang chạy. Nên: đệm theo `id@cạnh` để cuộn qua cuộn
/// lại không hỏi lại, và chặn số mục để không phình bộ nhớ.
class AnhNho extends StatelessWidget {
  const AnhNho(this.asset, {super.key, this.canh = 120, this.banKinh = 12});

  final AssetEntity asset;
  final double canh;
  final double banKinh;

  static final Map<String, Future<Uint8List?>> _dem = {};
  static const _gioiHan = 400;

  static Future<Uint8List?> _tai(AssetEntity a, int px) {
    final khoa = '${a.id}@$px';
    final co = _dem[khoa];
    if (co != null) return co;
    if (_dem.length >= _gioiHan) _dem.remove(_dem.keys.first);
    // KHÔNG giữ lần tải thất bại trong đệm. Trên Android thumbnail trả null khi
    // ảnh nằm ngoài tập quyền hạn chế, khi file đã mất, hoặc khi MediaStore
    // chưa ghi xong. Giữ lại cái future null đó thì ô ảnh trống nằm luôn tới
    // hết phiên, kể cả khi lần sau đã đọc được — đúng hiện tượng "thẻ nhóm có
    // mấy ô trống".
    late final Future<Uint8List?> f;
    f = a
        .thumbnailDataWithSize(ThumbnailSize(px, px))
        .then((bytes) {
          if (bytes == null || bytes.isEmpty) {
            if (_dem[khoa] == f) _dem.remove(khoa);
            return null;
          }
          return bytes;
        })
        .onError<Object>((_, _) {
          if (_dem[khoa] == f) _dem.remove(khoa);
          return null;
        });
    _dem[khoa] = f;
    return f;
  }

  static void xoaDem() => _dem.clear();

  @override
  Widget build(BuildContext context) {
    final t = PastelScheme.of(context);
    final px = (canh * MediaQuery.devicePixelRatioOf(context))
        .clamp(120.0, 720.0)
        .round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(banKinh),
      child: SizedBox(
        width: canh,
        height: canh,
        child: FutureBuilder<Uint8List?>(
          future: _tai(asset, px),
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return Container(color: t.chip);
            }
            if (snap.data == null) {
              // Nói rõ là KHÔNG ĐỌC ĐƯỢC, đừng để một ô màu trống trông như
              // lỗi giao diện. Cuộn qua rồi cuộn lại là thử tải lần nữa.
              return Container(
                color: t.chip,
                alignment: Alignment.center,
                child: AppIcon(
                  AppIcons.warningAmberRounded,
                  size: canh < 64 ? 14 : 18,
                  color: t.mute,
                ),
              );
            }
            return Image.memory(
              snap.data!,
              width: canh,
              height: canh,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            );
          },
        ),
      ),
    );
  }
}
