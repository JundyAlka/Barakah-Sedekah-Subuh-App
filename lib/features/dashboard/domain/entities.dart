import 'package:cloud_firestore/cloud_firestore.dart';

// ═══════════════════════════════════════════════════
//  MISSION ENTITY — Goal / Tujuan Sedekah
// ═══════════════════════════════════════════════════
enum MissionCategory { masjid, yatim, quran, dakwah, custom }

extension MissionCategoryX on MissionCategory {
  String get label => switch (this) {
        MissionCategory.masjid => 'Masjid 🕌',
        MissionCategory.yatim => 'Anak Yatim 🤲',
        MissionCategory.quran => 'Al-Qur\'an 📖',
        MissionCategory.dakwah => 'Dakwah 📢',
        MissionCategory.custom => 'Lainnya ✨',
      };

  String get emoji => switch (this) {
        MissionCategory.masjid => '🕌',
        MissionCategory.yatim => '🤲',
        MissionCategory.quran => '📖',
        MissionCategory.dakwah => '📢',
        MissionCategory.custom => '✨',
      };
}

class MissionEntity {
  final String missionId;
  final String userId;
  final String? circleId;
  final String title;
  final MissionCategory category;
  final int targetAmount;
  final int currentAmount;
  final String motivation;
  final DateTime? deadline;
  final bool isCompleted;
  final DateTime createdAt;

  const MissionEntity({
    required this.missionId,
    required this.userId,
    this.circleId,
    required this.title,
    this.category = MissionCategory.custom,
    required this.targetAmount,
    this.currentAmount = 0,
    this.motivation = '',
    this.deadline,
    this.isCompleted = false,
    required this.createdAt,
  });

  double get progress =>
      targetAmount == 0 ? 0 : (currentAmount / targetAmount).clamp(0.0, 1.0);

  int get remaining => (targetAmount - currentAmount).clamp(0, targetAmount);

  bool get isOverdue =>
      deadline != null && !isCompleted && DateTime.now().isAfter(deadline!);

  factory MissionEntity.fromFirestore(Map<String, dynamic> data) {
    return MissionEntity(
      missionId: data['missionId'] as String,
      userId: data['userId'] as String,
      circleId: data['circleId'] as String?,
      title: data['title'] as String? ?? 'Misi Tanpa Judul',
      category: MissionCategory.values.firstWhere(
        (c) => c.name == data['category'],
        orElse: () => MissionCategory.custom,
      ),
      targetAmount: data['targetAmount'] as int? ?? 0,
      currentAmount: data['currentAmount'] as int? ?? 0,
      motivation: data['motivation'] as String? ?? '',
      deadline: (data['deadline'] as Timestamp?)?.toDate(),
      isCompleted: data['isCompleted'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'missionId': missionId,
        'userId': userId,
        'circleId': circleId,
        'title': title,
        'category': category.name,
        'targetAmount': targetAmount,
        'currentAmount': currentAmount,
        'motivation': motivation,
        'deadline': deadline != null ? Timestamp.fromDate(deadline!) : null,
        'isCompleted': isCompleted,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  MissionEntity copyWith({
    int? currentAmount,
    bool? isCompleted,
    String? title,
    String? motivation,
    int? targetAmount,
    DateTime? deadline,
  }) {
    return MissionEntity(
      missionId: missionId,
      userId: userId,
      circleId: circleId,
      title: title ?? this.title,
      category: category,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      motivation: motivation ?? this.motivation,
      deadline: deadline ?? this.deadline,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
    );
  }
}

// ═══════════════════════════════════════════════════
//  CIRCLE ENTITY — Collaborative Group
// ═══════════════════════════════════════════════════
class CircleEntity {
  final String circleId;
  final String name;
  final String? description;
  final String creatorId;
  final List<String> memberIds;
  final String inviteCode;
  final int dailyTarget;
  final int totalCollected;
  final int maxMembers;
  final bool isActive;
  final DateTime createdAt;

  const CircleEntity({
    required this.circleId,
    required this.name,
    this.description,
    required this.creatorId,
    required this.memberIds,
    required this.inviteCode,
    this.dailyTarget = 2000,
    this.totalCollected = 0,
    this.maxMembers = 10,
    this.isActive = true,
    required this.createdAt,
  });

  int get memberCount => memberIds.length;
  bool get isFull => memberCount >= maxMembers;

  factory CircleEntity.fromFirestore(Map<String, dynamic> data) {
    return CircleEntity(
      circleId: data['circleId'] as String,
      name: data['name'] as String? ?? 'Circle',
      description: data['description'] as String?,
      creatorId: data['creatorId'] as String,
      memberIds: List<String>.from(data['memberIds'] ?? []),
      inviteCode: data['inviteCode'] as String? ?? '------',
      dailyTarget: data['dailyTarget'] as int? ?? 2000,
      totalCollected: data['totalCollected'] as int? ?? 0,
      maxMembers: data['maxMembers'] as int? ?? 10,
      isActive: data['isActive'] as bool? ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'circleId': circleId,
        'name': name,
        'description': description,
        'creatorId': creatorId,
        'memberIds': memberIds,
        'inviteCode': inviteCode,
        'dailyTarget': dailyTarget,
        'totalCollected': totalCollected,
        'maxMembers': maxMembers,
        'isActive': isActive,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}

// ═══════════════════════════════════════════════════
//  REMINDER ENTITY
// ═══════════════════════════════════════════════════
class ReminderEntity {
  final String reminderId;
  final String userId;
  final int hour;
  final int minute;
  final bool isActive;
  final List<int> days; // 1=Mon..7=Sun, empty=every day
  final String label;
  final String soundType; // gentle | normal | urgent

  const ReminderEntity({
    required this.reminderId,
    required this.userId,
    required this.hour,
    required this.minute,
    this.isActive = true,
    this.days = const [],
    this.label = 'Pengingat Sedekah Subuh',
    this.soundType = 'normal',
  });

  String get timeLabel {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

// ═══════════════════════════════════════════════════
//  ACHIEVEMENT / BADGE ENTITY
// ═══════════════════════════════════════════════════
class BadgeEntity {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final int xpReward;
  final bool isEarned;
  final DateTime? earnedAt;

  const BadgeEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    this.xpReward = 50,
    this.isEarned = false,
    this.earnedAt,
  });

  static List<BadgeEntity> get allBadges => [
        const BadgeEntity(id: 'first_sedekah', title: 'Langkah Pertama', description: 'Catat sedekah pertamamu!', emoji: '🌱', xpReward: 50),
        const BadgeEntity(id: 'streak_3', title: 'Awal Ibadah', description: '3 hari berturut-turut!', emoji: '✨', xpReward: 50),
        const BadgeEntity(id: 'streak_7', title: 'Seminggu Penuh', description: '7 hari berturut-turut!', emoji: '🔥', xpReward: 100),
        const BadgeEntity(id: 'streak_30', title: 'Sang Pejuang', description: '30 hari berturut-turut!', emoji: '⚔️', xpReward: 300),
        const BadgeEntity(id: 'streak_100', title: 'Mahkota Istiqomah', description: '100 hari berturut-turut!', emoji: '👑', xpReward: 1000),
        const BadgeEntity(id: 'first_circle', title: 'Berjuang Bersama', description: 'Gabung circle pertamamu!', emoji: '🤝', xpReward: 75),
        const BadgeEntity(id: 'first_mission', title: 'Punya Tujuan', description: 'Buat misi pertamamu!', emoji: '🎯', xpReward: 75),
        const BadgeEntity(id: 'mission_complete', title: 'Misi Selesai!', description: 'Selesaikan misi pertamamu!', emoji: '🏆', xpReward: 200),
        const BadgeEntity(id: 'total_10k', title: 'Sepuluh Ribu', description: 'Total sedekah Rp 10.000!', emoji: '🪙', xpReward: 50),
        const BadgeEntity(id: 'total_100k', title: 'Seratus Ribu', description: 'Total sedekah Rp 100.000!', emoji: '💚', xpReward: 150),
        const BadgeEntity(id: 'total_1m', title: 'Jutawan Pahala', description: 'Total sedekah Rp 1.000.000!', emoji: '💎', xpReward: 500),
        const BadgeEntity(id: 'early_bird', title: 'Si Pagi Buta', description: 'Catat sebelum jam 6 pagi!', emoji: '🌤️', xpReward: 100),
        const BadgeEntity(id: 'first_note', title: 'Banyak Berharap', description: 'Catat sedekah dengan doa di catatan!', emoji: '📝', xpReward: 50),
        const BadgeEntity(id: 'level_5', title: 'Cahaya Iman', description: 'Capai level 5!', emoji: '🌟', xpReward: 100),
        const BadgeEntity(id: 'level_10', title: 'Teladan', description: 'Capai level 10!', emoji: '💫', xpReward: 200),
        const BadgeEntity(id: 'spirit_boost', title: 'Penyemangat', description: 'Kirim 10 spirit boost!', emoji: '💪', xpReward: 100),
        const BadgeEntity(id: 'circle_creator', title: 'Pendiri Circle', description: 'Buat circle pertamamu!', emoji: '⭐', xpReward: 100),
      ];
}

// ═══════════════════════════════════════════════════
//  INTERACTION ENTITY — Spirit Boost / Nudge
// ═══════════════════════════════════════════════════
enum InteractionType { spiritBoost, nudge, congratulation }

class InteractionEntity {
  final String interactionId;
  final String fromUserId;
  final String fromUserName;
  final String toUserId;
  final String circleId;
  final InteractionType type;
  final String? message;
  final String? sticker; // emoji sticker
  final bool isRead;
  final DateTime createdAt;

  const InteractionEntity({
    required this.interactionId,
    required this.fromUserId,
    required this.fromUserName,
    required this.toUserId,
    required this.circleId,
    required this.type,
    this.message,
    this.sticker,
    this.isRead = false,
    required this.createdAt,
  });

  factory InteractionEntity.fromFirestore(Map<String, dynamic> data) {
    return InteractionEntity(
      interactionId: data['interactionId'] as String,
      fromUserId: data['fromUserId'] as String,
      fromUserName: data['fromUserName'] as String? ?? 'Teman',
      toUserId: data['toUserId'] as String,
      circleId: data['circleId'] as String,
      type: InteractionType.values.firstWhere(
        (t) => t.name == data['type'],
        orElse: () => InteractionType.spiritBoost,
      ),
      message: data['message'] as String?,
      sticker: data['sticker'] as String?,
      isRead: data['isRead'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'interactionId': interactionId,
        'fromUserId': fromUserId,
        'fromUserName': fromUserName,
        'toUserId': toUserId,
        'circleId': circleId,
        'type': type.name,
        'message': message,
        'sticker': sticker,
        'isRead': isRead,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
