import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/services/supabase_auth_client.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/challenge_hub.dart';
import '../../data/repositories/challenge_service.dart';
import '../providers/challenge_provider.dart';
import '../widgets/custom_top_bar.dart';

/// تحدي مع صاحب: كود 6 حروف، ولوحة أسبوعية بالدقائق.
///
/// ما كاينش تسجيل: أول مرة كيتصاوب حساب جهاز مجهول فالخلفية، والكود كيتشارك
/// مع صاحبك باش يلحق. بلا إنترنت كيبان سطر واحد واضح وكتشف دقائقك أنت.
class ChallengeScreen extends ConsumerStatefulWidget {
  const ChallengeScreen({super.key});

  @override
  ConsumerState<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends ConsumerState<ChallengeScreen> {
  final TextEditingController _codeController = TextEditingController();
  ChallengeSnapshot? _snapshot;
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  ChallengeHub get _hub => ref.read(challengeHubProvider);

  Future<void> _load() async {
    final snapshot = await _hub.load();
    if (!mounted) return;
    setState(() => _snapshot = snapshot);
  }

  Future<void> _create() async {
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      final snapshot = await _hub.create();
      if (!mounted) return;
      setState(() {
        _snapshot = snapshot;
        _info = 'تصاوب التحدي. صيفط الكود لصاحبك.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _messageOf(error, 'ما قدرناش نصاوبو التحدي.'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join() async {
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      final snapshot = await _hub.join(_codeController.text);
      if (!mounted) return;
      setState(() {
        _snapshot = snapshot;
        _info = 'لحقتي بالتحدي.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _messageOf(error, 'ما قدرناش نلحقو بالتحدي.'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shareCode() async {
    final code = _snapshot?.challenge?.code;
    if (code == null || code.isEmpty) return;
    final text = 'تحدي مع صاحب فاللغة الإنجليزية على BeFahm. الكود: $code';
    await Clipboard.setData(ClipboardData(text: code));
    try {
      await Share.share(text);
    } catch (_) {
      // إلا ما تعطاتش نافذة المشاركة، الكود باقي فالحافظة.
    }
    if (!mounted) return;
    setState(() => _info = 'تنسخ الكود: $code');
  }

  String _messageOf(Object error, String fallback) {
    if (error is SupabaseAuthException) {
      return error.messageAr;
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    final week = ChallengeService.weekStart(DateTime.now());
    final challenge = snapshot?.challenge;
    final notice = snapshot?.notice;
    final board = snapshot?.board ?? const <LeaderboardEntry>[];
    final myMinutes = snapshot?.myMinutes ?? 0;
    final showMyRow = board.isEmpty && snapshot != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/home');
          }
        },
        onRefreshPressed: _load,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            const Text(
              'تحدي مع صاحب',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'صاوب كود 6 حروف وصيفطو لصاحبك، ولا دخل الكود ديالو. اللوحة كتقارن دقائق التعلم ديال هاد الأسبوع.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.5),
            ),
            if (notice != null) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      notice,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (challenge != null) ...[
                    const Text(
                      'الكود ديال التحدي',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      challenge.code,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 6,
                        fontFamily: AppTypography.fontLatin,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 40,
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _shareCode,
                        icon: const Icon(Icons.ios_share_rounded, size: 16),
                        label: const Text(
                          'شارك الكود',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.borderTurquoise),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _busy ? null : _create,
                      icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                      label: const Text('صاوب تحدي جديد',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.background,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _codeController,
                          textAlign: TextAlign.center,
                          textCapitalization: TextCapitalization.characters,
                          maxLength: 6,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            letterSpacing: 4,
                            fontFamily: AppTypography.fontLatin,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: 'ABC123',
                            hintStyle: const TextStyle(color: AppColors.textSecondary),
                            filled: true,
                            fillColor: const Color(0xFF1B1E2B),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          onPressed: _busy ? null : _join,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFF1B1E2B),
                            side: const BorderSide(color: AppColors.borderTurquoise),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('لحق',
                              style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                  if (_info != null) ...[
                    const SizedBox(height: 10),
                    Text(_info!,
                        style: const TextStyle(color: AppColors.primary, fontSize: 11)),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!,
                        style: const TextStyle(color: AppColors.error, fontSize: 11)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.primaryTurquoiseGlow,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: AppColors.borderTurquoise),
                        ),
                        child: const Icon(Icons.leaderboard_rounded,
                            color: AppColors.primary, size: 16),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'لوحة هاد الأسبوع',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${week.day}/${week.month}',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (board.isEmpty && !showMyRow)
                    const Text(
                      'ما كايناش نتائج بعد. من بعد أول جلسة تعلم، اللوحة كتتعمر بالدقائق.',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 11.5, height: 1.5),
                    )
                  else if (board.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 22,
                            child: Text(
                              '1',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Expanded(
                            child: Text(
                              'أنت',
                              style: TextStyle(
                                  color: AppColors.textPrimary, fontSize: 12.5),
                            ),
                          ),
                          Text(
                            '$myMinutes دقيقة',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 11.5),
                          ),
                        ],
                      ),
                    )
                  else
                    for (var i = 0; i < board.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 22,
                              child: Text(
                                '${i + 1}',
                                style: TextStyle(
                                  color: i == 0 ? AppColors.primary : AppColors.textSecondary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                board[i].displayName,
                                style: const TextStyle(
                                    color: AppColors.textPrimary, fontSize: 12.5),
                              ),
                            ),
                            Text(
                              '${board[i].minutes} دقيقة',
                              style: const TextStyle(
                                  color: AppColors.textSecondary, fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
