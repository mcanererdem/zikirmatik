package com.mcanererdem.zikirmatik

import android.content.Context
import android.content.res.Configuration
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale
import java.util.TimeZone

class MainActivity: FlutterActivity() {
    override fun attachBaseContext(newBase: Context) {
        super.attachBaseContext(wrapSavedAppLocale(newBase))
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.example.zikirmatik/timezone")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getLocalTimezoneId" -> {
                        val tzId = TimeZone.getDefault().id
                        result.success(tzId)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun wrapSavedAppLocale(context: Context): Context {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val saved = prefs.getString("flutter.language_code", null)
            ?: prefs.getString("flutter.language", null)
        val code = saved?.trim().orEmpty()
        if (code.isEmpty()) return context

        val locale = Locale.forLanguageTag(code)
        Locale.setDefault(locale)
        val config = Configuration(context.resources.configuration)
        config.setLocale(locale)
        return context.createConfigurationContext(config)
    }
}
