import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/custom_top_bar.dart';
import '../widgets/custom_modal_dialog.dart';

/// الشاشة 16: شاشة الإعدادات والخصوصية وتغيير الخطة (Settings & Privacy Screen)
/// تتيح تعديل الخطة، إعادة تعيين قاعدة البيانات المحلية Drift SQLite، وفحص نافذة BeOut المعتمدة
class SettingsPrivacyScreen extends StatefulWidget {
  const SettingsPrivacyScreen({super.key});

  @override
  State<SettingsPrivacyScreen> createState() => _SettingsPrivacyScreenState();
}

class _SettingsPrivacyScreenState extends State<SettingsPrivacyScreen> {
  int _selectedDuration = 60;
  int _dailyMinutes = 15;
  String _selectedHobby = 'سفر وسياحة';
  bool _offlineAudioCache = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            _showBeOutModal(context);
          }
        },
        onRefreshPressed: () {},
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            // العنوان
            const Text(
              'الإعدادات وتخصيص الخطة والخصوصية',
              style: TextStyle(
                color: AppColors.textWhite,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'تحكم كامل في خطتك التعليمية وبياناتك المخزنة محلياً',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 20),

            // قسم تخصيص الخطة
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('تخصيص الخطة التعليمية:', style: TextStyle(color: AppColors.textWhite, fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 14),

                  // مدة الخطة
                  _buildDropdownRow<int>(
                    label: 'مدة رحلة التعلم',
                    value: _selectedDuration,
                    items: const [
                      DropdownMenuItem(value: 14, child: Text('14 يوماً (مكثف سريع)')),
                      DropdownMenuItem(value: 30, child: Text('30 يوماً (شهر كامل)')),
                      DropdownMenuItem(value: 60, child: Text('60 يوماً (رحلة متوازنة)')),
                      DropdownMenuItem(value: 90, child: Text('90 يوماً (تثبيت عميق)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedDuration = val);
                    },
                  ),
                  const Divider(color: AppColors.border, height: 24),

                  // وقت الدراسة اليومي
                  _buildDropdownRow<int>(
                    label: 'وقت الدراسة اليومي المتاح',
                    value: _dailyMinutes,
                    items: const [
                      DropdownMenuItem(value: 5, child: Text('5 دقائق (خفيف جداً)')),
                      DropdownMenuItem(value: 10, child: Text('10 دقائق')),
                      DropdownMenuItem(value: 15, child: Text('15 دقيقة (موصى به)')),
                      DropdownMenuItem(value: 20, child: Text('20 دقيقة')),
                      DropdownMenuItem(value: 30, child: Text('30 دقيقة')),
                      DropdownMenuItem(value: 45, child: Text('45 دقيقة')),
                      DropdownMenuItem(value: 60, child: Text('60 دقيقة (ساعة كاملة)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _dailyMinutes = val);
                    },
                  ),
                  const Divider(color: AppColors.border, height: 24),

                  // الهواية الرئيسية
                  _buildDropdownRow<String>(
                    label: 'سياق الدروس والهواية',
                    value: _selectedHobby,
                    items: const [
                      DropdownMenuItem(value: 'سفر وسياحة', child: Text('سفر وسياحة (Travel & Tourism)')),
                      DropdownMenuItem(value: 'تقنية وبرمجة', child: Text('تقنية وبرمجة (Tech & Coding)')),
                      DropdownMenuItem(value: 'كرة قدم ورياضة', child: Text('كرة قدم ورياضة (Football & Sports)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedHobby = val);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // زر فتح نافذة BeOut المعتمدة (الصورة 2)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF142436),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.primaryTurquoise.withOpacity(0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'نافذة التحقق وكلمة السر (الصورة 2)',
                        style: TextStyle(color: AppColors.primaryTurquoise, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTurquoiseGlow,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('BeOut Modal', style: TextStyle(color: AppColors.primaryTurquoise, fontSize: 10, fontFamily: 'Roboto')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'عرض وتجربة النافذة المنبثقة المطابقة بنسبة 100% للتصميم المرفق مع كود Pin وتوقيع المطورين.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF15E5B4),
                        foregroundColor: const Color(0xFF090D16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => _showBeOutModal(context),
                      child: const Text('فتح النافذة المنبثقة المعتمدة', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // قسم الخصوصية وتخزين SQLite
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('الخصوصية والبيانات المحلية:', style: TextStyle(color: AppColors.textWhite, fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('تشغيل المقاطع الصوتية أوفلاين', style: TextStyle(color: AppColors.textWhite, fontSize: 12)),
                    subtitle: const Text('جميع ملفات الصوت مخففة ومخزنة محلياً للأجهزة الضعيفة', style: TextStyle(color: AppColors.textSubtle, fontSize: 10)),
                    value: _offlineAudioCache,
                    activeColor: AppColors.primaryTurquoise,
                    onChanged: (val) => setState(() => _offlineAudioCache = val),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFFF4D4D),
                      side: const BorderSide(color: Color(0xFFFF4D4D)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم تفريغ وإعادة تعيين قاعدة بيانات Drift SQLite')),
                      );
                    },
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('إعادة ضبط بيانات التقدم المحلي', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownRow<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButton<T>(
            value: value,
            dropdownColor: AppColors.surface,
            underline: const SizedBox(),
            items: items,
            onChanged: onChanged,
            style: const TextStyle(color: AppColors.primaryTurquoise, fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  void _showBeOutModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => CustomModalDialog(
        title: 'أكتب كلمة السر الجديدة للدخول !!',
        description:
            'لقد قمنا بتغيير كلمة السر الخاصة بـ التطبيق المرجوا إدخال كلمة السر الجديدة أو الضغط على "الحصول على كلمة السر" للإنتقال الى المكان الذي يوجد فيه كلمة السر',
        primaryButtonText: 'الحصول على كلمة السر',
        secondaryButtonText: 'دخول',
        onPrimaryPressed: () => Navigator.of(ctx).pop(),
        onSecondaryPressed: () => Navigator.of(ctx).pop(),
      ),
    );
  }
}
