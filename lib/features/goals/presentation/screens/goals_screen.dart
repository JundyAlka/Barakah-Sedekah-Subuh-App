import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/goals_repository.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/animated_button.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../dashboard/domain/entities.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missionsAsync = ref.watch(missionsStreamProvider);

    return GradientScaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('🎯 Misi Saya',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 24,
                            fontWeight: FontWeight.w700)),
                    AnimatedButton(
                      onTap: () => context.push(AppRoutes.createMission),
                      width: 44,
                      height: 44,
                      borderRadius: 12,
                      child: const Icon(Icons.add_rounded,
                          color: Colors.white, size: 22),
                    ),
                  ],
                ).animate().fadeIn(duration: 400.ms),
              ),
            ),

            // Summary Stats
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: missionsAsync.when(
                  loading: () => const ShimmerBox(width: double.infinity, height: 80, borderRadius: 16),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (missions) {
                    final total = missions.length;
                    final completed = missions.where((m) => m.isCompleted).length;
                    final totalCollected = missions.fold(0, (s, m) => s + m.currentAmount);
                    return GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _MiniStat(label: 'Total Misi', value: '$total', emoji: '🎯'),
                          Container(width: 1, height: 40, color: Colors.white12),
                          _MiniStat(label: 'Selesai', value: '$completed', emoji: '✅'),
                          Container(width: 1, height: 40, color: Colors.white12),
                          _MiniStat(label: 'Terkumpul', value: totalCollected.toShortRupiah, emoji: '💚'),
                        ],
                      ),
                    );
                  },
                ).animate(delay: 100.ms).fadeIn(duration: 500.ms),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Missions List
            missionsAsync.when(
              loading: () => SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg, vertical: 6),
                    child: ShimmerBox(width: double.infinity, height: 130, borderRadius: 20),
                  ),
                  childCount: 3,
                ),
              ),
              error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
              data: (missions) {
                if (missions.isEmpty) {
                  return SliverToBoxAdapter(
                    child: EmptyState(
                      title: 'Belum ada misi',
                      subtitle: 'Buat misi pertamamu dan jadikan sedekahmu lebih bermakna!',
                      icon: Icons.flag_rounded,
                      onAction: () => context.push(AppRoutes.createMission),
                      actionLabel: 'Buat Misi Pertama',
                    ),
                  );
                }
                // Active first, completed last
                final sorted = [...missions]..sort((a, b) {
                    if (a.isCompleted == b.isCompleted) return 0;
                    return a.isCompleted ? 1 : -1;
                  });
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _MissionCard(mission: sorted[i], index: i),
                      ),
                      childCount: sorted.length,
                    ),
                  ),
                );
              },
            ),

            SliverToBoxAdapter(
              child: SizedBox(height: AppSizes.bottomNavHeight + AppSizes.xl),
            ),
          ],
        ),
      ),
    );
  }
}

class _MissionCard extends ConsumerWidget {
  final MissionEntity mission;
  final int index;
  const _MissionCard({required this.mission, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = mission.progress;
    final isCompleted = mission.isCompleted;
    final isOverdue = mission.isOverdue;

    return GradientCard(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isCompleted
            ? [const Color(0xFF1A5E1A), const Color(0xFF0D3B0D)]
            : isOverdue
                ? [const Color(0xFF5E1A1A), const Color(0xFF3B0D0D)]
                : [AppColors.cardDark, AppColors.surfaceDark2],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Category emoji
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(mission.category.emoji,
                    style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mission.title,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Text(mission.category.label,
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.5), fontSize: 12)),
                  ],
                ),
              ),
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? AppColors.primaryGreenLight.withOpacity(0.2)
                      : isOverdue
                          ? AppColors.error.withOpacity(0.2)
                          : Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isCompleted ? '✅ Selesai' : isOverdue ? '⚠️ Terlambat' : '🏃 Jalan',
                  style: TextStyle(
                    color: isCompleted
                        ? AppColors.primaryGreenLight
                        : isOverdue
                            ? AppColors.error
                            : Colors.white.withOpacity(0.6),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Motivation quote
          if (mission.motivation.isNotEmpty)
            Text(
              '"${mission.motivation}"',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                  fontStyle: FontStyle.italic),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

          const SizedBox(height: 10),

          // Progress Bar
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(mission.currentAmount.toShortRupiah,
                      style: const TextStyle(
                          color: AppColors.primaryGreenLight,
                          fontWeight: FontWeight.w700)),
                  Text('dari ${mission.targetAmount.toShortRupiah}',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.5), fontSize: 12)),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.white.withOpacity(0.08),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isCompleted ? AppColors.primaryGreenLight : AppColors.secondaryOrangeMed,
                  ),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: Text('${(progress * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.4), fontSize: 11)),
              ),
            ],
          ),

          if (mission.deadline != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded,
                    size: 12, color: Colors.white.withOpacity(0.4)),
                const SizedBox(width: 4),
                Text('Batas: ${mission.deadline!.displayDate}',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.4), fontSize: 11)),
              ],
            ),
          ],
        ],
      ),
    ).animate(delay: Duration(milliseconds: index * 80)).fadeIn(duration: 500.ms).slideY(begin: 0.1);
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final String emoji;
  const _MiniStat({required this.label, required this.value, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 10)),
      ],
    );
  }
}
