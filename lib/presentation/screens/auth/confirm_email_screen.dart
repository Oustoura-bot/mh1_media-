import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/supabase_auth_client.dart';
import '../../../core/theme/app_theme.dart';

/// شاشة «أكّد الإيميل ومن بعد دخل».
///
/// كتبان من بعد التسجيل (الحساب السحابي كيتسنى تأكيد الإيميل)، ومن بعد ما
/// المستخدم كيضغط على الرابط اللي كيرجعو للتطبيق (`befahm://auth-callback`).
class ConfirmEmailScreen extends ConsumerStatefulWidget {
  const ConfirmEmailScreen({super.key, this.email = '', this.state = ''});

  final String email;
  final String state;

  @override
  ConsumerState<ConfirmEmailScreen> createState() => _ConfirmEmailScreenState();
}

class _ConfirmEmailScreenState extends ConsumerState<ConfirmEmailScreen> {
  bool _isResending = false;
  String? _infoMessage;
  String? _errorMessage;

  bool get _isConfirmed => widget.state == 'confirmed';

  Future<void> _resend() async {
    final email = widget.email.trim();
    if (email.isEmpty) {
      setState(() => _errorMessage = 'ما عندناش الإيميل، عاود سجل الدخول');
      return;
    }

    setState(() {
      _isResending = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      await SupabaseAuthClient.instance.resendConfirmation(email: email);
      if (!mounted) return;
      setState(() {
        _isResending = false;
        _infoMessage = 'صيفطنا الإيميل مرة أخرى. شوف الصندوق ديالك وحتى Spam.';
      });
    } on SupabaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _isResending = false;
        _errorMessage = e.messageAr;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isResending = false;
        _errorMessage = 'ما قدرناش نصيفطو الإيميل، تحقق من الإنترنت';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = widget.email.trim();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isConfirmed ? 'تم تأكيد الحساب' : 'تأكيد الإيميل'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/login');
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
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _isConfirmed ? AppColors.primary : AppColors.border,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    _isConfirmed
                        ? Icons.verified_rounded
                        : Icons.mark_email_unread_rounded,
                    color: AppColors.primary,
                    size: 34,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  _isConfirmed ? 'تأكد الحساب ديالك' : 'باقي خاصك تأكد الإيميل',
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
                _isConfirmed
                    ? 'الحساب السحابي واجد. دخل بالإيميل والباسورد باش نرجعو ليك التقدم ديالك.'
                    : 'صيفطنا رابط التأكيد${email.isEmpty ? '' : ' لـ $email'}. حل الإيميل من نفس التيليفون وضغط على الرابط، ومن بعد رجع هنا.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
              if (!_isConfirmed) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StepRow(number: '1', text: 'حل الإيميل (شوف حتى Spam).'),
                      SizedBox(height: 10),
                      _StepRow(number: '2', text: 'ضغط على الرابط من نفس التيليفون.'),
                      SizedBox(height: 10),
                      _StepRow(number: '3', text: 'رجع للتطبيق وسجل الدخول.'),
                    ],
                  ),
                ),
              ],
              if (_infoMessage != null) ...[
                const SizedBox(height: 14),
                _MessageBox(text: _infoMessage!, isError: false),
              ],
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                _MessageBox(text: _errorMessage!, isError: true),
              ],
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('دخل بالإيميل والباسورد'),
                ),
              ),
              if (!_isConfirmed) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.borderTurquoise),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusButton),
                      ),
                    ),
                    onPressed: _isResending ? null : _resend,
                    child: _isResending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: AppColors.primary,
                            ),
                          )
                        : const Text('عاود صيفط الإيميل'),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: TextButton(
                    onPressed: () => context.go('/placement-test'),
                    child: const Text(
                      'كمّل دابا بلا حساب سحابي',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.16),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({required this.text, required this.isError});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.alert : AppColors.primary;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
            color: color,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
