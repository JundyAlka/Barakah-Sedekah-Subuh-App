import 'package:cloud_firestore/cloud_firestore.dart';

// ═══════════════════════════════════════════════════
//  DAILY LOG ENTITY — Each sedekah record
// ═══════════════════════════════════════════════════
class DailyLogEntity {
  final String logId;
  final String userId;
  final String? circleId;
  final String? missionId;
  final int amount;
  final String date; // YYYY-MM-DD
  final String? note;
  final String? photoUrl;
  final DateTime createdAt;

  const DailyLogEntity({
    required this.logId,
    required this.userId,
    this.circleId,
    this.missionId,
    required this.amount,
    required this.date,
    this.note,
    this.photoUrl,
    required this.createdAt,
  });

  factory DailyLogEntity.fromFirestore(Map<String, dynamic> data) {
    return DailyLogEntity(
      logId: data['logId'] as String,
      userId: data['userId'] as String,
      circleId: data['circleId'] as String?,
      missionId: data['missionId'] as String?,
      amount: data['amount'] as int? ?? 0,
      date: data['date'] as String,
      note: data['note'] as String?,
      photoUrl: data['photoUrl'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'logId': logId,
        'userId': userId,
        'circleId': circleId,
        'missionId': missionId,
        'amount': amount,
        'date': date,
        'note': note,
        'photoUrl': photoUrl,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}

// ═══════════════════════════════════════════════════
//  STREAK ENTITY — Streak calculation result
// ═══════════════════════════════════════════════════
class StreakEntity {
  final int currentStreak;
  final int longestStreak;
  final bool completedToday;
  final List<String> completedDates; // YYYY-MM-DD list

  const StreakEntity({
    required this.currentStreak,
    required this.longestStreak,
    required this.completedToday,
    required this.completedDates,
  });

  /// Calculate streak from a list of log dates
  static StreakEntity calculate(List<String> allDates) {
    if (allDates.isEmpty) {
      return const StreakEntity(
        currentStreak: 0,
        longestStreak: 0,
        completedToday: false,
        completedDates: [],
      );
    }

    final sortedDates = Set<String>.from(allDates).toList()..sort();
    final todayStr = _todayStr();
    final bool doneToday = sortedDates.contains(todayStr);

    // Calculate current streak from today backward
    int current = 0;
    DateTime check = doneToday ? DateTime.now() : DateTime.now().subtract(const Duration(days: 1));
    while (true) {
      final key = '${check.year.toString().padLeft(4, '0')}-'
          '${check.month.toString().padLeft(2, '0')}-'
          '${check.day.toString().padLeft(2, '0')}';
      if (!sortedDates.contains(key)) break;
      current++;
      check = check.subtract(const Duration(days: 1));
    }

    // Calculate longest streak
    int longest = 0;
    int temp = 1;
    for (int i = 1; i < sortedDates.length; i++) {
      final prev = DateTime.parse(sortedDates[i - 1]);
      final curr = DateTime.parse(sortedDates[i]);
      if (curr.difference(prev).inDays == 1) {
        temp++;
        if (temp > longest) longest = temp;
      } else {
        temp = 1;
      }
    }
    if (longest == 0 && sortedDates.isNotEmpty) longest = 1;

    return StreakEntity(
      currentStreak: current,
      longestStreak: longest,
      completedToday: doneToday,
      completedDates: sortedDates,
    );
  }

  static String _todayStr() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }
}
