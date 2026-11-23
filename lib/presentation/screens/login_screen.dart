import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/local_auth_service.dart';
import '../../core/theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      _message('أدخل البريد الإلكتروني وكلمة المرور');
      return;
    }
    setState(() => _loading = true);
    final ok = await LocalAuthService().login(email: _email.text, password: _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (!ok) {
      _message('بيانات الدخول غير صحيحة. جرّب إنشاء حساب محلي أولاً.');
      return;
    }
    context.go('/home');
  }

  void _message(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    return _AuthScaffold(
      title: 'مرحباً بعودتك',
      subtitle: 'تابع رحلتك من حيث توقفت',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field(_email, 'البريد الإلكتروني', Icons.alternate_email_rounded, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 12),
          _field(_password, 'كلمة المرور', Icons.lock_outline_rounded, obscure: _obscure, suffix: IconButton(icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setState(() => _obscure = !_obscure))),
          const SizedBox(height: 22),
          SizedBox(height: 52, child: ElevatedButton(onPressed: _loading ? null : _login, child: _loading ? const CircularProgressIndicator() : const Text('تسجيل الدخول'))),
          const SizedBox(height: 12),
          TextButton(onPressed: () => context.push('/register'), child: const Text('ليس لديك حساب؟ أنشئ حساباً محلياً')),
          const SizedBox(height: 18),
          OutlinedButton.icon(onPressed: () async { await LocalAuthService().continueAsGuest(); if (context.mounted) context.go('/home'); }, icon: const Icon(Icons.explore_outlined), label: const Text('المتابعة كضيف')),
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, IconData icon, {bool obscure = false, Widget? suffix, TextInputType? keyboardType}) {
    return TextField(controller: controller, obscureText: obscure, keyboardType: keyboardType, textDirection: TextDirection.ltr, decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), suffixIcon: suffix));
  }
}

class _AuthScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _AuthScaffold({required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: BeOutSubPageAppBar(leading: IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_rounded)), title: const Text('English Journey 60')),
      body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 30), children: [
        Container(width: 74, height: 74, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: .12), borderRadius: BorderRadius.circular(22)), child: const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 38)),
        const SizedBox(height: 24),
        Text(title, style: AppTypography.title),
        const SizedBox(height: 5),
        Text(subtitle, style: AppTypography.caption),
        const SizedBox(height: 28),
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(22)), child: child),
        const SizedBox(height: 18),
        const Text('حسابك محلي على هذا الجهاز. يمكنك التعلم دون اتصال بالإنترنت.', textAlign: TextAlign.center, style: AppTypography.caption),
      ])),
    );
  }
}
