package com.example.cleanify_new

import android.os.Environment
import android.os.StatFs
import android.provider.MediaStore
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
                    else -> result.notImplemented()
                }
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
