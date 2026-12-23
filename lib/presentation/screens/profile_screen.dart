import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/enums/cefr_level.dart';
import '../../core/services/certificate_service.dart';
import '../../domain/models/session_models.dart';
import '../providers/session_provider.dart';
import '../widgets/custom_modal_dialog.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // إلا كان اسم الحساب أصلاً بالحروف اللاتينية، كنعمرّوه فالاسم اللاتيني
    // باش الشهادة الإنجليزية تخرج بيه بلا ما يكتبو المستخدم مرة أخرى.
    WidgetsBinding.instance.addPostFrameCallback((_) => _prefillLatinName());
  }

  Future<void> _prefillLatinName() async {
    if (!mounted) return;
    final profile = ref.read(sessionProvider).profile;
    if (profile == null) return;
    if (profile.latinName.trim().isNotEmpty) return;
    final display = profile.displayName.trim();
    if (display.isEmpty || CertificateService.hasArabicScript(display)) return;
    await ref
        .read(sessionProvider.notifier)
        .updateProfile(profile.copyWith(latinName: display));
  }

  void _showEditLatinNameDialog(BuildContext context, LocalUserProfile profile) {
    final display = profile.displayName.trim();
    final initial = profile.latinName.trim().isNotEmpty
        ? profile.latinName
        : (!CertificateService.hasArabicScript(display) ? display : '');
    final controller = TextEditingController(text: initial);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceModal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radiusDialog)),
        title: const Text('الاسم باللاتينية', style: TextStyle(color: AppColors.textWhite)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              style: const TextStyle(color: AppColors.textWhite, fontFamily: AppTypography.fontLatin),
              decoration: const InputDecoration(
                hintText: 'mouh ait mbark',
                helperText: 'كيفاش يبان اسمك فالشهادة الإنجليزية',
                helperMaxLines: 2,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(sessionProvider.notifier).updateProfile(
                    profile.copyWith(latinName: controller.text.trim()),
                  );
              Navigator.of(ctx).pop();
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
  void _showEditNameDialog(BuildContext context, String currentName) {
    final controller = TextEditingController(text: currentName);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceModal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radiusDialog)),
        title: const Text('تعديل اسم المتعلم', style: TextStyle(color: AppColors.textWhite)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: AppColors.textWhite),
          decoration: const InputDecoration(
            hintText: 'اكتب اسمك الجديد',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                final currentProfile = ref.read(sessionProvider).profile;
                if (currentProfile != null) {
                  ref.read(sessionProvider.notifier).updateProfile(
                        currentProfile.copyWith(displayName: newName),
                      );
                }
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => CustomModalDialog(
        title: 'حذف بيانات الملف الشخصي؟',
        description:
            'سيتم حذف هذا الملف المحلي وجميع بيانات التقدم المرتبطة به من هاتفك نهائياً. لا يمكن التراجع عن هذه الخطوة.',
        primaryButtonText: 'حذف نهائي',
        primaryButtonColor: AppColors.alert,
        secondaryButtonText: 'إلغاء',
        onPrimaryPressed: () async {
          Navigator.of(ctx).pop();
          await ref.read(sessionProvider.notifier).deleteAccount();
          if (mounted) {
            context.go('/');
          }
        },
        onSecondaryPressed: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final profile = session.profile;

    if (profile == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('الملف الشخصي')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_off_rounded, size: 60, color: AppColors.textMuted),
              const SizedBox(height: 16),
              const Text(
                'لم يتم تحديد ملف شخصي نشط',
                style: TextStyle(color: AppColors.textMuted, fontSize: 16),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => context.push('/login'),
                child: const Text('تسجيل الدخول أو اختيار ملف'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الملف الشخصي'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded, color: AppColors.primaryTurquoise),
            tooltip: 'حول التطبيق',
            onPressed: () => context.push('/about'),
          ),
          IconButton(
            icon: const Icon(Icons.switch_account_rounded, color: AppColors.primaryTurquoise),
            tooltip: 'تبديل الحساب',
            onPressed: () => context.push('/login'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.spacing24),
          child: Column(
            children: [
              // كارت الرأس مع الصورة والاسم
              Container(
                padding: const EdgeInsets.all(AppDimens.spacing24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: AppColors.primaryTurquoise.withValues(alpha: 0.15),
                          child: Text(
                            profile.displayName.isNotEmpty ? profile.displayName[0] : 'U',
                            style: const TextStyle(
                              color: AppColors.primaryTurquoise,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => _showEditNameDialog(context, profile.displayName),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.primaryTurquoise,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit,
                              color: AppColors.background,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          profile.displayName,
                          style: const TextStyle(
                            color: AppColors.textWhite,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (profile.isGuest) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.primaryTurquoise),
                            ),
                            child: const Text(
                              'حساب ضيف',
                              style: TextStyle(
                                color: AppColors.primaryTurquoise,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'المعرف المحلي: ${profile.userId}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontFamily: AppTypography.fontLatin,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.spacing16),

              // الاسم باللاتينية: كيبان فالشهادة الإنجليزية
              Container(
                padding: const EdgeInsets.all(AppDimens.spacing16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.translate_rounded,
                        color: AppColors.primaryTurquoise, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الاسم باللاتينية',
                            style: TextStyle(
                              color: AppColors.textWhite,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            profile.latinName.trim().isEmpty
                                ? 'ماشي محدد — غادي نستعملو ترجمة من الاسم العربي'
                                : profile.latinName,
                            textDirection: profile.latinName.trim().isEmpty
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            style: TextStyle(
                              color: profile.latinName.trim().isEmpty
                                  ? AppColors.textMuted
                                  : AppColors.textWhite,
                              fontSize: 13,
                              fontFamily: AppTypography.fontLatin,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'كيفاش يبان اسمك فالشهادة الإنجليزية',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'تعديل الاسم باللاتينية',
                      icon: const Icon(Icons.edit_rounded,
                          color: AppColors.primaryTurquoise, size: 18),
                      onPressed: () => _showEditLatinNameDialog(context, profile),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.spacing16),

              // إحصائيات سريعة
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.local_fire_department_rounded,
                      value: '${profile.streakDays} يوم',
                      label: 'أيام التتابع',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.bolt_rounded,
                      value: '${profile.xpPoints}',
                      label: 'نقاط الخبرة XP',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.schedule_rounded,
                      value: '${profile.dailyMinutes} دقيقة',
                      label: 'الهدف اليومي',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.calendar_month_rounded,
                      value: '${profile.totalDays} يوماً',
                      label: 'المدة الإجمالية',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.spacing24),

              // المستويات
              Container(
                padding: const EdgeInsets.all(AppDimens.spacing16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'مستويات الإتقان (CEFR)',
                      style: TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Text('المستوى الحالي:', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerEnd,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryTurquoise.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.primaryTurquoise),
                                ),
                                child: Text(
                                  profile.currentCefrLevel.label,
                                  style: const TextStyle(
                                    color: AppColors.primaryTurquoise,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: AppColors.border, height: 24),
                    Row(
                      children: [
                        const Text('المستوى المستهدف:', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerEnd,
                              child: DropdownButton<CefrLevel>(
                          value: profile.targetCefrLevel,
                          dropdownColor: AppColors.surface,
                          underline: const SizedBox(),
                          items: CefrLevel.values.map((lvl) {
                            return DropdownMenuItem(
                              value: lvl,
                              child: Text(
                                lvl.label,
                                style: const TextStyle(color: AppColors.textWhite, fontSize: 13),
                              ),
                            );
                          }).toList(),
                          onChanged: (newLevel) {
                            if (newLevel != null) {
                              ref.read(sessionProvider.notifier).updateProfile(
                                    profile.copyWith(targetCefrLevel: newLevel),
                                  );
                            }
                          },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.spacing24),

              // أزرار التحكم
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radiusButton),
                    ),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => context.push('/placement-test?retake=true'),
                  icon: const Icon(Icons.quiz_outlined, color: AppColors.primaryTurquoise),
                  label: const Text(
                    'إعادة اختبار تحديد المستوى',
                    style: TextStyle(color: AppColors.textWhite),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.alert),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radiusButton),
                    ),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => _showDeleteAccountDialog(context),
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.alert),
                  label: const Text(
                    'حذف بيانات الملف الشخصي',
                    style: TextStyle(color: AppColors.alert),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primaryTurquoise, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textWhite,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
