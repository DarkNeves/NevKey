package br.com.nevkey

import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.os.PersistableBundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "br.com.nevkey/clipboard")
            .setMethodCallHandler { call, result ->
                if (call.method != "copy") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val value = call.arguments as? String
                if (value.isNullOrEmpty()) {
                    result.error("invalid_clip", "A nonempty text value is required.", null)
                    return@setMethodCallHandler
                }
                val clip = ClipData.newPlainText("NevKey", value)
                clip.description.extras = PersistableBundle().apply {
                    // The string key is also supported on pre-API 33 builds.
                    putBoolean("android.content.extra.IS_SENSITIVE", true)
                }
                val clipboard = getSystemService(ClipboardManager::class.java)
                if (clipboard == null) {
                    result.error("clipboard_unavailable", "Android clipboard unavailable.", null)
                    return@setMethodCallHandler
                }
                clipboard.setPrimaryClip(clip)
                result.success(null)
            }
    }
}
