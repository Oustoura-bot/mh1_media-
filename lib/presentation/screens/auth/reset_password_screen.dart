import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/local_session_service.dart';
import '../../../core/services/supabase_account_store.dart';
import '../../../core/services/supabase_auth_client.dart';
import '../../../core/theme/app_theme.dart';

/// كلمة المرور الجديدة، من بعد ما المستخدم كيضغط على رابط الإيميل.
///
/// الرابط كيجيب جلسة مؤقتة فـ`SupabaseAccountStore.saveRecovery`، وهاد الشاشة
/// كتستعملها باش تبدل كلمة المرور فالسيرفر، وكتحدّث كلمة المرور المحلية بنفس
/// الوقت باش الدخول بلا إنترنت يقبل الكلمة الجديدة.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, this.state = ''});

  final String state;

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;
  bool _linkValid = true;
  bool _done = false;
  String _accountEmail = '';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _loadSession() async {
    if (widget.state == 'expired') {
      setState(() => _linkValid = false);
      return;
    }

    final account = await SupabaseAccountStore.loadRecovery();
    if (account == null || account.accessToken.isEmpty) {
      if (!mounted) return;
      setState(() => _linkValid = false);
      return;
    }

    final email = await SupabaseAuthClient.instance.fetchUserEmail(account: account);
    if (!mounted) return;
    setState(() => _accountEmail = email);
  }

  Future<void> _submit() async {
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (password.length < 6) {
      setState(() => _errorMessage = 'يجب أن تكون كلمة المرور 6 أحرف على الأقل');
      return;
    }
    if (password != confirm) {
      setState(() => _errorMessage = 'كلمتين المرور ما متساويينش');
      return;
    }

    final account = await SupabaseAccountStore.loadRecovery();
    if (account == null || account.accessToken.isEmpty) {
      setState(() => _linkValid = false);
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await SupabaseAuthClient.instance.updatePassword(
        account: account,
        newPassword: password,
      );

      // باش الدخول المحلي (بلا إنترنت) يقبل الكلمة الجديدة.
      final email = _accountEmail.isNotEmpty
          ? _accountEmail
          : await SupabaseAuthClient.instance.fetchUserEmail(account: account);
      if (email.isNotEmpty) {
        await LocalSessionService().updateLocalPasswordByEmail(
          email: email,
          password: password,
        );
      }

      await SupabaseAccountStore.clearRecovery();
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _done = true;
      });
    } on SupabaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.messageAr;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'ما قدرناش نبدلو كلمة المرور، تحقق من الإنترنت';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('كلمة مرور جديدة'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.spacing24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 2),
                  ),
                  child: Icon(
                    _done ? Icons.check_rounded : Icons.lock_reset_rounded,
                    color: AppColors.primary,
                    size: 34,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  _done
                      ? 'تبدلت كلمة المرور'
                      : _linkValid
                          ? 'اختار كلمة مرور جديدة'
                          : 'الرابط ماشي صالح',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _done
                    ? 'دخل دابا بالإيميل وكلمة المرور الجديدة.'
                    : _linkValid
                        ? (_accountEmail.isEmpty
                            ? 'كتب كلمة المرور الجديدة ديالك.'
                            : 'كلمة المرور الجديدة لـ $_accountEmail')
                        : 'هاد الرابط صلاحيتو سالات ولا تستعمل من قبل. طلب واحد جديد من شاشة «نسيت كلمة المرور».',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),
              if (_linkValid && !_done) ...[
                const Text(
                  'كلمة المرور الجديدة',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscure,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: '6 أحرف على الأقل',
                    prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.primary),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'عاود كتبها',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _confirmController,
                  obscureText: _obscure,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    hintText: '••••••••',
                    prefixIcon: Icon(Icons.lock_outline_rounded, color: AppColors.primary),
                  ),
                ),
              ],
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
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
                          style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : _done
                          ? () => context.go('/login')
                          : _linkValid
                              ? _submit
                              : () => context.go('/forgot-password'),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.background,
                          ),
                        )
                      : Text(
                          _done
                              ? 'رجع لتسجيل الدخول'
                              : _linkValid
                                  ? 'بدّل كلمة المرور'
                                  : 'طلب رابط جديد',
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
