package com.englishjourney.english_journey_60.shadowing

import android.content.Context
import android.media.MediaRecorder
import android.os.Build
import java.io.File

/**
 * مسجل صوت صغير لوضع «الظل الصوتي»: كيسجل ملف m4a (AAC) فـcache التطبيق.
 *
 * ما كانش فالتطبيق تسجيل لملف قبل (speech_to_text كيسمع بلا ملف)، وزدنا هاد
 * الجسر بـMediaRecorder المدمج فأندرويد — بلا أي مكتبة زايدة وبلا إنترنت.
 */
class ShadowingRecorder(private val context: Context) {

    private var recorder: MediaRecorder? = null
    private var currentFile: File? = null

    /** كيبدا التسجيل وكيرجع مسار الملف المؤقت. */
    fun start(): String {
        if (recorder != null) {
            cancel()
        }
        val directory = File(context.cacheDir, "shadowing")
        if (!directory.exists()) {
            directory.mkdirs()
        }
        val file = File(directory, "take_${System.currentTimeMillis()}.m4a")
        val mediaRecorder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            MediaRecorder(context)
        } else {
            @Suppress("DEPRECATION")
            MediaRecorder()
        }
        try {
            mediaRecorder.setAudioSource(MediaRecorder.AudioSource.MIC)
            mediaRecorder.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
            mediaRecorder.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
            mediaRecorder.setAudioSamplingRate(44100)
            mediaRecorder.setAudioEncodingBitRate(96000)
            mediaRecorder.setOutputFile(file.absolutePath)
            mediaRecorder.prepare()
            mediaRecorder.start()
        } catch (error: Exception) {
            runCatching { mediaRecorder.release() }
            runCatching { file.delete() }
            throw error
        }
        recorder = mediaRecorder
        currentFile = file
        return file.absolutePath
    }

    /** كيسالي التسجيل وكيرجع مسار الملف (null إلا كان خطأ ولا ما كانش تسجيل). */
    fun stop(): String? {
        val active = recorder ?: return null
        recorder = null
        return try {
            active.stop()
            val path = currentFile?.absolutePath
            currentFile = null
            path
        } catch (error: Exception) {
            // تسجيل قصير بزاف ولا توقف فجأة: الملف ما كيكونش صالح.
            runCatching { currentFile?.delete() }
            currentFile = null
            null
        } finally {
            runCatching { active.release() }
        }
    }

    /**
     * أعلى amplitude مسجل من آخر مرة (0 إلا ما كانش تسجيل).
     *
     * كنستعملوه باش نعرفو فين كيبدا الصوت وفين كيسالي داخل التسجيل،
     * ومنه كنحيدو السكات ديال البداية والنهاية قبل ما نحسبو الإيقاع.
     */
    fun maxAmplitude(): Int {
        val active = recorder ?: return 0
        return runCatching { active.maxAmplitude }.getOrDefault(0)
    }

    /** كيلغي التسجيل وكيمسح الملف المؤقت. */
    fun cancel() {
        val active = recorder
        recorder = null
        if (active != null) {
            runCatching { active.stop() }
            runCatching { active.release() }
        }
        runCatching { currentFile?.delete() }
        currentFile = null
    }
}
