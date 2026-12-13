package br.com.nevkey

import android.app.Activity
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Rect
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors
import kotlin.math.max
import kotlin.math.roundToInt

internal class LogoPicker(private val activity: Activity) {
    private val worker = Executors.newSingleThreadExecutor()
    private var pending: MethodChannel.Result? = null

    @Suppress("DEPRECATION")
    fun pick(reply: MethodChannel.Result) {
        if (pending != null) {
            reply.error("logo_picker_busy", null, null)
            return
        }
        val photo = if (Build.VERSION.SDK_INT >= 33) Intent(MediaStore.ACTION_PICK_IMAGES) else null
        val intent = (photo ?: Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE))
            .setType("image/*")
        pending = reply
        try {
            activity.startActivityForResult(intent, REQUEST)
        } catch (_: Exception) {
            pending = null
            reply.error("logo_picker_unavailable", null, null)
        }
    }

    fun activityResult(request: Int, outcome: Int, data: Intent?): Boolean {
        if (request != REQUEST) return false
        val reply = pending ?: return true
        val uri = data?.data
        if (outcome != Activity.RESULT_OK || uri == null) {
            pending = null
            reply.success(null)
            return true
        }
        worker.execute {
            val result = try { normalize(uri) } catch (_: Exception) { null }
            activity.runOnUiThread {
                if (pending === reply) {
                    pending = null
                    if (result == null) reply.error("logo_image_invalid", null, null)
                    else reply.success(result)
                }
            }
        }
        return true
    }

    private fun normalize(uri: Uri): ByteArray? {
        if (uri.scheme != "content") return null
        val input = activity.contentResolver.openInputStream(uri)?.use { source ->
            val sink = ByteArrayOutputStream()
            val buffer = ByteArray(8192)
            while (true) {
                val count = source.read(buffer)
                if (count < 0) break
                if (sink.size() + count > MAX_INPUT) return null
                sink.write(buffer, 0, count)
            }
            sink.toByteArray()
        } ?: return null
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(input, 0, input.size, bounds)
        val width = bounds.outWidth
        val height = bounds.outHeight
        if (width !in 1..8192 || height !in 1..8192 || width.toLong() * height > 24_000_000 ||
            bounds.outMimeType !in setOf("image/png", "image/jpeg", "image/webp", "image/heif", "image/avif")) return null
        val options = BitmapFactory.Options()
        while (max(width, height) / options.inSampleSize.coerceAtLeast(1) > EDGE * 2) {
            options.inSampleSize = options.inSampleSize.coerceAtLeast(1) * 2
        }
        val bitmap = BitmapFactory.decodeByteArray(input, 0, input.size, options) ?: return null
        val ratio = (EDGE.toFloat() / max(bitmap.width, bitmap.height)).coerceAtMost(1f)
        val normalized = Bitmap.createBitmap(
            (bitmap.width * ratio).roundToInt().coerceAtLeast(1),
            (bitmap.height * ratio).roundToInt().coerceAtLeast(1),
            Bitmap.Config.ARGB_8888,
        )
        try {
            val destination = Rect(0, 0, normalized.width, normalized.height)
            Canvas(normalized).drawBitmap(bitmap, null, destination, Paint(Paint.FILTER_BITMAP_FLAG))
            val output = ByteArrayOutputStream()
            return if (normalized.compress(Bitmap.CompressFormat.PNG, 100, output)) output.toByteArray() else null
        } finally {
            normalized.recycle()
            bitmap.recycle()
        }
    }

    fun close() {
        pending?.success(null)
        pending = null
        worker.shutdownNow()
    }

    private companion object {
        const val REQUEST = 7163
        const val EDGE = 128
        const val MAX_INPUT = 6 * 1024 * 1024
    }
}
