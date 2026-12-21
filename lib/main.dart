import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/services/auth_link_service.dart';
import 'core/services/offline_tts_service.dart';
import 'core/services/study_reminder_coordinator.dart';
import 'presentation/navigation/app_launch_service.dart';
import 'presentation/navigation/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  OfflineTtsService().init();
  // إعادة برمجة إشعارات التذكير عند فتح التطبيق (محلية، بلا سيرفر).
  StudyReminderCoordinator.refresh();
  // ودجت «كلمة اليوم»: زر «راجع دابا» كيوصل هنا باش نحلو جلسة المراجعة.
  AppLaunchService.start();
  // روابط الإيميل (تأكيد الحساب / إعادة كلمة المرور) كتوصل هنا.
  AuthLinkService.start();
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return StartupErrorScreen(message: details.exceptionAsString());
  };

  runZonedGuarded(
    () => runApp(
      const ProviderScope(
        child: EnglishJourney60App(),
      ),
    ),
    (error, stackTrace) {
      runApp(StartupErrorScreen(message: error.toString()));
    },
  );
}

class StartupErrorScreen extends StatelessWidget {
  final String message;

  const StartupErrorScreen({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'SA'),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xFF0B0F19),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.orange, size: 64),
                    const SizedBox(height: 20),
                    const Text(
                      'تعذر تشغيل التطبيق',
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'حدث خطأ أثناء بدء BeFahm. أعد فتح التطبيق أو أرسل هذه الرسالة للدعم.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 20),
                    SelectableText(
                      message,
                      textAlign: TextAlign.left,
                      style: const TextStyle(color: Colors.orangeAccent, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class EnglishJourney60App extends StatelessWidget {
  const EnglishJourney60App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'BeFahm',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: AppRouter.router,
      locale: const Locale('ar', 'SA'),
      supportedLocales: const [
        Locale('ar', 'SA'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
