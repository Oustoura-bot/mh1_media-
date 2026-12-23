import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/config/certificate_config.dart';
import '../../core/services/certificate_pdf.dart';
import '../../core/services/certificate_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/user_session_repository.dart';
import '../providers/leitner_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/certificate_page.dart';
import '../widgets/custom_top_bar.dart';

/// شهادة إكمال المسار: كتفتح ملي يكمل المستخدم كل أيام خطته، وكتتصدّر
/// كصورة PNG قابلة للمشاركة (بلا إنترنت وبلا خدمة خارجية).
class CertificateScreen extends ConsumerStatefulWidget {
  const CertificateScreen({super.key});

  @override
  ConsumerState<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends ConsumerState<CertificateScreen> {
  final GlobalKey _certificateKey = GlobalKey();
  bool _loading = true;
  bool _sharing = false;
  CertificateData? _data;
  String? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = UserSessionRepository();
    final state = await repo.getUserLearningState();
    final profile = ref.read(sessionProvider).profile;
    final mastered = ref
        .read(leitnerProvider)
        .cards
        .values
        .where((card) => card.boxNumber >= 4)
        .length;
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (CertificateService.isEligible(
        completedDays: state.completedDaysCount,
        totalDays: state.totalPlanDays,
      )) {
        _data = CertificateService.build(
          learnerName: profile?.displayName ?? CertificateService.fallbackLearnerName,
          levelCode: profile?.currentCefrLevel.code ?? 'A1',
          completedDays: state.completedDaysCount,
          totalDays: state.totalPlanDays,
          streakDays: state.currentStreakOn(DateTime.now()),
          wordsMastered: mastered,
        );
      }
    });
  }

  /// كتصدر الشهادة كصورة PNG + كصفحة PDF (A4 أفقية) وكتشاركهم بجوج.
  Future<void> _share() async {
    final data = _data;
    if (data == null || _sharing) return;
    setState(() {
      _sharing = true;
      _message = null;
    });
    try {
      final boundary =
          _certificateKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('no_certificate');
      final image = await boundary.toImage(pixelRatio: 3.0);
      final pngData = await image.toByteData(format: ui.ImageByteFormat.png);
      final rawData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (pngData == null || rawData == null) throw StateError('no_bytes');
      final bytes = pngData.buffer.asUint8List();

      final dir = await getTemporaryDirectory();
      final base = 'befahm-certificate-${data.serial}';
      final pngFile = File(p.join(dir.path, '$base.png'));
      await pngFile.writeAsBytes(bytes);

      final pdfFile = File(p.join(dir.path, '$base.pdf'));
      await pdfFile.writeAsBytes(
        CertificatePdf.fromRgba(
          rgba: rawData.buffer.asUint8List(),
          width: image.width,
          height: image.height,
        ),
      );

      await Share.shareXFiles(
        [
          XFile(pdfFile.path, mimeType: 'application/pdf', name: '$base.pdf'),
          XFile(pngFile.path, mimeType: 'image/png', name: '$base.png'),
        ],
        text: CertificateConfig.verifyEnabled
            ? 'شهادة إتمام «رحلة الإنجليزية 60 يوماً» — ${data.learnerName}'
            : 'نموذج شهادة إتمام «رحلة الإنجليزية 60 يوماً» — ${data.learnerName}',
      );
      if (!mounted) return;
      setState(() => _message = 'تصدرت الشهادة PDF (A4 أفقي) وصورة PNG. تقدر تشاركها ولا تخبيها.');
    } catch (_) {
      if (!mounted) return;
      setState(() => _message = 'ما قدرناش نصدرو الشهادة. عاود جرّب.');
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        title: 'شهادة الإكمال',
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/plan-dashboard');
          }
        },
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : data == null
                ? _locked()
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      RepaintBoundary(
                        key: _certificateKey,
                        child: CertificatePage(data: data),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _sharing ? null : _share,
                          icon: const Icon(Icons.ios_share_rounded, size: 18),
                          label: Text(_sharing ? 'كيتصدر...' : 'شارك الشهادة كصورة'),
                        ),
                      ),
                      if (_message != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _message!,
                          textAlign: TextAlign.center,
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                      if (!CertificateConfig.verifyEnabled) ...[
                        const SizedBox(height: 10),
                        Text(
                          'هاد النسخة نموذج: التحقق بالـQR مازال ماشي مفعّل، والشهادة ما كتدّعيش التحقق.',
                          textAlign: TextAlign.center,
                          style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        'الشهادة كتتصدر من التطبيق بلا إنترنت، وكتحتوي غير سمية المتعلم والنتائج ديالو.',
                        textAlign: TextAlign.center,
                        style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _locked() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.workspace_premium_rounded,
                color: AppColors.textMuted, size: 44),
            const SizedBox(height: 10),
            Text(
              'الشهادة كتفتح ملي تكمل ${CertificateService.requiredDays} يوم',
              textAlign: TextAlign.center,
              style: AppTypography.subtitle.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              'كمّل أيام خطتك كاملة، ومن بعد تلقى هنا شهادة قابلة للمشاركة.',
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
