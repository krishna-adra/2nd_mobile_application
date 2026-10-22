package com.secondcareers.second_careers

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DOWNLOADS_CHANNEL)
            .setMethodCallHandler(DownloadsChannel(applicationContext))
    }

    private companion object {
        const val DOWNLOADS_CHANNEL = "com.secondcareers.second_careers/downloads"
    }
}
