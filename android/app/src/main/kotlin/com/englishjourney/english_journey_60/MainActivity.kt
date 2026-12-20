package com.englishjourney.english_journey_60

import android.content.Intent
import com.englishjourney.english_journey_60.widget.WidgetRefresh
import com.englishjourney.english_journey_60.widget.WordOfDayWidgetProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    /** قناة الودجت: طلب إعادة رسم الودجت بعد ما كتبدل البيانات. */
    private var launchSink: EventChannel.EventSink? = null

    /** طلب فتح شاشة معينة جا من الودجت قبل ما يكون Flutter واجد. */
    private var pendingTarget: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, "befahm/widget").setMethodCallHandler { call, result ->
            when (call.method) {
                "refresh" -> {
                    WidgetRefresh.refresh(applicationContext)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(messenger, "befahm/launch").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    launchSink = events
                    val target = pendingTarget
                    if (target != null) {
                        events?.success(target)
                        pendingTarget = null
                    }
                }

                override fun onCancel(arguments: Any?) {
                    launchSink = null
                }
            },
        )

        pendingTarget = intent?.getStringExtra(WordOfDayWidgetProvider.EXTRA_OPEN_TARGET)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val target = intent.getStringExtra(WordOfDayWidgetProvider.EXTRA_OPEN_TARGET) ?: return
        val sink = launchSink
        if (sink != null) {
            sink.success(target)
        } else {
            pendingTarget = target
        }
    }
}
