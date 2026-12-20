import '../../core/services/supabase_account_store.dart';
import '../../core/services/supabase_auth_client.dart';
import 'challenge_cache.dart';
import 'challenge_service.dart';

/// حالة الشاشة: التحدي الحالي، اللوحة، ودقائق المستخدم فهاد الأسبوع.
class ChallengeSnapshot {
  const ChallengeSnapshot({
    this.challenge,
    this.board = const [],
    this.myMinutes = 0,
    this.online = true,
    this.notice,
  });

  final CachedChallenge? challenge;
  final List<LeaderboardEntry> board;
  final int myMinutes;
  final bool online;
  final String? notice;
}

/// كل منطق التحدي فبلاصة وحدة: هوية الجهاز، الإنشاء، الانضمام، واللوحة.
///
/// الهوية: إلا كان المستخدم داخل بحساب كنسعملوه؛ إلا ما كانش كنصاوبو حساب
/// جهاز مجهول (anonymous) مرة وحدة وكيتخزن فالجهاز — بلا تسجيل وبلا إيميل.
class ChallengeHub {
  ChallengeHub({
    ChallengeService? service,
    SupabaseAuthClient? auth,
    ChallengeCache? cache,
    Future<SupabaseAccount?> Function()? loadAccount,
    Future<void> Function(SupabaseAccount account)? saveAccount,
    Future<String> Function()? loadDisplayName,
    Future<int> Function()? loadWeekMinutes,
  })  : _service = service ?? ChallengeService.instance,
        _auth = auth ?? SupabaseAuthClient.instance,
        _cache = cache ?? ChallengeCache(),
        _loadAccount = loadAccount ?? SupabaseAccountStore.load,
        _saveAccount = saveAccount ?? SupabaseAccountStore.save,
        _loadDisplayName = loadDisplayName ?? (() async => 'متعلم'),
        _loadWeekMinutes = loadWeekMinutes ?? (() async => 0);

  final ChallengeService _service;
  final SupabaseAuthClient _auth;
  final ChallengeCache _cache;
  final Future<SupabaseAccount?> Function() _loadAccount;
  final Future<void> Function(SupabaseAccount account) _saveAccount;
  final Future<String> Function() _loadDisplayName;
  final Future<int> Function() _loadWeekMinutes;

  /// الجلسة المستعملة فهاد الدورة، باش ما نعاودوش نجددو التوكن لكل طلب.
  SupabaseAccount? _session;

  /// جملة وحدة واضحة ملي التحدي ما يقدرش يخدم بلا إنترنت.
  static const String offlineLine =
      'التحدي مع صاحب كيحتاج إنترنت — دقائقك كتبقى محفوظة فالجهاز.';

  static const String identityLine =
      'ما قدرناش نوصلو للسيرفر. تأكد من الإنترنت وعاود جرب.';

  bool get isAvailable => _service.isEnabled;

  /// كيقرا الحالة كاملة: التحدي المحفوظ + دقائق الأسبوع + اللوحة.
  Future<ChallengeSnapshot> load() async {
    final minutes = await _safeMinutes();
    final cached = await _cache.load();
    if (cached == null) {
      return ChallengeSnapshot(myMinutes: minutes, online: isAvailable);
    }
    if (!isAvailable) {
      return ChallengeSnapshot(
        challenge: cached,
        myMinutes: minutes,
        online: false,
        notice: offlineLine,
      );
    }
    try {
      final board = await _withAccount(
        (account) => _syncBoard(account, cached, minutes),
      );
      return ChallengeSnapshot(
        challenge: cached,
        board: board,
        myMinutes: minutes,
        online: true,
      );
    } catch (_) {
      return ChallengeSnapshot(
        challenge: cached,
        myMinutes: minutes,
        online: false,
        notice: offlineLine,
      );
    }
  }

  /// كيصاوب تحدي جديد بكود 6 حروف ويرجعو.
  Future<ChallengeSnapshot> create() async {
    if (!isAvailable) {
      return ChallengeSnapshot(myMinutes: await _safeMinutes(), online: false, notice: offlineLine);
    }
    final minutes = await _safeMinutes();
    final displayName = await _safeName();
    final challenge = await _withAccount(
      (account) => _service.create(account: account, displayName: displayName),
    );
    final cached = CachedChallenge(
      id: challenge.id,
      code: challenge.code,
      joinedAt: DateTime.now(),
    );
    await _cache.save(cached);
    final board = await _withAccount(
      (account) => _syncBoard(account, cached, minutes),
    );
    return ChallengeSnapshot(
      challenge: cached,
      board: board,
      myMinutes: minutes,
      online: true,
    );
  }

  /// كيلحق بتحدي صاحبك بالكود.
  Future<ChallengeSnapshot> join(String code) async {
    if (!isAvailable) {
      return ChallengeSnapshot(myMinutes: await _safeMinutes(), online: false, notice: offlineLine);
    }
    final minutes = await _safeMinutes();
    final displayName = await _safeName();
    final challenge = await _withAccount(
      (account) => _service.joinByCode(
        account: account,
        code: code,
        displayName: displayName,
      ),
    );
    final cached = CachedChallenge(
      id: challenge.id,
      code: challenge.code,
      joinedAt: DateTime.now(),
    );
    await _cache.save(cached);
    final board = await _withAccount(
      (account) => _syncBoard(account, cached, minutes),
    );
    return ChallengeSnapshot(
      challenge: cached,
      board: board,
      myMinutes: minutes,
      online: true,
    );
  }

  /// كيرفع دقائق الأسبوع من بعد كيجيب اللوحة.
  Future<List<LeaderboardEntry>> _syncBoard(
    SupabaseAccount account,
    CachedChallenge challenge,
    int minutes,
  ) async {
    final now = DateTime.now();
    await _service.pushMinutes(
      account: account,
      challengeId: challenge.id,
      week: now,
      minutes: minutes,
    );
    return _service.leaderboard(
      account: account,
      challengeId: challenge.id,
      week: now,
    );
  }

  /// كينفذ العملية بهوية الجهاز، وكيعاود مرة وحدة بتوكن مجدد إلا سالات الجلسة.
  Future<T> _withAccount<T>(Future<T> Function(SupabaseAccount account) run) async {
    final account = await _ensureIdentity();
    try {
      return await run(account);
    } on SupabaseAuthException catch (error) {
      if (error.statusCode != 401) {
        rethrow;
      }
      final renewed = await _renew(account);
      return run(renewed);
    }
  }

  Future<SupabaseAccount> _ensureIdentity() async {
    final cached = _session;
    if (cached != null && cached.accessToken.isNotEmpty) {
      return cached;
    }
    final existing = await _loadAccount();
    if (existing != null && existing.userId.isNotEmpty && existing.accessToken.isNotEmpty) {
      _session = existing;
      return existing;
    }
    return _createIdentity();
  }

  Future<SupabaseAccount> _renew(SupabaseAccount account) async {
    try {
      final renewed = await _auth.refresh(account);
      if (renewed.accessToken.isNotEmpty) {
        await _saveAccount(renewed);
        _session = renewed;
        return renewed;
      }
    } catch (_) {
      // ما قدرناش نجددو: كنصاوبو هوية جديدة (التحدي كيبقى بالكود).
    }
    return _createIdentity();
  }

  Future<SupabaseAccount> _createIdentity() async {
    if (!_auth.isEnabled) {
      throw const SupabaseAuthException(identityLine, statusCode: 503);
    }
    try {
      final account = await _auth.signInAnonymously(displayName: await _safeName());
      await _saveAccount(account);
      _session = account;
      return account;
    } on SupabaseAuthException catch (error) {
      throw SupabaseAuthException(identityLine, statusCode: error.statusCode);
    } catch (_) {
      throw const SupabaseAuthException(identityLine, statusCode: 503);
    }
  }

  Future<int> _safeMinutes() async {
    try {
      return await _loadWeekMinutes();
    } catch (_) {
      return 0;
    }
  }

  Future<String> _safeName() async {
    try {
      final name = (await _loadDisplayName()).trim();
      return name.isEmpty ? 'متعلم' : name;
    } catch (_) {
      return 'متعلم';
    }
  }
}
