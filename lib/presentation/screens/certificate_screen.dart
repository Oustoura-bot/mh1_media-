import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/services/certificate_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/user_session_repository.dart';
import '../providers/leitner_provider.dart';
import '../providers/session_provider.dart';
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
          learnerName: profile?.displayName ?? 'المتعلم',
          levelCode: profile?.currentCefrLevel.code ?? 'A1',
          completedDays: state.completedDaysCount,
          totalDays: state.totalPlanDays,
          streakDays: state.currentStreakOn(DateTime.now()),
          wordsMastered: mastered,
        );
      }
    });
  }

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
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw StateError('no_bytes');
      final dir = await getTemporaryDirectory();
      final fileName = 'befahm-certificate-${data.serial}.png';
      final file = File(p.join(dir.path, fileName));
      await file.writeAsBytes(bytes.buffer.asUint8List());
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png', name: fileName)],
        text: 'شهادة إكمال مسار 60 يوم فـBeFahm — ${data.learnerName}',
      );
      if (!mounted) return;
      setState(() => _message = 'تصدرت الشهادة كصورة، تقدر تشاركها ولا تخبيها.');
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
                        child: CertificateCard(data: data),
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

/// الشهادة نفسها (قابلة للتصدير كصورة).
class CertificateCard extends StatelessWidget {
  const CertificateCard({super.key, required this.data});

  final CertificateData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: AppColors.primary, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.workspace_premium_rounded, color: AppColors.primary, size: 26),
              const SizedBox(width: 8),
              Text(
                'BeFahm',
                style: AppTypography.subtitle.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Text(
                data.serial,
                style: AppTypography.caption.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'شهادة إكمال مسار اللغة الإنجليزية',
            textAlign: TextAlign.center,
            style: AppTypography.title.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            data.learnerName,
            textAlign: TextAlign.center,
            style: AppTypography.title.copyWith(
              color: AppColors.primary,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'كمّل ${data.completedDays} من ${data.totalDays} يوم، '
            'ووصل لمستوى ${data.levelCode}، مع ${data.wordsMastered} كلمة متقنة.',
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _stat('السلسلة', '${data.streakDays} يوم'),
              _stat('المستوى', data.levelCode),
              _stat('التاريخ', data.dateLabel),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 10),
          Text(
            'صادرة من تطبيق BeFahm — رحلة الإنجليزية 60 يوم',
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.body.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
      ],
    );
  }
}
