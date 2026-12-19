import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/local_auth_service.dart';
import '../../core/theme/app_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_name.text.trim().length < 2 || !_email.text.contains('@') || _password.text.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخل اسماً صحيحاً وبريداً وكلمة مرور من 4 أحرف على الأقل')));
      return;
    }
    setState(() => _loading = true);
    await LocalAuthService().register(name: _name.text, email: _email.text, password: _password.text);
    if (!mounted) return;
    // حساب جديد: كيختار وقيتة الدراسة اليومية قبل ما يدخل للرئيسية.
    context.go('/study-time?from=onboarding');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: BeOutSubPageAppBar(leading: IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_rounded)), title: const Text('إنشاء حساب محلي')),
      body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 30), children: [
        const Text('ابدأ ملفك التعليمي', style: AppTypography.title),
        const SizedBox(height: 6),
        const Text('سيُحفظ تقدمك على هذا الجهاز لتعود إلى دروسك في أي وقت.', style: AppTypography.caption),
        const SizedBox(height: 24),
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(22)), child: Column(children: [
          _field(_name, 'الاسم الذي سيظهر في التطبيق', Icons.person_outline_rounded, direction: TextDirection.rtl),
          const SizedBox(height: 12),
          _field(_email, 'البريد الإلكتروني', Icons.alternate_email_rounded, direction: TextDirection.ltr, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 12),
          _field(_password, 'كلمة مرور محلية', Icons.lock_outline_rounded, direction: TextDirection.ltr, obscure: true),
          const SizedBox(height: 22),
          SizedBox(height: 52, width: double.infinity, child: ElevatedButton(onPressed: _loading ? null : _register, child: _loading ? const CircularProgressIndicator() : const Text('إنشاء الحساب والبدء'))),
        ])),
        const SizedBox(height: 16),
        TextButton(onPressed: () => context.push('/login'), child: const Text('لديك حساب؟ تسجيل الدخول')),
      ])),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon, {required TextDirection direction, bool obscure = false, TextInputType? keyboardType}) {
    return TextField(controller: c, obscureText: obscure, keyboardType: keyboardType, textDirection: direction, decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)));
  }
}
