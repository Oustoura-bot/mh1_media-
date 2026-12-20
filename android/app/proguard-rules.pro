# قواعد R8 لنسخ release/preview (minifyEnabled + shrinkResources).
#
# الهدف: ننقصو حجم الـAPK بلا ما نخسرو السلوك. R8 كيحيد الكلاسات اللي
# كيتستعملو غير بالانعكاس (reflection) ولا كيتحلو بالاسم، إذن هنا كنحميو
# المكتبات اللي كتعتمد على هاد الشي: الإشعارات المجدولة، الصوت والتسجيل،
# TTS، SQLite، والـplatform channels ديال Flutter.

# Flutter engine + platform channels
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# flutter_local_notifications كيحفظ الإشعارات المجدولة بـGson
-keep class com.dexterous.** { *; }
-keep class com.google.gson.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes InnerClasses
-keepattributes EnclosingMethod

# timezone / flutter_timezone (كيعتمد على java.time وAndroidX desugaring)
-keep class net.daverix.timezone.** { *; }

# الصوت: just_audio / audioplayers / TTS / speech_to_text
-keep class com.ryanheise.** { *; }
-keep class xyz.luan.audioplayers.** { *; }
-keep class com.csdcorp.speech_to_text.** { *; }
-keep class com.pravera.flutter_tts.** { *; }

# الأذونات
-keep class com.baseflow.permissionhandler.** { *; }

# SQLite (drift / sqflite)
-keep class com.tekartik.sqflite.** { *; }
-keep class org.sqlite.** { *; }

# المشاركة والروابط
-keep class dev.fluttercommunity.plus.** { *; }

# Play Core: Flutter كيشير لـFlutterPlayStoreSplitApplication اللي كيستعمل
# com.google.android.play.core (كنوزعو APK مباشر، ماشي App Bundle، إذن هاد
# الكلاسات ما كايناش). R8 كيفشل فـ:app:minifyReleaseWithR8 بلا هاد السطر.
-dontwarn com.google.android.play.core.**

# تحذيرات مكتبات اختيارية ما كنستعملوهاش مباشرة
-dontwarn org.slf4j.**
-dontwarn javax.annotation.**
-dontwarn com.google.errorprone.annotations.**
-dontwarn org.conscrypt.**
-dontwarn org.bouncycastle.**
-dontwarn org.openjsse.**

# widget الشاشة الرئيسية (Kotlin: WordOfDayWidgetProvider + WidgetRefresh).
# النظام كيستدعي الـprovider من الـmanifest، وAlarmManager/PendingIntent
# كيستدعيو WidgetRefresh — كنحميوهم باش R8 ما يحيدهمش.
-keep class com.englishjourney.english_journey_60.widget.** { *; }
-keep class * extends android.appwidget.AppWidgetProvider { *; }
