package com.rai515515.pzzle

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.rai515515.pzzle/preferences")
            .setMethodCallHandler { call, result ->
                val preferences = getSharedPreferences("pzzle", Context.MODE_PRIVATE)
                when (call.method) {
                    "getString" -> result.success(preferences.getString(call.argument("key"), null))
                    "setString" -> {
                        preferences.edit().putString(call.argument("key"), call.argument("value")).apply()
                        result.success(null)
                    }
                    "remove" -> {
                        preferences.edit().remove(call.argument<String>("key")).apply()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
