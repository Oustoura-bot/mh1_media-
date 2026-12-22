import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:befahm/core/services/local_session_service.dart';
import 'package:befahm/core/services/password_hasher.dart';

/// إعادة إنتاج تسجيل الدخول المحلي على جهاز فيه بيانات محفوظة من نسخة قديمة:
/// نفس المفاتيح اللي كتكتبها النسخ السابقة، وحساب بكلمة مرور حديثة وأخرى قديمة.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const userId = 'usr_old1234';
  const email = 'sidimohsidimoh855@gmail.com';
  const password = 'secret123';

  Map<String, dynamic> profileMap(String hash) => <String, dynamic>{
        'userId': userId,
        'displayName': 'المتعلم',
        'email': email,
        'passwordHash': hash,
        'createdAt': '2026-12-01T10:00:00.000',
        'lastActiveAt': '2026-12-20T10:00:00.000',
        'currentCefrLevel': 'A2',
        'targetCefrLevel': 'B1',
        'dailyMinutes': 15,
        'totalDays': 60,
        'streakDays': 3,
        'xpPoints': 120,
        'isGuest': 0,
        'placementCompleted': 1,
        'planStartedAt': '2026-12-01T10:05:00.000',
        'lastOpenedAt': '2026-12-20T10:00:00.000',
      };

  void seed(Map<String, dynamic> profile, {bool withLeitnerCards = false}) {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ej60_saved_profiles_list': <String>[userId],
      'ej60_local_profile_$userId': jsonEncode(profile),
      'ej60_session_active_user_id': userId,
      'ej60_session_status': 'localUser',
      'ej60_placement_status': 'completed',
      // علامة نافذة واتساب الجديدة (bool، ماشي JSON) — خاصها ما تخربش شي حاجة.
      'befahm_whatsapp_prompt_shown_v1_$userId': true,
      if (withLeitnerCards)
        'ej60_leitner_cards_$userId': jsonEncode(<Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'card_1',
            'user_id': userId,
            'vocabulary_item_id': 'w_tr_01',
            'hobby_id': 'travel',
            'box_number': 2,
            'interval_days': 3,
            'ease_factor': 2.5,
            'repetition_count': 1,
            'failure_count': 0,
            'last_reviewed_at': '2026-12-19T10:00:00.000',
            'next_review_at': '2026-12-22T10:00:00.000',
            'current_context_en': 'definition',
            'mastery_state_code': 'recognizes',
          },
        ]),
    });
  }

  test('دخول محلي بكلمة مرور حديثة على بيانات محفوظة', () async {
    seed(profileMap(PasswordHasher.hash(password)));
    final session = await LocalSessionService().loginWithEmailPassword(
      email: email,
      password: password,
    );
    expect(session.profile?.email, email);
    expect(session.profile?.placementCompleted, isTrue);
  });

  test('دخول محلي بكلمة مرور بالصيغة القديمة (مع الترحيل)', () async {
    seed(profileMap(LocalSessionService.legacyHashPassword(password)));
    final session = await LocalSessionService().loginWithEmailPassword(
      email: email,
      password: password,
    );
    expect(session.profile?.email, email);
  });

  test('بطاقات محفوظة من نسخة قديمة (بلا tested_contexts) ما كتخرخش الدخول', () async {
    seed(profileMap(PasswordHasher.hash(password)), withLeitnerCards: true);
    final session = await LocalSessionService().loginWithEmailPassword(
      email: email,
      password: password,
    );
    expect(session.profile?.email, email);
  });
}
