package com.englishjourney.english_journey_60

import android.content.Intent
import com.englishjourney.english_journey_60.shadowing.ShadowingRecorder
import com.englishjourney.english_journey_60.widget.WidgetRefresh
import com.englishjourney.english_journey_60.widget.WordOfDayWidgetProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    /** مسجل صوت وضع «الظل الصوتي» (MediaRecorder مدمج، بلا مكتبة زايدة). */
    private var shadowingRecorder: ShadowingRecorder? = null

    /** قناة الودجت: طلب إعادة رسم الودجت بعد ما كتبدل البيانات. */
    private var launchSink: EventChannel.EventSink? = null

    /** طلب فتح شاشة معينة جا من الودجت قبل ما يكون Flutter واجد. */
    private var pendingTarget: String? = null

    /** روابط الإيميل (تأكيد الحساب / إعادة كلمة المرور) قبل ما يكون Flutter واجد. */
    private var authLinkSink: EventChannel.EventSink? = null
    private var pendingAuthLink: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        // 1) ودجت «كلمة اليوم»: إعادة الرسم من بعد ما كتكتب Flutter البيانات.
        MethodChannel(messenger, "befahm/widget").setMethodCallHandler { call, result ->
            when (call.method) {
                "refresh" -> {
                    WidgetRefresh.refresh(applicationContext)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        // 2) فتح التطبيق من الودجت (زر «راجع دابا»).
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

        // 2.1) روابط الإيميل: تأكيد الحساب وإعادة كلمة المرور (befahm://auth-callback#...).
        EventChannel(messenger, "befahm/authlink").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    authLinkSink = events
                    val link = pendingAuthLink
                    if (link != null) {
                        events?.success(link)
                        pendingAuthLink = null
                    }
                }

                override fun onCancel(arguments: Any?) {
                    authLinkSink = null
                }
            },
        )

        // 2.5) صوت المدرب: كتحل شاشة إعدادات النطق ديال النظام باش المستخدم
        // ينصّب حزمة الصوت العربي (بلا هادشي المدرب كيهدر بالإنجليزية).
        MethodChannel(messenger, "befahm/tts_settings").setMethodCallHandler { call, result ->
            when (call.method) {
                "open" -> {
                    var opened = false
                    try {
                        startActivity(Intent("com.android.settings.TTS_SETTINGS"))
                        opened = true
                    } catch (error: Exception) {
                        opened = false
                    }
                    if (!opened) {
                        try {
                            startActivity(Intent(android.provider.Settings.ACTION_SETTINGS))
                            opened = true
                        } catch (error: Exception) {
                            opened = false
                        }
                    }
                    result.success(opened)
                }
                else -> result.notImplemented()
            }
        }

        // 3) وضع «الظل الصوتي»: تسجيل صوت المتعلم فملف m4a.
        val recorder = ShadowingRecorder(applicationContext)
        shadowingRecorder = recorder
        MethodChannel(messenger, "befahm/shadowing").setMethodCallHandler { call, result ->
            when (call.method) {
                "start" -> try {
                    result.success(recorder.start())
                } catch (error: Exception) {
                    result.error("record_failed", error.message, null)
                }
                "stop" -> try {
                    result.success(recorder.stop())
                } catch (error: Exception) {
                    result.error("stop_failed", error.message, null)
                }
                "amplitude" -> result.success(recorder.maxAmplitude())
                "cancel" -> {
                    recorder.cancel()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        pendingTarget = intent?.getStringExtra(WordOfDayWidgetProvider.EXTRA_OPEN_TARGET)
        pendingAuthLink = authLinkFrom(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)

        // رابط إيميل جديد (تأكيد حساب ولا إعادة كلمة مرور).
        authLinkFrom(intent)?.let { link ->
            val authSink = authLinkSink
            if (authSink != null) {
                authSink.success(link)
            } else {
                pendingAuthLink = link
            }
        }

        val target = intent.getStringExtra(WordOfDayWidgetProvider.EXTRA_OPEN_TARGET) ?: return
        val sink = launchSink
        if (sink != null) {
            sink.success(target)
        } else {
            pendingTarget = target
        }
    }

    /** كيفك رابط الإيميل من الـintent إلا كان ديال التطبيق. */
    private fun authLinkFrom(intent: Intent?): String? {
        val data = intent?.dataString ?: return null
        return if (data.startsWith("befahm://")) data else null
    }

    override fun onDestroy() {
        shadowingRecorder?.cancel()
        shadowingRecorder = null
        super.onDestroy()
    }
}
