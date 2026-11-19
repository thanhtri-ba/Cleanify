package com.example.cleanify_new

import android.database.Cursor
import android.os.Build
import android.os.Environment
import android.os.StatFs
import android.provider.MediaStore
import android.util.DisplayMetrics
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// Phía Android của kênh `cleanify_new/vision`.
///
/// Cùng tên kênh và cùng tên phương thức với bản iOS trong AppDelegate.swift,
/// nên Dart không phải biết nó đang chạy trên nền nào. Riêng `featurePrints`
/// không có ở đây: đó là API của Apple Vision. Dart gọi nó có điều kiện, và
/// thiếu nó thì gom nhóm vẫn chạy bằng cosine với thời gian chụp.
class MainActivity : FlutterActivity() {

    private val kenh = "cleanify_new/vision"

    /// SQLite chỉ nhận tối đa 999 tham số cho một câu truy vấn.
    private val coLo = 500

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, kenh)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "storage" -> result.success(dungLuongMay())
                    "fileSizes" -> {
                        val ids = call.arguments as? List<*>
                        if (ids == null) {
                            result.success(emptyMap<String, Int>())
                        } else {
                            result.success(kichThuocTep(ids.filterIsInstance<String>()))
                        }
                    }
                    "screenshotFlags" -> {
                        val ids = call.arguments as? List<*>
                        if (ids == null) {
                            result.success(emptyMap<String, Boolean>())
                        } else {
                            result.success(
                                coPhaiAnhManHinh(ids.filterIsInstance<String>()),
                            )
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /// Cờ "ảnh này là ảnh chụp màn hình" cho từng id của MediaStore.
    ///
    /// Android KHÔNG có cột nào tương đương PHAssetMediaSubtypePhotoScreenshot
    /// của iOS — `MediaStore.MediaColumns` chỉ có IS_DOWNLOAD / IS_DRM /
    /// IS_FAVORITE / IS_PENDING / IS_TRASHED — nên phải suy ra. Cả ba tín hiệu
    /// lấy trong MỘT câu query, không phải mở file nào: MediaProvider đã lập
    /// chỉ mục sẵn cả EXIF lúc nó quét đĩa.
    ///
    ///   1. đường dẫn chứa "screenshot" (Pictures/Screenshots, DCIM/Screenshots…)
    ///   2. không có EXIF máy ảnh: phơi sáng, khẩu độ và ISO đều trống
    ///   3. đúng bằng độ phân giải màn hình (hoặc cùng bề rộng mà cao hơn:
    ///      ảnh chụp cuộn)
    ///
    /// Tín hiệu 1 đúng là xong. Không thì cần HAI trong ba tín hiệu còn lại
    /// (2, 3, và "là PNG"). Chỉ xét đường dẫn là không đủ: ảnh chụp màn hình
    /// tải lại từ mạng nằm trong Download/ nên mất tín hiệu 1, nhưng vẫn không
    /// có EXIF và vẫn đúng cỡ màn hình.
    ///
    /// Nghiêng về đoán thừa, giống `isScreenshotAsset` phía Dart: nhận nhầm
    /// ảnh camera thành ảnh màn hình chỉ làm nó được so bằng dHash thay vì
    /// cosine, còn đoán thiếu thì hai ảnh màn hình khác nội dung vẫn cho cosine
    /// 0,99 và bị gom nhầm vào cùng một nhóm.
    @Suppress("DEPRECATION") // MediaColumns.DATA, chỉ dùng cho máy dưới API 29.
    private fun coPhaiAnhManHinh(ids: List<String>): Map<String, Boolean> {
        val out = HashMap<String, Boolean>()
        if (ids.isEmpty()) return out
        val (rongManHinh, caoManHinh) = kichThuocManHinh()
        val uri = MediaStore.Files.getContentUri("external")
        // RELATIVE_PATH và mấy cột EXIF chỉ có từ API 29. Hỏi cột không tồn tại
        // là query ném lỗi, nên máy cũ hơn thì xin DATA thay vì RELATIVE_PATH
        // và chịu mất tín hiệu EXIF.
        val moi = Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q
        val cot = if (moi) {
            arrayOf(
                MediaStore.MediaColumns._ID,
                MediaStore.MediaColumns.WIDTH,
                MediaStore.MediaColumns.HEIGHT,
                MediaStore.MediaColumns.MIME_TYPE,
                MediaStore.MediaColumns.RELATIVE_PATH,
                MediaStore.Images.ImageColumns.EXPOSURE_TIME,
                MediaStore.Images.ImageColumns.F_NUMBER,
                MediaStore.Images.ImageColumns.ISO,
            )
        } else {
            arrayOf(
                MediaStore.MediaColumns._ID,
                MediaStore.MediaColumns.WIDTH,
                MediaStore.MediaColumns.HEIGHT,
                MediaStore.MediaColumns.MIME_TYPE,
                MediaStore.MediaColumns.DATA,
            )
        }
        for (lo in ids.chunked(coLo)) {
            val choTrong = lo.joinToString(",") { "?" }
            val dieuKien = "${MediaStore.MediaColumns._ID} IN ($choTrong)"
            try {
                contentResolver.query(uri, cot, dieuKien, lo.toTypedArray(), null)?.use { c ->
                    val iId = c.getColumnIndexOrThrow(MediaStore.MediaColumns._ID)
                    while (c.moveToNext()) {
                        out[c.getString(iId)] =
                            doanAnhManHinh(c, rongManHinh, caoManHinh)
                    }
                }
            } catch (e: Exception) {
                // Thiếu quyền, id lạ, hoặc ROM không có một cột nào ở trên: bỏ
                // lô này. Dart rơi về đoán theo đường dẫn cho những id thiếu.
            }
        }
        return out
    }

    @Suppress("DEPRECATION") // MediaColumns.DATA, như trên.
    private fun doanAnhManHinh(c: Cursor, rong: Int, cao: Int): Boolean {
        val duong = (chu(c, MediaStore.MediaColumns.RELATIVE_PATH) + "/" +
            chu(c, MediaStore.MediaColumns.DATA)).lowercase()
        if (duong.contains("screenshot")) return true

        val khongExif =
            chu(c, MediaStore.Images.ImageColumns.EXPOSURE_TIME).isEmpty() &&
                chu(c, MediaStore.Images.ImageColumns.F_NUMBER).isEmpty() &&
                chu(c, MediaStore.Images.ImageColumns.ISO).isEmpty()
        val w = so(c, MediaStore.MediaColumns.WIDTH)
        val h = so(c, MediaStore.MediaColumns.HEIGHT)
        val dungCoManHinh = rong > 0 && cao > 0 && w > 0 && h > 0 &&
            ((w == rong && h >= cao) || (w == cao && h == rong))
        // KHÔNG tính "là PNG" làm một phiếu nữa. Luật cũ ("hai trong ba") gắn
        // cờ cho gần như mọi ảnh PNG tải từ mạng, vì ảnh tải về đã bị gỡ EXIF
        // nên tự khắc đủ hai phiếu. Mà gắn cờ SAI còn tệ hơn không gắn:
        // `grouping` tách camera với ảnh màn hình thành hai danh sách KHÔNG so
        // chéo, nên một bản copy bị gắn cờ sai thì không bao giờ gom được với
        // ảnh gốc, dù cosine bằng 1,0. Giữ đúng hai tín hiệu khó cùng sai.
        return khongExif && dungCoManHinh
    }

    /// Chuỗi của một cột; "" khi câu query không xin cột đó hoặc giá trị trống.
    private fun chu(c: Cursor, ten: String): String {
        val i = c.getColumnIndex(ten)
        if (i < 0 || c.isNull(i)) return ""
        return try {
            c.getString(i) ?: ""
        } catch (e: Exception) {
            ""
        }
    }

    private fun so(c: Cursor, ten: String): Int {
        val i = c.getColumnIndex(ten)
        if (i < 0 || c.isNull(i)) return 0
        return try {
            c.getInt(i)
        } catch (e: Exception) {
            0
        }
    }

    /// Độ phân giải thật của màn hình (rộng, cao) theo điểm ảnh; (0, 0) khi
    /// không đọc được. Lấy cửa sổ LỚN NHẤT nên chia đôi màn hay máy gập vẫn ra
    /// số của màn hình vật lý — đúng cái mà ảnh chụp màn hình mang.
    private fun kichThuocManHinh(): Pair<Int, Int> {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                val b = windowManager.maximumWindowMetrics.bounds
                b.width() to b.height()
            } else {
                val m = DisplayMetrics()
                @Suppress("DEPRECATION")
                windowManager.defaultDisplay.getRealMetrics(m)
                m.widthPixels to m.heightPixels
            }
        } catch (e: Exception) {
            0 to 0
        }
    }

    /// Tổng và còn trống của phân vùng dữ liệu, theo byte.
    ///
    /// Dùng phân vùng data chứ không phải thẻ nhớ ngoài: đó là chỗ ảnh và app
    /// thật sự nằm, và là con số Android hiện trong phần Bộ nhớ của Cài đặt.
    private fun dungLuongMay(): Map<String, Long> {
        return try {
            val s = StatFs(Environment.getDataDirectory().path)
            mapOf(
                "total" to s.blockCountLong * s.blockSizeLong,
                "free" to s.availableBlocksLong * s.blockSizeLong,
            )
        } catch (e: Exception) {
            emptyMap()
        }
    }

    /// Dung lượng từng ảnh theo id của MediaStore (chính là id photo_manager dùng).
    private fun kichThuocTep(ids: List<String>): Map<String, Long> {
        val out = HashMap<String, Long>()
        if (ids.isEmpty()) return out
        val uri = MediaStore.Files.getContentUri("external")
        val cot = arrayOf(MediaStore.MediaColumns._ID, MediaStore.MediaColumns.SIZE)
        for (lo in ids.chunked(coLo)) {
            val choTrong = lo.joinToString(",") { "?" }
            val dieuKien = "${MediaStore.MediaColumns._ID} IN ($choTrong)"
            try {
                contentResolver.query(uri, cot, dieuKien, lo.toTypedArray(), null)?.use { c ->
                    val iId = c.getColumnIndexOrThrow(MediaStore.MediaColumns._ID)
                    val iCo = c.getColumnIndexOrThrow(MediaStore.MediaColumns.SIZE)
                    while (c.moveToNext()) {
                        val co = c.getLong(iCo)
                        if (co > 0) out[c.getString(iId)] = co
                    }
                }
            } catch (e: Exception) {
                // Thiếu quyền hoặc id lạ: bỏ lô này, giao diện chỉ mất con số byte.
            }
        }
        return out
    }
}
