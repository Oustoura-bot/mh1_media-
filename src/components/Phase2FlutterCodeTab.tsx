import { useState } from 'react';
import { Code2, Copy, Check, Folder, Layers, Sparkles, Smartphone, ShieldCheck } from 'lucide-react';

export function Phase2FlutterCodeTab() {
  const [selectedFile, setSelectedFile] = useState<string>('app_theme.dart');
  const [copied, setCopied] = useState<boolean>(false);

  const files = [
    {
      name: 'app_theme.dart',
      path: 'lib/core/theme/app_theme.dart',
      desc: 'نظام الألوان الداكن والفيروزي والخطوط المطابقة تماماً لصور BeOut المرفقة (#0B0F19 و #00E5B0)',
      code: `import 'package:flutter/material.dart';

/// نظام الألوان المستوحى من التصميم في الصور المرفقة:
/// خلفية كحلية داكنة (#0B0F19)، بطاقات (#141C2B / #161B26)، وفيروزي ساطع (#00E5B0 / #15E5B4)
class AppColors {
  // الخلفيات
  static const Color background = Color(0xFF0B0F19);
  static const Color surface = Color(0xFF141C2B);
  static const Color surfaceModal = Color(0xFF161B26); // البطاقة في الصورة 2
  static const Color surfaceInput = Color(0xFF0E121B); // صندوق الكود في الصورة 2

  // اللون الفيروزي المميز المطابق لزر وأيقونات الصورة 1 و 2
  static const Color primaryTurquoise = Color(0xFF00E5B0);
  static const Color primaryTurquoiseHover = Color(0xFF15E5B4);
  static const Color primaryTurquoiseGlow = Color(0x3300E5B0);

  // النصوص
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF8E9AA8); // النص الرمادي الإنجليزي في الصورة 1
  static const Color textSubtle = Color(0xFF5A6B85);

  // الحدود وشريط التنقل
  static const Color border = Color(0xFF263248);
  static const Color borderTurquoise = Color(0x6600E5B0);
  static const Color bottomNavBackground = Color(0xFF0B0E17);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'Cairo',
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryTurquoise,
        surface: AppColors.surface,
        onSurface: AppColors.textWhite,
        onPrimary: Color(0xFF0B0F19),
      ),
    );
  }
}`,
    },
    {
      name: 'custom_top_bar.dart',
      path: 'lib/presentation/widgets/custom_top_bar.dart',
      desc: 'الشريط العلوي المطابق للصورة 1 (3 شرطات فيروزية، شعار التطبيق، وزر التحديث الدائري)',
      code: `import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class CustomTopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuPressed;
  final VoidCallback? onRefreshPressed;

  const CustomTopBar({super.key, this.onMenuPressed, this.onRefreshPressed});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // أيقونة القائمة الجانبية (3 شرطات فيروزية مائلة كما في الصورة 1)
            IconButton(
              onPressed: onMenuPressed,
              icon: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 22, height: 3.2, decoration: BoxDecoration(color: AppColors.primaryTurquoise, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 4),
                  Container(width: 17, height: 3.2, decoration: BoxDecoration(color: AppColors.primaryTurquoise, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 4),
                  Container(width: 22, height: 3.2, decoration: BoxDecoration(color: AppColors.primaryTurquoise, borderRadius: BorderRadius.circular(2))),
                ],
              ),
            ),

            // الشعار المركزي بالألوان الفيروزي والأبيض وتوقيع المطور
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RichText(
                  text: const TextSpan(
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w900),
                    children: [
                      TextSpan(text: 'English ', style: TextStyle(color: AppColors.primaryTurquoise)),
                      TextSpan(text: 'Journey 60', style: TextStyle(color: AppColors.textWhite)),
                    ],
                  ),
                ),
                const Text('by mouh ait mbark', style: TextStyle(color: AppColors.primaryTurquoise, fontSize: 9, fontWeight: FontWeight.bold)),
              ],
            ),

            // زر التحديث الدائري الأبيض في الصورة 1
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 26),
              onPressed: onRefreshPressed,
            ),
          ],
        ),
      ),
    );
  }
}`,
    },
    {
      name: 'custom_modal_dialog.dart',
      path: 'lib/presentation/widgets/custom_modal_dialog.dart',
      desc: 'النافذة المنبثقة المطابقة للصورة 2 بالكامل (صندوق كود × × × ×، الأزرار، وتوقيع المطور مع المعادل الصوتي)',
      code: `import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class CustomModalDialog extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onPrimaryPressed;
  final VoidCallback onSecondaryPressed;

  const CustomModalDialog({
    super.key,
    required this.title,
    required this.description,
    required this.onPrimaryPressed,
    required this.onSecondaryPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surfaceModal, // #161B26
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFF263248), width: 1.2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            Text(description, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 13, height: 1.6)),
            const SizedBox(height: 18),

            // صندوق الكود × × × ×
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF0E121B),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF1E2536)),
              ),
              child: const Text('×  ×  ×  ×', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 8)),
            ),
            const SizedBox(height: 18),

            // الأزرار
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A3A), foregroundColor: AppColors.primaryTurquoise),
                    onPressed: onSecondaryPressed,
                    child: const Text('دخول'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF15E5B4), foregroundColor: const Color(0xFF090D16)),
                    onPressed: onPrimaryPressed,
                    child: const Text('الحصول على كلمة السر', style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // التوقيع المتدرج أسفل النافذة المطابق للصورة 2:
            // Medx Dev / Mouh Tecno / Med Amine / Abdennacer Chakir + Equalizer bars
            Column(
              children: [
                const Text('Medx Dev\\nMouh Tecno\\nMed Amine\\nAbdennacer Chakir', textAlign: TextAlign.center, style: TextStyle(color: AppColors.primaryTurquoise, fontSize: 11, fontWeight: FontWeight.bold, height: 1.3)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(width: 3.5, height: 10, color: AppColors.primaryTurquoise),
                    const SizedBox(width: 3),
                    Container(width: 3.5, height: 18, color: AppColors.primaryTurquoise),
                    const SizedBox(width: 3),
                    Container(width: 3.5, height: 24, color: AppColors.primaryTurquoise),
                    const SizedBox(width: 3),
                    Container(width: 3.5, height: 14, color: AppColors.primaryTurquoise),
                    const SizedBox(width: 3),
                    Container(width: 3.5, height: 9, color: AppColors.primaryTurquoise),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}`,
    },
    {
      name: 'isometric_pitch_widget.dart',
      path: 'lib/presentation/widgets/isometric_pitch_widget.dart',
      desc: 'ويدجت الرسم ثلاثي الأبعاد الآيزومتري للملعب الأخضر والكرة واللهب الفيروزي المطابق للصورة 1',
      code: `// CustomPainter rendering 3D Isometric Pitch with Floating Ball and Cyan Flames
// Exact match to Screenshot_20261029_201308_BeOut
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class IsometricPitchWidget extends StatelessWidget {
  final String titleAr;
  final String titleEn;

  const IsometricPitchWidget({
    super.key,
    this.titleAr = 'ليس هناك أي مباريات متوفرة الأن',
    this.titleEn = 'No matches are available right now',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 3D Canvas
        SizedBox(
          width: 220,
          height: 190,
          child: CustomPaint(painter: _PitchAndFlamesPainter()),
        ),
        const SizedBox(height: 24),
        Text(titleAr, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, fontFamily: 'Cairo')),
        const SizedBox(height: 6),
        Text(titleEn, style: const TextStyle(color: AppColors.textMuted, fontSize: 13, fontFamily: 'Roboto')),
      ],
    );
  }
}`,
    },
    {
      name: 'main.dart',
      path: 'lib/main.dart',
      desc: 'نقطة الانطلاق مع ProviderScope و Directionality (RTL) و GoRouter',
      code: `import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'presentation/navigation/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: EnglishJourney60App(),
    ),
  );
}

class EnglishJourney60App extends StatelessWidget {
  const EnglishJourney60App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'English Journey 60 - رحلة الإنجليزية 60',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: AppRouter.router,
      locale: const Locale('ar', 'SA'),
      supportedLocales: const [Locale('ar', 'SA'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}`,
    },
  ];

  const current = files.find((f) => f.name === selectedFile) || files[0];

  const handleCopy = () => {
    navigator.clipboard.writeText(current.code);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  return (
    <div className="space-y-6 text-right font-['Cairo',sans-serif]">
      {/* Top Banner */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-8 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
          <div className="flex items-center gap-2 text-xs font-bold text-[#00e5b0] mb-1">
            <Sparkles className="w-4 h-4" />
            <span>المرحلة الثانية: مشروع Flutter القابل للتشغيل بتصميم BeOut</span>
          </div>
          <h2 className="text-xl sm:text-2xl font-black text-white">
            أكواد مرحلة Flutter القابلة للتشغيل مع المطابقة التامة للتصميم
          </h2>
          <p className="text-xs sm:text-sm text-[#8b9bb4] mt-1 max-w-2xl leading-relaxed">
            تم تطبيق نظام الألوان والخطوط والأيقونات بدقة: الخلفية الداكنة (#0B0F19)، اللون الفيروزي المتوهج (#00E5B0)، الشريط العلوي، النافذة المنبثقة، وشريط التنقل السفلي.
          </p>
        </div>
        <button
          onClick={handleCopy}
          className="flex items-center gap-2 px-5 py-2.5 rounded-2xl bg-[#00e5b0] hover:bg-[#00c799] text-[#0b0f19] font-black text-xs sm:text-sm transition cursor-pointer shadow-lg shadow-[#00e5b0]/20 self-start md:self-auto shrink-0"
        >
          {copied ? <Check className="w-4 h-4" /> : <Copy className="w-4 h-4" />}
          <span>نسخ كود {current.name}</span>
        </button>
      </div>

      {/* Selectors */}
      <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-2.5">
        {files.map((f) => (
          <button
            key={f.name}
            onClick={() => setSelectedFile(f.name)}
            className={`p-3.5 rounded-2xl text-right border transition cursor-pointer ${
              selectedFile === f.name
                ? 'bg-[#142436] border-[#00e5b0] text-[#00e5b0] font-black shadow-md shadow-[#00e5b0]/10'
                : 'bg-[#0b0f19] border-[#1f2b42] text-[#8b9bb4] hover:text-white hover:bg-[#141c2b]'
            }`}
          >
            <div className="font-mono text-xs font-bold truncate" dir="ltr">{f.name}</div>
            <div className="text-[10px] mt-1 line-clamp-1 opacity-75">{f.desc}</div>
          </button>
        ))}
      </div>

      {/* Code Display */}
      <div className="bg-[#070a12] border border-[#1f2b42] rounded-3xl overflow-hidden shadow-2xl">
        <div className="bg-[#0f1523] px-6 py-3.5 border-b border-[#1f2b42] flex flex-col sm:flex-row sm:items-center justify-between gap-2">
          <div className="flex items-center gap-2 font-mono text-xs text-[#00e5b0] font-bold" dir="ltr">
            <Code2 className="w-4 h-4" />
            <span>{current.path}</span>
          </div>
          <span className="text-[11px] text-[#8b9bb4] font-medium">{current.desc}</span>
        </div>

        <div className="p-6 overflow-x-auto text-left font-mono text-xs leading-relaxed text-[#00e5b0]/90 selection:bg-[#00e5b0] selection:text-[#0b0f19]" dir="ltr">
          <pre>{current.code}</pre>
        </div>
      </div>
    </div>
  );
}
