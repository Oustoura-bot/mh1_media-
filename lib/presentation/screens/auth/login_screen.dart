import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/onboarding_provider.dart';
import '../../../core/enums/placement_status.dart';
import '../../../core/services/local_session_service.dart';
import '../../../core/services/supabase_auth_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/user_session_repository.dart';
import '../../../domain/models/session_models.dart';
import '../../providers/session_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  /// رمز الخطأ (مثلاً `email_not_confirmed`) باش نعرضو الإجراء المناسب.
  String? _errorCode;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// صيفط رابط تأكيد جديد للحساب اللي مازال ما تأكدش.
  Future<void> _resendConfirmationEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      await SupabaseAuthClient.instance.resendConfirmation(email: email);
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('صيفطناه. شوف الإيميل ولا Spam.'),
          duration: Duration(seconds: 4),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'ما قدرناش نصيفطو الرابط دابا. عاود من بعد شي دقيقة.';
      });
    }
  }

  Future<void> _navigateAfterLogin(LocalUserProfile? profile) async {
    final placementStatus = await UserSessionRepository().getPlacementStatus();
    if (!mounted) return;
    await ref.read(onboardingProvider.notifier).load();
    if (!mounted) return;

    if ((profile?.placementCompleted == true) ||
        placementStatus == PlacementStatus.completed) {
      context.go('/home');
    } else {
      context.go('/placement-test');
    }
  }

  Future<void> _handleEmailLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'يرجى إدخال البريد الإلكتروني وكلمة المرور أولاً';
      });
      return;
    }

    if (!LocalSessionService.isValidEmail(email)) {
      setState(() {
        _errorMessage = 'صيغة البريد الإلكتروني غير صحيحة';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _errorCode = null;
    });

    try {
      final session = await ref.read(sessionProvider.notifier).loginWithEmailPassword(
            email: email,
            password: password,
          );
      if (!mounted) return;
      await _navigateAfterLogin(session.profile);
    } on LocalAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.messageAr;
        _errorCode = e.code;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        // آخر حل: حتى هاد الحالة كتعطي رسالة مفهومة، بلا أي استثناء خام.
        _errorMessage = 'تعذر تسجيل الدخول. تحقق من الإيميل وكلمة المرور، '
            'ولا استعمل «نسيت كلمة المرور» باش تصاوب كلمة جديدة.';
      });
    }
  }

  Future<void> _handleProfileSwitch(String userId) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final success = await ref.read(sessionProvider.notifier).login(userId);
    if (!mounted) return;

    if (success) {
      final profile = ref.read(sessionProvider).profile;
      await _navigateAfterLogin(profile);
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = 'تعذر تحميل الملف الشخصي، يرجى المحاولة مرة أخرى';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final profilesAsync = ref.watch(savedProfilesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('تسجيل الدخول'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.spacing24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'BeFahm',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  fontFamily: AppTypography.fontLatin,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'مرحباً بعودتك',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'أدخل بريدك الإلكتروني وكلمة المرور أو اختر ملفك المحفوظ محلياً على جهازك',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: AppDimens.spacing24),

              // البريد الإلكتروني
              const Text(
                'البريد الإلكتروني',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'name@example.com',
                  prefixIcon: Icon(Icons.email_outlined, color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 16),

              // كلمة المرور
              const Text(
                'كلمة المرور',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textDirection: TextDirection.ltr,
                style: const TextStyle(color: AppColors.textPrimary),
                onSubmitted: (_) => _isLoading ? null : _handleEmailLogin(),
                decoration: InputDecoration(
                  hintText: '••••••••',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.primary),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                if (_errorCode == 'email_not_confirmed') ...[
                  SizedBox(
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _resendConfirmationEmail,
                      icon: const Icon(Icons.mark_email_unread_rounded, size: 18),
                      label: const Text(
                        'صيفط رابط التأكيد مرة أخرى',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.alert.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.alert),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: AppColors.alert, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _isLoading ? null : () => context.push('/forgot-password'),
                  child: const Text(
                    'نسيت كلمة المرور؟',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleEmailLogin,
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.background,
                          ),
                        )
                      : const Text('تسجيل الدخول'),
                ),
              ),

              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDimens.radiusButton),
                        ),
                      ),
                      onPressed: _isLoading ? null : () => context.push('/register'),
                      child: const Text('إنشاء حساب جديد'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.borderTurquoise),
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDimens.radiusButton),
                        ),
                      ),
                      onPressed: _isLoading ? null : () => context.push('/guest'),
                      child: const Text('الدخول كضيف'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),
              profilesAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (profiles) {
                  if (profiles.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'الحسابات المحفوظة على هذا الجهاز',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...profiles.map(
                        (p) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ProfileCard(
                            profile: p,
                            isLoading: _isLoading,
                            onTap: _isLoading ? null : () => _handleProfileSwitch(p.userId),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final LocalUserProfile profile;
  final bool isLoading;
  final VoidCallback? onTap;

  const _ProfileCard({
    required this.profile,
    required this.isLoading,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      child: Container(
        padding: const EdgeInsets.all(AppDimens.spacing16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primaryTurquoiseGlow,
              child: Text(
                profile.displayName.isNotEmpty ? profile.displayName[0] : 'U',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.displayName,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (profile.email.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      profile.email,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontFamily: AppTypography.fontLatin,
                      ),
                    ),
                  ],
                  const SizedBox(height: 3),
                  Text(
                    'المستوى: ${profile.currentCefrLevel.code} • السلسلة: ${profile.streakDays} أيام',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.primary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
