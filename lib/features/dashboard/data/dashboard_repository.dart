import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../domain/daily_log_entity.dart';
import '../domain/entities.dart';
import '../../../core/errors/app_exception.dart';

// ═══════════════════════════════════════════════════
//  DASHBOARD REPOSITORY — Tracker + Streak + Stats
// ═══════════════════════════════════════════════════
class DashboardRepository {
  final FirebaseFirestore _db;
  const DashboardRepository(this._db);

  // ── Record Sedekah ───────────────────────────────
  Future<Result<DailyLogEntity>> recordSedekah({
    required String userId,
    required int amount,
    String? circleId,
    String? missionId,
    String? note,
    String? photoUrl,
  }) async {
    try {
      final now = DateTime.now();
      final dateKey = '${now.year.toString().padLeft(4, '0')}-'
          '${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')}';

      final logId = const Uuid().v4();
      final log = DailyLogEntity(
        logId: logId,
        userId: userId,
        circleId: circleId,
        missionId: missionId,
        amount: amount,
        date: dateKey,
        note: note,
        photoUrl: photoUrl,
        createdAt: now,
      );

      final batch = _db.batch();

      // 1. Save log
      batch.set(_db.collection('daily_logs').doc(logId), log.toFirestore());

      // 2. Update user totals
      batch.update(_db.collection('users').doc(userId), {
        'totalSedekah': FieldValue.increment(amount),
        'lastActiveAt': Timestamp.fromDate(now),
      });

      // 3. Update circle if applicable
      if (circleId != null) {
        batch.update(_db.collection('circles').doc(circleId), {
          'totalCollected': FieldValue.increment(amount),
        });
      }

      // 4. Update missions
      if (missionId != null) {
        // Update specific mission
        final mDoc = await _db.collection('missions').doc(missionId).get();
        if (mDoc.exists) {
          final mData = mDoc.data()!;
          final newAmt = (mData['currentAmount'] as int? ?? 0) + amount;
          final target = mData['targetAmount'] as int? ?? 0;
          batch.update(_db.collection('missions').doc(missionId), {
            'currentAmount': newAmt,
            'isCompleted': newAmt >= target,
          });
        }
      } else {
        // "Global" mode: update ALL active missions
        final activeMissions = await _db
            .collection('missions')
            .where('userId', isEqualTo: userId)
            .where('isCompleted', isEqualTo: false)
            .get();

        for (final mDoc in activeMissions.docs) {
          final mData = mDoc.data();
          final newAmt = (mData['currentAmount'] as int? ?? 0) + amount;
          final target = mData['targetAmount'] as int? ?? 0;
          batch.update(mDoc.reference, {
            'currentAmount': newAmt,
            'isCompleted': newAmt >= target,
          });
        }
      }

      await batch.commit();

      // 5. XP Reward: Base 20 XP + Streak Bonus
      // Fetch streak to calculate bonus
      final logsRes = await getAllLogs(userId);
      if (logsRes.isSuccess) {
        final streak = StreakEntity.calculate(logsRes.data.map((l) => l.date).toList());
        final xpBonus = (streak.currentStreak * 2).clamp(0, 50);
        await addXp(userId, 20 + xpBonus);
      }

      // 6. Check and award badges
      await checkAndAwardBadges(userId);

      return Success(log);
    } on FirebaseException catch (e) {
      return Failure(FirestoreException(e.message ?? 'Error', code: e.code));
    }
  }

  // ── Badge & XP Logic ──────────────────────────────
  Future<void> checkAndAwardBadges(String userId) async {
    try {
      final userDoc = await _db.collection('users').doc(userId).get();
      if (!userDoc.exists) return;
      final userData = userDoc.data()!;
      final currentBadges = Set<String>.from(userData['badges'] ?? []);
      final currentLevel = userData['level'] as int? ?? 1;

      // Get recent logs for criteria check (last 100 is enough for most streaks)
      final logsRes = await getAllLogs(userId);
      if (logsRes.isFailure) return;
      final logs = logsRes.data;
      final dates = logs.map((l) => l.date).toList();
      final streak = StreakEntity.calculate(dates);
      final totalAmount = userData['totalSedekah'] as int? ?? 0;

      final newBadges = <String>[];
      int xpGained = 0;

      void addIf(String id, bool condition, int xp) {
        if (condition && !currentBadges.contains(id)) {
          newBadges.add(id);
          xpGained += xp;
        }
      }

      // Check Criteria
      addIf('first_sedekah', logs.isNotEmpty, 50);
      addIf('streak_3', streak.currentStreak >= 3, 50);
      addIf('streak_7', streak.currentStreak >= 7, 100);
      addIf('streak_30', streak.currentStreak >= 30, 300);
      addIf('streak_100', streak.currentStreak >= 100, 1000);
      addIf('total_10k', totalAmount >= 10000, 50);
      addIf('total_100k', totalAmount >= 100000, 150);
      addIf('total_1m', totalAmount >= 1000000, 500);
      addIf('early_bird', logs.any((l) => l.createdAt.hour < 6), 100);
      addIf('first_note', logs.any((l) => l.note != null && l.note!.isNotEmpty), 50);
      addIf('level_5', currentLevel >= 5, 100);
      addIf('level_10', currentLevel >= 10, 200);

      // Selesaikan misi check
      final completedMissions = await _db.collection('missions')
          .where('userId', isEqualTo: userId)
          .where('isCompleted', isEqualTo: true)
          .get();
      addIf('mission_complete', completedMissions.docs.isNotEmpty, 200);

      if (newBadges.isNotEmpty) {
        await _db.collection('users').doc(userId).update({
          'badges': FieldValue.arrayUnion(newBadges),
          'totalXp': FieldValue.increment(xpGained),
        });
        await _updateLevel(userId);
      }
    } catch (e) {
      print('DEBUG: checkAndAwardBadges Error: $e');
    }
  }

  Future<void> _updateLevel(String userId) async {
    final userRef = _db.collection('users').doc(userId);
    final doc = await userRef.get();
    if (!doc.exists) return;
    final totalXp = doc.data()!['totalXp'] as int? ?? 0;
    // Simple level formula: Level 1 = 0-99, Lv 2 = 100-199, etc.
    final newLevel = (totalXp / 100).floor() + 1;
    await userRef.update({'level': newLevel.clamp(1, 100)});
  }

  // ── Get Today's Log ──────────────────────────────
  Future<Result<DailyLogEntity?>> getTodayLog(String userId) async {
    try {
      final now = DateTime.now();
      final dateKey = '${now.year.toString().padLeft(4,'0')}-'
          '${now.month.toString().padLeft(2,'0')}-'
          '${now.day.toString().padLeft(2,'0')}';

      final query = await _db
          .collection('daily_logs')
          .where('userId', isEqualTo: userId)
          .where('date', isEqualTo: dateKey)
          .limit(1)
          .get();

      if (query.docs.isEmpty) return const Success(null);
      return Success(DailyLogEntity.fromFirestore(query.docs.first.data()));
    } on FirebaseException catch (e) {
      return Failure(FirestoreException(e.message ?? 'Error', code: e.code));
    }
  }

  // ── Watch Today's Log (real-time) ────────────────
  Stream<DailyLogEntity?> watchTodayLog(String userId) {
    final now = DateTime.now();
    final dateKey = '${now.year.toString().padLeft(4,'0')}-'
        '${now.month.toString().padLeft(2,'0')}-'
        '${now.day.toString().padLeft(2,'0')}';

    return _db
        .collection('daily_logs')
        .where('userId', isEqualTo: userId)
        .where('date', isEqualTo: dateKey)
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      return DailyLogEntity.fromFirestore(snap.docs.first.data());
    });
  }

  // ── Get All Logs (for streak calculation) ────────
  Future<Result<List<DailyLogEntity>>> getAllLogs(String userId) async {
    try {
      final query = await _db
          .collection('daily_logs')
          .where('userId', isEqualTo: userId)
          .get();

      final logs = query.docs
          .map((d) => DailyLogEntity.fromFirestore(d.data()))
          .toList();
      
      // Sort in memory to avoid needing a composite index
      logs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return Success(logs);
    } on FirebaseException catch (e) {
      return Failure(FirestoreException(e.message ?? 'Error', code: e.code));
    }
  }

  // ── Watch Recent Logs ────────────────────────────
  Stream<List<DailyLogEntity>> watchRecentLogs(String userId, {int limit = 30}) {
    return _db
        .collection('daily_logs')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => DailyLogEntity.fromFirestore(d.data()))
            .toList());
  }

  // ── Get Monthly Stats ────────────────────────────
  Future<Result<Map<String, int>>> getMonthlySummary(
      String userId, int year, int month) async {
    try {
      final startDate =
          '${year.toString().padLeft(4,'0')}-${month.toString().padLeft(2,'0')}-01';
      final endMonth = month == 12 ? 1 : month + 1;
      final endYear = month == 12 ? year + 1 : year;
      final endDate =
          '${endYear.toString().padLeft(4,'0')}-${endMonth.toString().padLeft(2,'0')}-01';

      final query = await _db
          .collection('daily_logs')
          .where('userId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: startDate)
          .where('date', isLessThan: endDate)
          .get();

      final summary = <String, int>{};
      for (final doc in query.docs) {
        final data = doc.data();
        final date = data['date'] as String;
        summary[date] = (summary[date] ?? 0) + (data['amount'] as int? ?? 0);
      }
      return Success(summary);
    } on FirebaseException catch (e) {
      return Failure(FirestoreException(e.message ?? 'Error', code: e.code));
    }
  }

  // ── Update Streak on User ────────────────────────
  Future<void> updateUserStreak(String userId, StreakEntity streak) async {
    await _db.collection('users').doc(userId).update({
      'currentStreak': streak.currentStreak,
      'longestStreak': streak.longestStreak,
    });
  }

  // ── Add XP to User ───────────────────────────────
  Future<void> addXp(String userId, int xp) async {
    final userRef = _db.collection('users').doc(userId);
    final doc = await userRef.get();
    if (!doc.exists) return;

    final currentXp = (doc.data()!['totalXp'] as int? ?? 0) + xp;
    final newLevel = (currentXp / 100).floor() + 1;

    await userRef.update({
      'totalXp': currentXp,
      'level': newLevel.clamp(1, 100),
    });
  }
}

// ── Provider ─────────────────────────────────────────────────────
final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepository(FirebaseFirestore.instance),
);
