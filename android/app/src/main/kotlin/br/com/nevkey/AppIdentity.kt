package br.com.nevkey

import android.app.Activity
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

internal class AppIdentity(private val activity: Activity) {
    private val manager = activity.packageManager
    private val components = mapOf(
        "original" to component("LauncherOriginal"),
        "black" to component("LauncherBlack"),
        "white" to component("LauncherWhite"),
    )

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "getIcon" -> result.success(currentIcon())
                "setIcon" -> {
                    val icon = call.arguments as? String
                    if (icon !in components.keys) {
                        result.error("invalid_icon", null, null)
                        return
                    }
                    selectIcon(requireNotNull(icon))
                    result.success(null)
                }
                "version" -> result.success(version())
                "openBrowser" -> {
                    openBrowser(call.arguments as? String)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (_: Exception) {
            result.error("identity_unavailable", null, null)
        }
    }

    private fun component(name: String) =
        ComponentName(activity, "${MainActivity::class.java.name.substringBeforeLast('.')}.$name")

    private fun enabled(icon: String): Boolean {
        val state = manager.getComponentEnabledSetting(components.getValue(icon))
        return state == PackageManager.COMPONENT_ENABLED_STATE_ENABLED ||
            state == PackageManager.COMPONENT_ENABLED_STATE_DEFAULT && icon == "original"
    }

    private fun currentIcon(): String {
        val active = components.keys.filter(::enabled)
        val icon = active.singleOrNull() ?: active.firstOrNull() ?: "original"
        if (active.size != 1) selectIcon(icon)
        return icon
    }

    private fun selectIcon(selected: String) {
        val changes = components.keys.filter { enabled(it) != (it == selected) }
        if (changes.isEmpty()) return
        val flags = PackageManager.DONT_KILL_APP
        fun state(enable: Boolean) = if (enable)
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        else
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED

        if (Build.VERSION.SDK_INT >= 33) {
            manager.setComponentEnabledSettings(changes.map { icon ->
                PackageManager.ComponentEnabledSetting(
                    components.getValue(icon), state(icon == selected), flags,
                )
            })
        } else {
            // Enable the destination first so an interrupted update keeps an entry.
            val previous = components.keys.associateWith {
                manager.getComponentEnabledSetting(components.getValue(it))
            }
            try {
                for (icon in changes.sortedBy { it != selected }) {
                    manager.setComponentEnabledSetting(
                        components.getValue(icon), state(icon == selected), flags,
                    )
                }
            } catch (error: Exception) {
                for (icon in components.keys.sortedBy { icon ->
                    previous[icon] != PackageManager.COMPONENT_ENABLED_STATE_ENABLED &&
                        (icon != "original" || previous[icon] != PackageManager.COMPONENT_ENABLED_STATE_DEFAULT)
                }) {
                    runCatching {
                        manager.setComponentEnabledSetting(
                            components.getValue(icon), previous.getValue(icon), flags,
                        )
                    }
                }
                throw error
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun version(): String {
        val info = manager.getPackageInfo(activity.packageName, 0)
        val code = if (Build.VERSION.SDK_INT >= 28) info.longVersionCode else info.versionCode.toLong()
        return "${info.versionName}+$code"
    }

    private fun openBrowser(url: String?) {
        val uri = Uri.parse(requireNotNull(url))
        require(uri.scheme == "https" && uri.encodedAuthority == "github.com")
        require(uri.encodedQuery == null && uri.encodedFragment == null)
        val path = uri.encodedPath.orEmpty()
        val repository = Regex("/[A-Za-z0-9][A-Za-z0-9-]*/[A-Za-z0-9][A-Za-z0-9._-]*")
        require(path == "/DarkNeves" || repository.matches(path))
        val browser = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_APP_BROWSER)
        val intent = Intent(Intent.ACTION_VIEW, uri).apply {
            addCategory(Intent.CATEGORY_BROWSABLE)
            selector = browser
        }
        activity.startActivity(intent)
    }
}
