import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/dashboard_repository.dart';
import '../../domain/daily_log_entity.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/errors/app_exception.dart';

// ═══════════════════════════════════════════════════
//  DASHBOARD STATE
// ═══════════════════════════════════════════════════
class DashboardState {
  final DailyLogEntity? todayLog;
  final StreakEntity streak;
  final List<DailyLogEntity> recentLogs;
  final bool isRecording;
  final String? error;

  const DashboardState({
    this.todayLog,
    this.streak = const StreakEntity(
      currentStreak: 0,
      longestStreak: 0,
      completedToday: false,
      completedDates: [],
    ),
    this.recentLogs = const [],
    this.isRecording = false,
    this.error,
  });

  bool get hasCompletedToday => todayLog != null;

  DashboardState copyWith({
    DailyLogEntity? todayLog,
    StreakEntity? streak,
    List<DailyLogEntity>? recentLogs,
    bool? isRecording,
    String? error,
    bool clearError = false,
  }) {
    return DashboardState(
      todayLog: todayLog ?? this.todayLog,
      streak: streak ?? this.streak,
      recentLogs: recentLogs ?? this.recentLogs,
      isRecording: isRecording ?? this.isRecording,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

// ═══════════════════════════════════════════════════
//  DASHBOARD CONTROLLER
// ═══════════════════════════════════════════════════
class DashboardController extends AsyncNotifier<DashboardState> {
  DashboardRepository get _repo => ref.read(dashboardRepositoryProvider);

  @override
  Future<DashboardState> build() async {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const DashboardState();

    // Load today's log and all logs for streak
    final results = await Future.wait([
      _repo.getTodayLog(user.uid),
      _repo.getAllLogs(user.uid),
    ]);

    final todayResult = results[0] as Result<DailyLogEntity?>;
    final allLogsResult = results[1] as Result<List<DailyLogEntity>>;

    final todayLog = todayResult.isSuccess ? todayResult.data : null;
    final allLogs = allLogsResult.isSuccess ? allLogsResult.data : <DailyLogEntity>[];
    final dates = allLogs.map((l) => l.date).toList();
    final streak = StreakEntity.calculate(dates);

    // Update streak in Firestore if changed
    if (streak.currentStreak != user.currentStreak || streak.longestStreak != user.longestStreak) {
      _repo.updateUserStreak(user.uid, streak);
    }

    return DashboardState(
      todayLog: todayLog,
      streak: streak,
      recentLogs: allLogs.take(30).toList(),
    );
  }

  // ── Record Sedekah ───────────────────────────────
  Future<void> recordSedekah({
    required int amount,
    String? circleId,
    String? missionId,
    String? note,
    String? photoUrl,
  }) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    state = AsyncData(state.value!.copyWith(isRecording: true, clearError: true));

    final result = await _repo.recordSedekah(
      userId: user.uid,
      amount: amount,
      circleId: circleId,
      missionId: missionId,
      note: note,
      photoUrl: photoUrl,
    );

    if (result.isSuccess) {
      // Optimistic state update
      final newLog = result.data;
      final completedDates = List<String>.from(state.value!.streak.completedDates);
      if (!completedDates.contains(newLog.date)) {
        completedDates.add(newLog.date);
      }
      final newStreak = StreakEntity.calculate(completedDates);
      
      final currentLogs = state.value!.recentLogs;
      final updatedLogs = [newLog, ...currentLogs].take(30).toList();

      state = AsyncData(state.value!.copyWith(
        todayLog: newLog,
        streak: newStreak,
        recentLogs: updatedLogs,
        isRecording: false,
      ));
    } else {
      state = AsyncData(
        state.value!.copyWith(
          isRecording: false,
          error: result.exception.message,
        ),
      );
    }
  }

  void clearError() {
    state = AsyncData(state.value!.copyWith(clearError: true));
  }
}

// ── Providers ─────────────────────────────────────────────────────
final dashboardControllerProvider =
    AsyncNotifierProvider<DashboardController, DashboardState>(
  DashboardController.new,
);

// Today's log stream
final todayLogStreamProvider = StreamProvider<DailyLogEntity?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();
  return ref.read(dashboardRepositoryProvider).watchTodayLog(user.uid);
});

// Monthly summary
final monthlySummaryProvider =
    FutureProvider.family<Map<String, int>, (int, int)>((ref, params) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return {};
  final result = await ref
      .read(dashboardRepositoryProvider)
      .getMonthlySummary(user.uid, params.$1, params.$2);
  return result.isSuccess ? result.data : {};
});
