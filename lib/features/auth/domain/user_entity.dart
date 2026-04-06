import 'package:cloud_firestore/cloud_firestore.dart';

// ═══════════════════════════════════════
//  USER ENTITY — Core domain model
// ═══════════════════════════════════════
class UserEntity {
  final String uid;
  final String displayName;
  final String email;
  final int avatarId;
  final String? photoUrl;
  final int level;
  final int totalXp;
  final int totalSedekah;
  final int currentStreak;
  final int longestStreak;
  final List<String> badges;
  final List<String> circleIds;
  final UserSettings settings;
  final DateTime createdAt;
  final DateTime lastActiveAt;

  const UserEntity({
    required this.uid,
    required this.displayName,
    required this.email,
    this.avatarId = 1,
    this.photoUrl,
    this.level = 1,
    this.totalXp = 0,
    this.totalSedekah = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.badges = const [],
    this.circleIds = const [],
    this.settings = const UserSettings(),
    required this.createdAt,
    required this.lastActiveAt,
  });

  // Derived: get level title from XP
  String get levelTitle {
    if (level <= 3) return 'Mubtadi';        // Beginner
    if (level <= 7) return 'Mutasabbib';    // Effort-maker
    if (level <= 12) return 'Abid';         // Worshipper
    if (level <= 20) return 'Muhsin';       // Doer of Good
    if (level <= 35) return 'Mutawakil';    // Trusting
    if (level <= 55) return 'Mukhlis';      // Sincere
    if (level <= 80) return 'Muttaqin';     // God-fearing
    if (level <= 99) return 'Arif';         // Knower
    return 'Wali';                          // Close to God
  }

  static String getAvatarPath(int id) {
    // We have 6 cropped avatars from the provided image
    final index = ((id - 1) % 6) + 1;
    return 'assets/images/avatars/avatar_$index.png';
  }

  static Map<int, String> get levelGuide => {
    1: 'Mubtadi',
    4: 'Mutasabbib',
    8: 'Abid',
    13: 'Muhsin',
    21: 'Mutawakil',
    36: 'Mukhlis',
    56: 'Muttaqin',
    81: 'Arif',
    100: 'Wali',
  };

  // XP needed for next level
  int get xpForNextLevel => level * 100;
  double get levelProgress => (totalXp % xpForNextLevel) / xpForNextLevel;

  factory UserEntity.fromFirestore(Map<String, dynamic> data) {
    return UserEntity(
      uid: data['uid'] as String,
      displayName: data['displayName'] as String? ?? 'Pengguna',
      email: data['email'] as String? ?? '',
      avatarId: data['avatarId'] as int? ?? 1,
      photoUrl: data['photoUrl'] as String?,
      level: data['level'] as int? ?? 1,
      totalXp: data['totalXp'] as int? ?? 0,
      totalSedekah: data['totalSedekah'] as int? ?? 0,
      currentStreak: data['currentStreak'] as int? ?? 0,
      longestStreak: data['longestStreak'] as int? ?? 0,
      badges: List<String>.from(data['badges'] ?? []),
      circleIds: List<String>.from(data['circleIds'] ?? []),
      settings: UserSettings.fromMap(
          data['settings'] as Map<String, dynamic>? ?? {}),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastActiveAt:
          (data['lastActiveAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'uid': uid,
        'displayName': displayName,
        'email': email,
        'avatarId': avatarId,
        'photoUrl': photoUrl,
        'level': level,
        'totalXp': totalXp,
        'totalSedekah': totalSedekah,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'badges': badges,
        'circleIds': circleIds,
        'settings': settings.toMap(),
        'createdAt': Timestamp.fromDate(createdAt),
        'lastActiveAt': Timestamp.fromDate(lastActiveAt),
      };

  UserEntity copyWith({
    String? displayName,
    int? avatarId,
    String? photoUrl,
    int? level,
    int? totalXp,
    int? totalSedekah,
    int? currentStreak,
    int? longestStreak,
    List<String>? badges,
    List<String>? circleIds,
    UserSettings? settings,
    DateTime? lastActiveAt,
  }) {
    return UserEntity(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email,
      avatarId: avatarId ?? this.avatarId,
      photoUrl: photoUrl ?? this.photoUrl,
      level: level ?? this.level,
      totalXp: totalXp ?? this.totalXp,
      totalSedekah: totalSedekah ?? this.totalSedekah,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      badges: badges ?? this.badges,
      circleIds: circleIds ?? this.circleIds,
      settings: settings ?? this.settings,
      createdAt: createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }
}

// ─── User Settings ────────────────────────────────────────────────
class UserSettings {
  final String language;
  final String theme;
  final bool biometricEnabled;
  final bool notificationsEnabled;
  final bool collaborativeAlertsEnabled;

  const UserSettings({
    this.language = 'id',
    this.theme = 'dark',
    this.biometricEnabled = false,
    this.notificationsEnabled = true,
    this.collaborativeAlertsEnabled = true,
  });

  factory UserSettings.fromMap(Map<String, dynamic> data) {
    return UserSettings(
      language: data['language'] as String? ?? 'id',
      theme: data['theme'] as String? ?? 'dark',
      biometricEnabled: data['biometricEnabled'] as bool? ?? false,
      notificationsEnabled: data['notificationsEnabled'] as bool? ?? true,
      collaborativeAlertsEnabled:
          data['collaborativeAlertsEnabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'language': language,
        'theme': theme,
        'biometricEnabled': biometricEnabled,
        'notificationsEnabled': notificationsEnabled,
        'collaborativeAlertsEnabled': collaborativeAlertsEnabled,
      };

  UserSettings copyWith({
    String? language,
    String? theme,
    bool? biometricEnabled,
    bool? notificationsEnabled,
    bool? collaborativeAlertsEnabled,
  }) {
    return UserSettings(
      language: language ?? this.language,
      theme: theme ?? this.theme,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      collaborativeAlertsEnabled:
          collaborativeAlertsEnabled ?? this.collaborativeAlertsEnabled,
    );
  }
}
