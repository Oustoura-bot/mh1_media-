import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/supabase_account_store.dart';
import '../../core/services/supabase_auth_client.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/challenge_service.dart';
import '../providers/session_provider.dart';
import '../widgets/custom_top_bar.dart';

/// تحدي مع صاحب: كود 6 حروف، ولوحة أسبوعية بالدقائق.
class ChallengeScreen extends ConsumerStatefulWidget {
  const ChallengeScreen({super.key});

  @override
  ConsumerState<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends ConsumerState<ChallengeScreen> {
  final ChallengeService _service = ChallengeService.instance;
  final TextEditingController _codeController = TextEditingController();
  Challenge? _challenge;
  List<LeaderboardEntry> _board = const [];
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<SupabaseAccount?> _account() => SupabaseAccountStore.load();

  Future<void> _create() async {
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      final account = await _account();
      if (account == null) {
        throw const SupabaseAuthException('خاصك تكون داخل بحساب باش تصاوب تحدي.', statusCode: 401);
      }
      final name = ref.read(sessionProvider).profile?.displayName ?? 'متعلم';
      final challenge = await _service.create(
        account: account,
        displayName: name,
        random: Random(),
      );
      setState(() {
        _challenge = challenge;
        _info = 'تصاوب التحدي. صيفط الكود لصاحبك.';
      });
      await _loadBoard();
    } catch (error) {
      setState(() => _error = error is SupabaseAuthException
          ? error.messageAr
          : 'ما قدرناش نصاوبو التحدي.');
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
      final account = await _account();
      if (account == null) {
        throw const SupabaseAuthException('خاصك تكون داخل بحساب باش تلحق بتحدي.', statusCode: 401);
      }
      final name = ref.read(sessionProvider).profile?.displayName ?? 'متعلم';
      final challenge = await _service.joinByCode(
        account: account,
        code: _codeController.text,
        displayName: name,
      );
      setState(() {
        _challenge = challenge;
        _info = 'لحقتي بالتحدي.';
      });
      await _loadBoard();
    } catch (error) {
      setState(() => _error = error is SupabaseAuthException
          ? error.messageAr
          : 'ما قدرناش نلحقو بالتحدي.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loadBoard() async {
    final challenge = _challenge;
    final account = await _account();
    if (challenge == null || account == null) return;
    try {
      final board = await _service.leaderboard(
        account: account,
        challengeId: challenge.id,
        week: DateTime.now(),
      );
      if (mounted) setState(() => _board = board);
    } catch (_) {
      // بلا إنترنت: كنخليو اللوحة كيف ما كانت.
    }
  }

  @override
  Widget build(BuildContext context) {
    final week = ChallengeService.weekStart(DateTime.now());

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
        onRefreshPressed: _loadBoard,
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
                  if (_challenge != null) ...[
                    const Text(
                      'الكود ديال التحدي',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _challenge!.code,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 6,
                        fontFamily: AppTypography.fontLatin,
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
                  if (_board.isEmpty)
                    const Text(
                      'ما كايناش نتائج بعد. من بعد أول جلسة تعلم، اللوحة كتتعمر بالدقائق.',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 11.5, height: 1.5),
                    )
                  else
                    for (var i = 0; i < _board.length; i++)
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
                                _board[i].displayName,
                                style: const TextStyle(
                                    color: AppColors.textPrimary, fontSize: 12.5),
                              ),
                            ),
                            Text(
                              '${_board[i].minutes} دقيقة',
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
