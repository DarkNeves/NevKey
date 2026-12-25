package br.com.nevkey

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.os.SystemClock
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.UUID

class MainActivity : FlutterActivity() {
    private var bridge: VaultBridge? = null
    private var logoPicker: LogoPicker? = null
    private val timer = Handler(Looper.getMainLooper())
    private var clipOwner: String? = null
    private var clipExpires = 0L

    override fun onCreate(savedInstanceState: Bundle?) {
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= 33) setRecentsScreenshotEnabled(false)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        val identity = AppIdentity(this)
        MethodChannel(messenger, "br.com.nevkey/identity").setMethodCallHandler(identity::handle)
        bridge = VaultBridge(this).also { vault ->
            MethodChannel(messenger, "br.com.nevkey/vault").setMethodCallHandler(vault::handle)
        }
        logoPicker = LogoPicker(this).also { picker ->
            MethodChannel(messenger, "br.com.nevkey/logo-picker").setMethodCallHandler { call, reply ->
                if (call.method == "pick") picker.pick(reply) else reply.notImplemented()
            }
        }
        MethodChannel(messenger, "br.com.nevkey/clipboard").setMethodCallHandler { call, result ->
            if (call.method != "copy") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val value = call.argument<String>("value")
            val seconds = call.argument<Int>("seconds") ?: 30
            val clipboard = getSystemService(ClipboardManager::class.java)
            if (value.isNullOrEmpty() || clipboard == null || seconds !in setOf(0, 15, 30, 60)) {
                result.error("invalid_clip", null, null)
                return@setMethodCallHandler
            }
            try {
                val token = UUID.randomUUID().toString()
                val clip = ClipData.newPlainText("NevKey", value)
                clip.description.extras = PersistableBundle().apply {
                    putBoolean("android.content.extra.IS_SENSITIVE", true)
                    putString(CLIP_OWNER, token)
                }
                clipboard.setPrimaryClip(clip)
                timer.removeCallbacksAndMessages(null)
                clipOwner = if (seconds == 0) null else token
                clipExpires = SystemClock.elapsedRealtime() + seconds * 1000L
                if (seconds > 0) timer.postDelayed(::clearExpiredClip, seconds * 1000L)
                result.success(null)
            } catch (_: Exception) {
                result.error("clipboard_unavailable", null, null)
            }
        }
    }

    private fun clearExpiredClip() {
        val owner = clipOwner ?: return
        if (!hasWindowFocus() || SystemClock.elapsedRealtime() < clipExpires) return
        val clipboard = getSystemService(ClipboardManager::class.java) ?: return
        try {
            if (clipboard.primaryClipDescription?.extras?.getString(CLIP_OWNER) == owner) {
                if (Build.VERSION.SDK_INT >= 28) clipboard.clearPrimaryClip()
                else clipboard.setPrimaryClip(ClipData.newPlainText("", ""))
            }
        } catch (_: SecurityException) {
            return
        }
        clipOwner = null
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) clearExpiredClip()
    }

    @Deprecated("Uses FlutterActivity's result routing for the document picker")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (logoPicker?.activityResult(requestCode, resultCode, data) != true &&
            bridge?.activityResult(requestCode, resultCode, data) != true) {
            super.onActivityResult(requestCode, resultCode, data)
        }
    }

    override fun onDestroy() {
        timer.removeCallbacksAndMessages(null)
        bridge?.close()
        logoPicker?.close()
        super.onDestroy()
    }

    private companion object {
        const val CLIP_OWNER = "br.com.nevkey.clip.owner"
    }
}
