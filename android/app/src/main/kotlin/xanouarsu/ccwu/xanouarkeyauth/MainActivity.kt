package xanouarsu.ccwu.xanouarkeyauth

import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "xanouarsu.ccwu.xanouarkeyauth/device"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getDeviceInfo" -> {
                        val androidId = Settings.Secure.getString(
                            contentResolver,
                            Settings.Secure.ANDROID_ID
                        ) ?: "unknown"

                        val info = mapOf(
                            "androidId" to androidId,
                            "model" to (Build.MODEL ?: "unknown"),
                            "manufacturer" to (Build.MANUFACTURER ?: "unknown"),
                            "sdkInt" to Build.VERSION.SDK_INT
                        )
                        result.success(info)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
