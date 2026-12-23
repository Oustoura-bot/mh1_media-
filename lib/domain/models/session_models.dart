import '../../core/enums/cefr_level.dart';

/// حالات الجلسة المحلية (Local Session Status)
enum LocalSessionStatus {
  newUser,    // مستخدم جديد لأول مرة
  guest,      // ضيف محلي بدون حساب مسمى
  localUser,  // مستخدم محلي مسجل
  signedOut,  // مسجل خروج
}

/// نموذج الملف الشخصي للمتعلم المحلي
class LocalUserProfile {
  final String userId;
  final String displayName;

  /// السمية بالحروف اللاتينية (اختيارية) — كتستعمل فالشهادة الإنجليزية.
  final String latinName;
  final String email;
  final String passwordHash;
  final DateTime createdAt;
  final DateTime lastActiveAt;
  final CefrLevel currentCefrLevel;
  final CefrLevel targetCefrLevel;
  final int dailyMinutes;
  final int totalDays;
  final int streakDays;
  final int xpPoints;
  final bool isGuest;
  final bool placementCompleted;
  final DateTime? planStartedAt;
  final DateTime? lastOpenedAt;

  const LocalUserProfile({
    required this.userId,
    required this.displayName,
    this.latinName = '',
    this.email = '',
    this.passwordHash = '',
    required this.createdAt,
    required this.lastActiveAt,
    this.currentCefrLevel = CefrLevel.preA1,
    this.targetCefrLevel = CefrLevel.b1,
    this.dailyMinutes = 15,
    this.totalDays = 60,
    this.streakDays = 0,
    this.xpPoints = 0,
    this.isGuest = false,
    this.placementCompleted = false,
    this.planStartedAt,
    this.lastOpenedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'displayName': displayName,
      'latinName': latinName,
      'email': email,
      'passwordHash': passwordHash,
      'createdAt': createdAt.toIso8601String(),
      'lastActiveAt': lastActiveAt.toIso8601String(),
      'currentCefrLevel': currentCefrLevel.code,
      'targetCefrLevel': targetCefrLevel.code,
      'dailyMinutes': dailyMinutes,
      'totalDays': totalDays,
      'streakDays': streakDays,
      'xpPoints': xpPoints,
      'isGuest': isGuest ? 1 : 0,
      'placementCompleted': placementCompleted ? 1 : 0,
      'planStartedAt': planStartedAt?.toIso8601String(),
      'lastOpenedAt': lastOpenedAt?.toIso8601String(),
    };
  }

  factory LocalUserProfile.fromMap(Map<String, dynamic> map) {
    return LocalUserProfile(
      userId: map['userId'] as String,
      displayName: map['displayName'] as String? ?? 'المتعلم',
      latinName: map['latinName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      passwordHash: map['passwordHash'] as String? ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      lastActiveAt: DateTime.tryParse(map['lastActiveAt'] as String? ?? '') ?? DateTime.now(),
      currentCefrLevel: CefrLevel.fromString(map['currentCefrLevel'] as String? ?? 'preA1'),
      targetCefrLevel: CefrLevel.fromString(map['targetCefrLevel'] as String? ?? 'b1'),
      dailyMinutes: (map['dailyMinutes'] as int?) ?? 15,
      totalDays: (map['totalDays'] as int?) ?? 60,
      streakDays: (map['streakDays'] as int?) ?? 0,
      xpPoints: (map['xpPoints'] as int?) ?? 0,
      isGuest: (map['isGuest'] as int? ?? 0) == 1,
      placementCompleted: (map['placementCompleted'] as int? ?? 0) == 1,
      planStartedAt: map['planStartedAt'] != null ? DateTime.tryParse(map['planStartedAt'] as String) : null,
      lastOpenedAt: map['lastOpenedAt'] != null ? DateTime.tryParse(map['lastOpenedAt'] as String) : null,
    );
  }

  LocalUserProfile copyWith({
    String? displayName,
    String? latinName,
    String? email,
    String? passwordHash,
    DateTime? lastActiveAt,
    CefrLevel? currentCefrLevel,
    CefrLevel? targetCefrLevel,
    int? dailyMinutes,
    int? totalDays,
    int? streakDays,
    int? xpPoints,
    bool? isGuest,
    bool? placementCompleted,
    DateTime? planStartedAt,
    DateTime? lastOpenedAt,
  }) {
    return LocalUserProfile(
      userId: userId,
      displayName: displayName ?? this.displayName,
      latinName: latinName ?? this.latinName,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      currentCefrLevel: currentCefrLevel ?? this.currentCefrLevel,
      targetCefrLevel: targetCefrLevel ?? this.targetCefrLevel,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      totalDays: totalDays ?? this.totalDays,
      streakDays: streakDays ?? this.streakDays,
      xpPoints: xpPoints ?? this.xpPoints,
      isGuest: isGuest ?? this.isGuest,
      placementCompleted: placementCompleted ?? this.placementCompleted,
      planStartedAt: planStartedAt ?? this.planStartedAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
    );
  }
}

/// حالة الجلسة النشطة الحالية
class ActiveUserSession {
  final LocalSessionStatus status;
  final LocalUserProfile? profile;
  final String? activeSessionToken;

  const ActiveUserSession({
    required this.status,
    this.profile,
    this.activeSessionToken,
  });

  bool get isAuthenticated =>
      status == LocalSessionStatus.guest || status == LocalSessionStatus.localUser;
  bool get isGuest => status == LocalSessionStatus.guest;
}
