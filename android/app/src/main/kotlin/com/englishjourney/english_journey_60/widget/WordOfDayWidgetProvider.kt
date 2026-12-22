package com.englishjourney.english_journey_60.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import com.englishjourney.english_journey_60.MainActivity
import com.englishjourney.english_journey_60.R
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * ودجت «كلمة اليوم»: كيبين كلمة إنجليزية ومعناها بالعربية، وزر «راجع دابا»
 * كيحل جلسة المراجعة مباشرة.
 *
 * البيانات كتجي من Flutter فـSharedPreferences (الملف `FlutterSharedPreferences`):
 * - `befahm_widget_schedule`: لائحة JSON ديال 14 يوم {d,w,m} باش الودجت يبدل
 *   الكلمة كل نهار بوحدو حتى إلا التطبيق مسدود (بلا سيرفس فالخلفية).
 * - `befahm_widget_word` / `_meaning` / `_due`: آخر حالة كتبها التطبيق.
 *
 * التحديث: `updatePeriodMillis` (30 دقيقة، الحد الأدنى فأندرويد) + تحديث فوري
 * من التطبيق من بعد كل مراجعة.
 */
class WordOfDayWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val views = buildViews(context)
        for (appWidgetId in appWidgetIds) {
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }

    companion object {
        const val EXTRA_OPEN_TARGET = "befahm_open_target"
        const val TARGET_REVIEW = "review"

        private const val FLUTTER_PREFS = "FlutterSharedPreferences"
        private const val KEY_WORD = "flutter.befahm_widget_word"
        private const val KEY_MEANING = "flutter.befahm_widget_meaning"
        private const val KEY_EXAMPLE = "flutter.befahm_widget_example"
        private const val KEY_DUE = "flutter.befahm_widget_due"
        private const val KEY_SCHEDULE = "flutter.befahm_widget_schedule"

        fun buildViews(context: Context): RemoteViews {
            val prefs = context.getSharedPreferences(FLUTTER_PREFS, Context.MODE_PRIVATE)
            var word = prefs.getString(KEY_WORD, null).orEmpty()
            var meaning = prefs.getString(KEY_MEANING, null).orEmpty()
            var example = prefs.getString(KEY_EXAMPLE, null).orEmpty()

            val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
            val schedule = prefs.getString(KEY_SCHEDULE, null)
            if (!schedule.isNullOrBlank()) {
                try {
                    val days = JSONArray(schedule)
                    for (index in 0 until days.length()) {
                        val day = days.optJSONObject(index) ?: continue
                        if (day.optString("d") == today) {
                            word = day.optString("w", word)
                            meaning = day.optString("m", meaning)
                            example = day.optString("e", example)
                            break
                        }
                    }
                } catch (_: Exception) {
                    // لائحة خاسرة: كنبقاو على آخر كلمة كتبها التطبيق.
                }
            }
            if (word.isBlank()) {
                word = context.getString(R.string.widget_default_word)
                meaning = context.getString(R.string.widget_default_meaning)
                example = context.getString(R.string.widget_default_example)
            }

            val dueCount = readInt(prefs.all[KEY_DUE])
            val views = RemoteViews(context.packageName, R.layout.word_of_day_widget)
            views.setTextViewText(R.id.widget_word, word)
            views.setTextViewText(
                R.id.widget_meaning,
                meaning.ifBlank { context.getString(R.string.widget_due_none) },
            )
            views.setTextViewText(R.id.widget_example, example)
            views.setViewVisibility(
                R.id.widget_example,
                if (example.isBlank()) android.view.View.GONE else android.view.View.VISIBLE,
            )
            views.setTextViewText(
                R.id.widget_title,
                if (dueCount > 0) {
                    context.getString(R.string.widget_title_due, dueCount)
                } else {
                    context.getString(R.string.widget_title)
                },
            )
            views.setOnClickPendingIntent(R.id.widget_root, openApp(context, null, 0))
            views.setOnClickPendingIntent(
                R.id.widget_review,
                openApp(context, TARGET_REVIEW, 1),
            )
            return views
        }

        private fun readInt(value: Any?): Int = when (value) {
            is Int -> value
            is Long -> value.toInt()
            is String -> value.toIntOrNull() ?: 0
            else -> 0
        }

        private fun openApp(context: Context, target: String?, requestCode: Int): PendingIntent {
            val intent = Intent(context, MainActivity::class.java).apply {
                action = Intent.ACTION_MAIN
                addCategory(Intent.CATEGORY_LAUNCHER)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
                if (target != null) {
                    putExtra(EXTRA_OPEN_TARGET, target)
                }
            }
            return PendingIntent.getActivity(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
    }
}
