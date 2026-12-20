package com.englishjourney.english_journey_60

import com.englishjourney.english_journey_60.shadowing.ShadowingRecorder
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    /** مسجل صوت وضع «الظل الصوتي» (MediaRecorder مدمج، بلا مكتبة زايدة). */
    private var shadowingRecorder: ShadowingRecorder? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val recorder = ShadowingRecorder(applicationContext)
        shadowingRecorder = recorder

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "befahm/shadowing",
        ).setMethodCallHandler { call, result ->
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
                "cancel" -> {
                    recorder.cancel()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        shadowingRecorder?.cancel()
        shadowingRecorder = null
        super.onDestroy()
    }
}
