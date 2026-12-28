package com.rnquestlog.app

import android.os.Build
import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "rn_questlog/device")
            .setMethodCallHandler { call, result ->
                if (call.method == "copied") {
                    // Android 13 ke atas sudah menampilkan popup salinnya sendiri.
                    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
                        Toast.makeText(this, call.arguments as String, Toast.LENGTH_SHORT).show()
                    }
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }
}
