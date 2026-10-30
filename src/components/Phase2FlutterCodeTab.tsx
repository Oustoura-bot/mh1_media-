import { useState } from 'react';
import { Code2, Copy, Check, Folder, Layers, Sparkles } from 'lucide-react';

export function Phase2FlutterCodeTab() {
  const [selectedFile, setSelectedFile] = useState<string>('main.dart');
  const [copied, setCopied] = useState<boolean>(false);

  const files = [
    {
      name: 'main.dart',
      path: 'lib/main.dart',
      desc: 'نقطة الانطلاق مع ProviderScope و Directionality (RTL) والتوجيه',
      code: `import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/navigation_provider.dart';
import 'presentation/screens/welcome_screen.dart';
import 'presentation/screens/duration_selection_screen.dart';
import 'presentation/screens/daily_time_selection_screen.dart';
import 'presentation/screens/goal_selection_screen.dart';
import 'presentation/screens/hobbies_selection_screen.dart';
import 'presentation/screens/main_shell_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: EnglishJourney60App(),
    ),
  );
}

class EnglishJourney60App extends ConsumerWidget {
  const EnglishJourney60App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'English Journey 60 - رحلة الإنجليزية 60',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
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
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: AppRootNavigator(),
      ),
    );
  }
}`,
    },
    {
      name: 'app_theme.dart',
      path: 'lib/core/theme/app_theme.dart',
      desc: 'نظام الألوان الداكن والفيروزي المستوحى من الصور المرفقة (#0B0F19 و #00E5B0)',
      code: `import 'package:flutter/material.dart';

class AppColors {
  // الخلفيات
  static const Color background = Color(0xFF0B0F19);
  static const Color surface = Color(0xFF141C2B);
  static const Color surfaceModal = Color(0xFF161F30);

  // اللون الفيروزي المميز المطابق للصور المرفقة
  static const Color primaryTurquoise = Color(0xFF00E5B0);
  static const Color primaryTurquoiseGlow = Color(0x3300E5B0);

  // النصوص والحدود
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF8B9BB4);
  static const Color border = Color(0xFF222D42);
  static const Color bottomNavBackground = Color(0xFF0F1523);
}`,
    },
    {
      name: 'custom_bottom_nav.dart',
      path: 'lib/presentation/widgets/custom_bottom_nav.dart',
      desc: 'شريط التنقل السفلي المطابق لشاشة BeOut المرفقة',
      code: `import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../providers/navigation_provider.dart';

class CustomBottomNav extends StatelessWidget {
  final MainTab currentTab;
  final ValueChanged<MainTab> onTabSelected;

  const CustomBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bottomNavBackground,
        border: Border(top: BorderSide(color: Color(0xFF192337), width: 1)),
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(icon: Icons.sports_soccer_rounded, label: 'الخطة', tab: MainTab.plan),
          _buildNavItem(icon: Icons.tv_rounded, label: 'الدروس', tab: MainTab.lessons),
          _buildNavItem(icon: Icons.repeat_rounded, label: 'المراجعة', tab: MainTab.review),
          _buildNavItem(icon: Icons.chat_bubble_outline_rounded, label: 'المعلم الذكي', tab: MainTab.tutor),
        ],
      ),
    );
  }
}`,
    },
    {
      name: 'custom_modal_dialog.dart',
      path: 'lib/presentation/widgets/custom_modal_dialog.dart',
      desc: 'النافذة المنبثقة المطابقة للصورة 2 (بطاقة دائرية، حقل كود، وزر فيروزي)',
      code: `import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class CustomModalDialog extends StatelessWidget {
  final String title;
  final String description;
  final Widget? contentWidget;
  final String primaryButtonText;
  final VoidCallback onPrimaryPressed;

  const CustomModalDialog({
    super.key,
    required this.title,
    required this.description,
    this.contentWidget,
    required this.primaryButtonText,
    required this.onPrimaryPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surfaceModal,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF263248)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(description, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 13)),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryTurquoise),
              onPressed: onPrimaryPressed,
              child: Text(primaryButtonText, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0B0F19))),
            ),
          ],
        ),
      ),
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
    <div className="space-y-6">
      {/* Top Banner */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-8 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
          <div className="flex items-center gap-2 text-xs font-bold text-[#00e5b0] mb-1">
            <Sparkles className="w-4 h-4" />
            <span>Phase 2 Flutter Architecture Code</span>
          </div>
          <h2 className="text-xl sm:text-2xl font-bold text-white">
            ملفات المرحلة الثانية المنشأة (Clean Architecture + Riverpod)
          </h2>
          <p className="text-xs sm:text-sm text-[#8b9bb4] mt-1 max-w-2xl leading-relaxed">
            تم إنشاء هيكل المجلدات (`lib/presentation`, `lib/domain`, `lib/data`) كاملاً مع شاشات الإعداد وشريط الملاحة والنافذة المنبثقة المطابقة للتصميم.
          </p>
        </div>
        <button
          onClick={handleCopy}
          className="flex items-center gap-2 px-4 py-2.5 rounded-xl bg-[#00e5b0] hover:bg-[#00c799] text-[#0b0f19] font-black text-xs sm:text-sm transition cursor-pointer shadow-lg shadow-[#00e5b0]/20 self-start md:self-auto"
        >
          {copied ? <Check className="w-4 h-4" /> : <Copy className="w-4 h-4" />}
          <span>نسخ كود {current.name}</span>
        </button>
      </div>

      {/* Selectors */}
      <div className="grid grid-cols-2 sm:grid-cols-4 gap-2.5">
        {files.map((f) => (
          <button
            key={f.name}
            onClick={() => setSelectedFile(f.name)}
            className={`p-3 rounded-2xl text-right border transition cursor-pointer ${
              selectedFile === f.name
                ? 'bg-[#142436] border-[#00e5b0] text-[#00e5b0] font-bold shadow'
                : 'bg-[#141c2b] border-[#1f2b42] text-[#8b9bb4] hover:text-white'
            }`}
          >
            <div className="font-mono text-xs">{f.name}</div>
            <div className="text-[10px] mt-1 line-clamp-1 opacity-75">{f.desc}</div>
          </button>
        ))}
      </div>

      {/* Code Display */}
      <div className="bg-[#070a12] border border-[#1f2b42] rounded-3xl overflow-hidden shadow-2xl">
        <div className="bg-[#0f1523] px-6 py-3 border-b border-[#1f2b42] flex items-center justify-between">
          <div className="flex items-center gap-2 font-mono text-xs text-[#00e5b0]">
            <Code2 className="w-4 h-4" />
            <span>{current.path}</span>
          </div>
          <span className="text-[11px] text-[#8b9bb4] font-medium">{current.desc}</span>
        </div>

        <div className="p-6 overflow-x-auto text-left font-mono text-xs leading-relaxed text-[#00e5b0]/90" dir="ltr">
          <pre>{current.code}</pre>
        </div>
      </div>
    </div>
  );
}
