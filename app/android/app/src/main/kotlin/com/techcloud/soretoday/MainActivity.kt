package com.techcloud.soretoday

import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// A fragment activity: Health Connect's permission screen (the health
// plugin) is started through the AndroidX activity result API.
class MainActivity : FlutterFragmentActivity() {
    private val backupFolder = BackupFolder(this)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The automatic backup's folder (lib/data/auto_backup/).
        backupFolder.attach(flutterEngine.dartExecutor.binaryMessenger)
        // The rest timer keeps the app running through a rest
        // (RestKeepAwake in Dart).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "soretoday/rest_keep_awake")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hold" -> result.success(
                        RestKeepAwakeService.hold(
                            applicationContext,
                            call.argument<Number>("until")?.toLong() ?: 0L,
                            call.argument<String>("title") ?: "",
                            call.argument<String>("body") ?: "",
                        ),
                    )
                    "release" -> {
                        RestKeepAwakeService.release(applicationContext)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("The folder picker answers here.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (!backupFolder.onActivityResult(requestCode, resultCode, data)) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
        }
    }
}
