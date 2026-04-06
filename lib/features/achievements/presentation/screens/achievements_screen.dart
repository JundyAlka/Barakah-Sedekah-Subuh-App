import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../dashboard/data/dashboard_repository.dart';
import '../../../dashboard/domain/entities.dart';
import '../../../auth/domain/user_entity.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final dashState = ref.watch(dashboardControllerProvider).value;
    
    final earnedBadgeIds = Set<String>.from(user?.badges ?? []);
    final allBadges = BadgeEntity.allBadges;
    final earned = allBadges.where((b) => earnedBadgeIds.contains(b.id)).toList();
    final notEarned = allBadges.where((b) => !earnedBadgeIds.contains(b.id)).toList();

    final xp = user?.totalXp ?? 0;
    final level = user?.level ?? 1;
    final xpForNext = level * 100;
    final progress = (xp % xpForNext) / xpForNext;

    final hasTodaySedekah = dashState?.todayLog != null;
    final hasTodayNote = hasTodaySedekah && dashState?.todayLog?.note != null && dashState!.todayLog!.note!.isNotEmpty;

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
                    Text('🏆 Pencapaian',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 24, fontWeight: FontWeight.w700)),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.refresh_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                          onPressed: () async {
                            final user = ref.read(currentUserProvider);
                            if (user != null) {
                              context.showSnackBar('Memeriksa pencapaian...');
                              await ref.read(dashboardRepositoryProvider).checkAndAwardBadges(user.uid);
                              if (context.mounted) context.showSnackBar('Sinkronisasi selesai! 🎉');
                            }
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.info_outline_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                          onPressed: () => _showLevelGuide(context),
                        ),
                      ],
                    ),
                  ],
                ).animate().fadeIn(duration: 400.ms),
              ),
            ),

            // Level Progress Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: GradientCard(
                  gradient: AppColors.goldGradient,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text('⭐', style: TextStyle(fontSize: 40, shadows: [
                            Shadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))
                          ])),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Level $level — ${user?.levelTitle ?? 'Mubtadi'}',
                                    style: const TextStyle(color: Color(0xFF5D4037), fontSize: 18, fontWeight: FontWeight.w800)),
                                Text('$xp / $xpForNext XP menuju level ${level + 1}',
                                    style: TextStyle(color: const Color(0xFF5D4037).withOpacity(0.7), fontSize: 12, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.black.withOpacity(0.1),
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF5D4037)),
                          minHeight: 12,
                        ),
                      ),
                    ],
                  ),
                ).animate(delay: 100.ms).fadeIn(duration: 600.ms).slideY(begin: -0.1),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Daily Challenge
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryOrangeMed.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text('⚡', style: TextStyle(fontSize: 18)),
                          ),
                          const SizedBox(width: 10),
                          Text('Tantangan Hari Ini',
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 15, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _ChallengeItem(
                        title: 'Catat sedekah hari ini',
                        xp: '+20 XP',
                        isCompleted: hasTodaySedekah,
                      ),
                      _ChallengeItem(
                        title: 'Tulis catatan pada sedekahmu',
                        xp: '+10 XP',
                        isCompleted: hasTodayNote,
                      ),
                      _ChallengeItem(
                        title: 'Kirim spirit boost ke teman',
                        xp: '+15 XP',
                        isCompleted: false,
                      ),
                    ],
                  ),
                ).animate(delay: 200.ms).fadeIn(duration: 500.ms),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Badges Earned
            if (earned.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg, vertical: 4),
                  child: Text('Lencana Didapat (${earned.length})',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 13, fontWeight: FontWeight.w600)),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.85,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _BadgeTile(badge: earned[i], isEarned: true, index: i),
                    childCount: earned.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
            ],

            // Badges Locked
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg, vertical: 4),
                child: Text('Lencana Terkunci (${notEarned.length})',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4), fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.85,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _BadgeTile(badge: notEarned[i], isEarned: false, index: i),
                  childCount: notEarned.length,
                ),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: AppSizes.bottomNavHeight + AppSizes.xl)),
          ],
        ),
      ),
    );
  }

  void _showLevelGuide(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceDark2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Panduan Level',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: UserEntity.levelGuide.entries.map((e) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text('${e.key}',
                            style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.value,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                          Text('Mulai dari level ${e.key}',
                              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
            child: const Text('Paham', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final BadgeEntity badge;
  final bool isEarned;
  final int index;
  const _BadgeTile({required this.badge, required this.isEarned, required this.index});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: AppColors.cardDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(badge.emoji, style: const TextStyle(fontSize: 56)),
              const SizedBox(height: 10),
              Text(badge.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(badge.description, textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
              const SizedBox(height: 10),
              Text('+${badge.xpReward} XP',
                  style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
      child: AnimatedContainer(
        duration: 200.ms,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isEarned ? AppColors.gold.withOpacity(0.15) : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isEarned ? AppColors.gold : Colors.white.withOpacity(0.1),
            width: isEarned ? 2 : 1,
          ),
          boxShadow: isEarned ? [
            BoxShadow(color: AppColors.gold.withOpacity(0.2), blurRadius: 10, spreadRadius: -2)
          ] : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(isEarned ? badge.emoji : '🔒',
                style: TextStyle(fontSize: 34, color: isEarned ? null : Colors.white.withOpacity(0.15))),
            const SizedBox(height: 8),
            Text(badge.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: isEarned ? Colors.white : Colors.white.withOpacity(0.4),
                    fontSize: 11,
                    fontWeight: isEarned ? FontWeight.w700 : FontWeight.w500)),
          ],
        ),
      ).animate(delay: Duration(milliseconds: index * 40)).fadeIn(duration: 400.ms).scaleXY(begin: 0.8),
    );
  }
}

class _ChallengeItem extends StatelessWidget {
  final String title;
  final String xp;
  final bool isCompleted;
  const _ChallengeItem({required this.title, required this.xp, required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            color: isCompleted ? AppColors.primaryGreenLight : Colors.white.withOpacity(0.25),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(title,
                style: TextStyle(
                    color: isCompleted ? Colors.white.withOpacity(0.5) : Colors.white,
                    fontSize: 13,
                    decoration: isCompleted ? TextDecoration.lineThrough : null)),
          ),
          Text(xp, style: const TextStyle(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
