import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/domain/user_entity.dart';
import '../../presentation/controllers/dashboard_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../domain/daily_log_entity.dart';
import '../../../goals/data/goals_repository.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 5) return AppStrings.greetingSubuh;
    if (hour < 12) return AppStrings.greetingMorning;
    if (hour < 15) return AppStrings.greetingAfternoon;
    if (hour < 19) return AppStrings.greetingEvening;
    return AppStrings.greetingNight;
  }

  String _getQuote() {
    final idx = DateTime.now().day % AppStrings.motivationalQuotes.length;
    return AppStrings.motivationalQuotes[idx];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final dashAsync = ref.watch(dashboardControllerProvider);
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GradientScaffold(
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(dashboardControllerProvider),
        color: AppColors.primaryGreenLight,
        backgroundColor: isDark ? AppColors.cardDark : Colors.white,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Top Safe Area ──
            SliverToBoxAdapter(
              child: SizedBox(height: context.statusBarHeight + 16),
            ),

            // ── Header ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getGreeting(),
                            style: TextStyle(
                              fontSize: 13,
                              color: onSurface.withOpacity(0.6),
                            ),
                          ),
                          Text(
                            user?.displayName.split(' ').first ?? 'Ikhwan',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.showSnackBar('Belum ada notifikasi baru 🔔'),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: onSurface.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: onSurface.withOpacity(0.12)),
                            ),
                            child: Icon(Icons.notifications_rounded, color: onSurface, size: 22),
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => context.go(AppRoutes.profile),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: onSurface.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: onSurface.withOpacity(0.2)),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                UserEntity.getAvatarPath(user?.avatarId ?? 1),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Icon(Icons.person, color: onSurface.withOpacity(0.2)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.1),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // ── Today's Status Card ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: dashAsync.when(
                  loading: () => const ShimmerBox(width: double.infinity, height: 160, borderRadius: 20),
                  error: (e, _) => const SizedBox.shrink(),
                  data: (state) => state.hasCompletedToday 
                      ? const SizedBox.shrink()
                      : _TodayCard(
                          isCompleted: state.hasCompletedToday,
                          todayAmount: state.todayLog?.amount,
                          onRecord: () => context.push(AppRoutes.recordSedekah),
                        ),
                ).animate(delay: 100.ms).fadeIn(duration: 600.ms).slideY(begin: 0.1),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // ── Streak + Level Row ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: dashAsync.when(
                  loading: () => const ShimmerBox(width: double.infinity, height: 100, borderRadius: 20),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (state) => Row(
                    children: [
                      Expanded(
                        child: GradientCard(
                          gradient: const LinearGradient(colors: [Color(0xFFFF6B00), Color(0xFFE65100)]),
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Text('🔥', style: TextStyle(fontSize: 32)).animate(onPlay: (c) => c.repeat()).scaleXY(begin: 1.0, end: 1.15, duration: 900.ms).then().scaleXY(begin: 1.15, end: 1.0, duration: 900.ms),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    FittedBox(
                                      child: Text(
                                        state.streak.currentStreak == 0 ? 'Hari ke-1' : '${state.streak.currentStreak} Hari',
                                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                    const Text('Streak', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GradientCard(
                          gradient: AppColors.goldGradient,
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Text('⭐', style: TextStyle(fontSize: 32)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Lv. ${user?.level ?? 1}', style: const TextStyle(color: Color(0xFF6A4000), fontSize: 22, fontWeight: FontWeight.w700)),
                                    Text(user?.levelTitle ?? 'Mubtadi', style: const TextStyle(color: Color(0xFF8B5A00), fontSize: 11), maxLines: 1),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ).animate(delay: 200.ms).fadeIn(duration: 600.ms),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // ── Weekly Heatmap ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: dashAsync.when(
                  loading: () => const ShimmerBox(width: double.infinity, height: 100, borderRadius: 20),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (state) => _MonthlyConsistency(recentLogs: state.recentLogs),
                ).animate(delay: 300.ms).fadeIn(duration: 600.ms),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // ── Motivation Quote ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: GlassCard(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: AppColors.secondaryOrangeMed.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                        child: const Text('💡', style: TextStyle(fontSize: 22)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _getQuote(),
                          style: TextStyle(color: onSurface.withOpacity(0.85), fontSize: 13, fontStyle: FontStyle.italic, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ).animate(delay: 400.ms).fadeIn(duration: 600.ms),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // ── Quick Actions ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Aksi Cepat', style: TextStyle(color: onSurface, fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _QuickAction(emoji: '🎯', label: 'Buat\nMisi', color: AppColors.secondaryOrangeMed, onTap: () => context.push(AppRoutes.createMission)),
                        const SizedBox(width: 10),
                        _QuickAction(emoji: '👥', label: 'Buat\nCircle', color: AppColors.gold, onTap: () => context.push(AppRoutes.createCircle)),
                        const SizedBox(width: 10),
                        _QuickAction(emoji: '⏰', label: 'Atur\nAlarm', color: const Color(0xFF7B61FF), onTap: () => context.push(AppRoutes.reminders)),
                      ],
                    ),
                  ],
                ).animate(delay: 500.ms).fadeIn(duration: 600.ms),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // ── Total Stats ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: GlassCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatItem(label: 'Total Sedekah', value: (user?.totalSedekah ?? 0).toShortRupiah, emoji: '💚'),
                      Container(height: 50, width: 1, color: onSurface.withOpacity(0.1)),
                      _StatItem(label: 'Terpanjang', value: '${user?.longestStreak ?? 0} Hari', emoji: '🏅'),
                      Container(height: 50, width: 1, color: onSurface.withOpacity(0.1)),
                      _StatItem(label: 'Total XP', value: '${user?.totalXp ?? 0} XP', emoji: '⚡'),
                    ],
                  ),
                ).animate(delay: 600.ms).fadeIn(duration: 600.ms),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: AppSizes.bottomNavHeight + AppSizes.xl + context.bottomInset)),
          ],
        ),
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  final bool isCompleted;
  final int? todayAmount;
  final VoidCallback onRecord;

  const _TodayCard({required this.isCompleted, this.todayAmount, required this.onRecord});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isCompleted 
            ? AppColors.primaryGradient 
            : (isDark 
                ? const LinearGradient(colors: [Color(0xFF1A3D1E), Color(0xFF152E17)])
                : LinearGradient(colors: [AppColors.primaryGreenLight.withOpacity(0.1), AppColors.primaryGreenLight.withOpacity(0.05)])),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isCompleted 
              ? AppColors.primaryGreenLight.withOpacity(0.0) 
              : onSurface.withOpacity(0.12),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: isCompleted ? Colors.white.withOpacity(0.2) : onSurface.withOpacity(0.1), 
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(child: Text(isCompleted ? '✅' : '🕌', style: const TextStyle(fontSize: 32))),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCompleted ? 'Alhamdulillah! 🎉' : 'Sedekah Subuh?',
                  style: TextStyle(
                    color: isCompleted ? Colors.white : onSurface, 
                    fontSize: 18, 
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isCompleted ? 'Kamu sudah catat ${todayAmount?.toRupiah ?? ''}' : 'Pintu berkah masih terbuka. Yuk catat sekarang!',
                  style: TextStyle(
                    color: isCompleted ? Colors.white.withOpacity(0.85) : onSurface.withOpacity(0.6), 
                    fontSize: 13,
                  ),
                ),
                if (!isCompleted) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: onRecord,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(color: AppColors.primaryGreenLight, borderRadius: BorderRadius.circular(20)),
                      child: const Text('Catat Sekarang →', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyConsistency extends ConsumerStatefulWidget {
  final List<DailyLogEntity> recentLogs;
  const _MonthlyConsistency({required this.recentLogs});

  @override
  ConsumerState<_MonthlyConsistency> createState() => _MonthlyConsistencyState();
}

class _MonthlyConsistencyState extends ConsumerState<_MonthlyConsistency> {
  String? selectedMissionId;

  @override
  Widget build(BuildContext context) {
    final missionsAsync = ref.watch(missionsStreamProvider);
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final paddingDays = firstDayOfMonth.weekday - 1;
    final totalCells = paddingDays + daysInMonth;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    final filteredLogs = selectedMissionId == null ? widget.recentLogs : widget.recentLogs.where((l) => l.missionId == selectedMissionId).toList();
    final amountMap = <String, int>{};
    for (final log in filteredLogs) {
      amountMap[log.date] = (amountMap[log.date] ?? 0) + log.amount;
    }

    final monthNames = ['', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    final monthName = monthNames[now.month];

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Konsistensi ($monthName)', style: TextStyle(color: onSurface, fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('Lacak keistiqomahan sedekahmu.', style: TextStyle(color: onSurface.withOpacity(0.6), fontSize: 11)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => context.push(AppRoutes.history),
                child: const Text('Lihat Semua →', style: TextStyle(color: AppColors.primaryGreenLight, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          missionsAsync.when(
            data: (missions) {
              if (missions.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Filter Misi:', style: TextStyle(color: onSurface.withOpacity(0.7), fontSize: 11)),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(label: 'Semua', isSelected: selectedMissionId == null, onTap: () => setState(() => selectedMissionId = null)),
                        ...missions.map((m) => _FilterChip(label: m.title, isSelected: selectedMissionId == m.missionId, onTap: () => setState(() => selectedMissionId = m.missionId))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, crossAxisSpacing: 6, mainAxisSpacing: 6),
            itemCount: totalCells,
            itemBuilder: (_, i) {
              if (i < paddingDays) return const SizedBox.shrink();
              final dayNum = i - paddingDays + 1;
              final dayDate = DateTime(now.year, now.month, dayNum);
              final key = '${dayDate.year}-${dayDate.month.toString().padLeft(2, '0')}-${dayDate.day.toString().padLeft(2, '0')}';
              final isDone = (amountMap[key] ?? 0) > 0;
              final isToday = dayDate.isToday;

              return Container(
                decoration: BoxDecoration(
                  color: isDone ? AppColors.primaryGreenLight : onSurface.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(6),
                  border: isToday ? Border.all(color: AppColors.secondaryOrangeMed, width: 2) : null,
                ),
                child: Center(child: Text('$dayNum', style: TextStyle(color: isDone ? Colors.white : onSurface.withOpacity(0.4), fontSize: 10, fontWeight: isDone ? FontWeight.w700 : FontWeight.w500))),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [_LegendItem(color: AppColors.primaryGreenLight, label: 'Sudah'), const SizedBox(width: 8), _LegendItem(color: onSurface.withOpacity(0.06), label: 'Belum')]),
              _AnimatedRecordButton(onTap: () => context.push(AppRoutes.recordSedekah)),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: isSelected ? AppColors.primaryGreenLight : onSurface.withOpacity(0.06), borderRadius: BorderRadius.circular(15)),
        child: Text(label, style: TextStyle(color: isSelected ? Colors.white : onSurface.withOpacity(0.5), fontSize: 10, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Row(children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(color: onSurface.withOpacity(0.5), fontSize: 10)),
    ]);
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final String emoji;
  const _StatItem({required this.label, required this.value, required this.emoji});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: onSurface, fontSize: 15, fontWeight: FontWeight.w700)),
        Text(label, style: TextStyle(color: onSurface.withOpacity(0.5), fontSize: 10)),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({required this.emoji, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withOpacity(0.3))),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(color: onSurface, fontSize: 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedRecordButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AnimatedRecordButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: AppColors.primaryGreen.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add_circle_outline, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            const Text('CATAT SEDEKAH', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
          ],
        ),
      ),
    ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds, color: Colors.white24);
  }
}
