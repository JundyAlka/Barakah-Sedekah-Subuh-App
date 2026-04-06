import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/domain/user_entity.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shared_widgets.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();

    // No more network call
    final avatarPath = UserEntity.getAvatarPath(user.avatarId);
    final xpForNext = user.level * 100;
    final levelProgress = (user.totalXp % xpForNext) / xpForNext;

    final onSurface = Theme.of(context).colorScheme.onSurface;

    return GradientScaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('👤 Profil',
                        style: TextStyle(color: onSurface, fontSize: 24, fontWeight: FontWeight.w700)),
                    GestureDetector(
                      onTap: () => context.push(AppRoutes.settings),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: onSurface.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.settings_rounded, color: onSurface, size: 22),
                      ),
                    ),
                  ],
                ).animate().fadeIn(duration: 400.ms),
              ),
            ),

            // Profile Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: GradientCard(
                  gradient: AppColors.primaryGradient,
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: Image.asset(
                                avatarPath,
                                key: ValueKey('profile_main_avatar_${user.avatarId}'),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, color: Colors.white24),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () => _showAvatarPicker(context, ref, user.avatarId),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryGreenLight,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.edit_rounded, color: Colors.white, size: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text('Nama Kamu', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(user.displayName,
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                      Text(user.email,
                          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                      const SizedBox(height: 8),
                      // Level badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('⭐ Lv.${user.level} — ${user.levelTitle}',
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 12),
                      // XP Bar
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('XP Kamu', style: TextStyle(color: Colors.white70, fontSize: 12)),
                              Text('${user.totalXp} / $xpForNext XP', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: levelProgress,
                              backgroundColor: Colors.white.withOpacity(0.2),
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate(delay: 100.ms).fadeIn(duration: 600.ms).slideY(begin: -0.1),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Stats Row
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: GlassCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _ProfileStat('💰', user.totalSedekah.toShortRupiah, 'Total Sedekah'),
                      Container(width: 1, height: 44, color: Colors.white12),
                      _ProfileStat('🔥', '${user.currentStreak}', 'Streak Sekarang'),
                      Container(width: 1, height: 44, color: Colors.white12),
                      _ProfileStat('🏅', '${user.longestStreak}', 'Rekor Terbaik'),
                      Container(width: 1, height: 44, color: Colors.white12),
                      _ProfileStat('🏆', '${user.badges.length}', 'Lencana'),
                    ],
                  ),
                ).animate(delay: 200.ms).fadeIn(duration: 500.ms),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Menu Items
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _MenuItem(icon: Icons.history_rounded, label: 'Riwayat Sedekah', onTap: () => context.push(AppRoutes.history)),
                  _MenuItem(icon: Icons.flag_rounded, label: 'Misi Saya', onTap: () => context.go(AppRoutes.goals)),
                  _MenuItem(icon: Icons.emoji_events_rounded, label: 'Pencapaian', onTap: () => context.go(AppRoutes.achievements)),
                  _MenuItem(icon: Icons.notifications_rounded, label: 'Pengingat', onTap: () => context.push(AppRoutes.reminders)),
                  _MenuItem(icon: Icons.settings_rounded, label: 'Pengaturan', onTap: () => context.push(AppRoutes.settings)),
                  _MenuItem(
                    icon: Icons.logout_rounded,
                    label: 'Keluar',
                    color: AppColors.error,
                    onTap: () async {
                      HapticFeedback.mediumImpact();
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          title: const Text('Keluar?'),
                          content: const Text('Apakah kamu yakin ingin keluar?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false),
                                child: Text('Batal', style: TextStyle(color: onSurface.withOpacity(0.5)))),
                            TextButton(onPressed: () => Navigator.pop(context, true),
                                child: const Text('Keluar', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w700))),
                          ],
                        ),
                      );
                      if (confirm == true && context.mounted) {
                        try {
                          // 1. First navigate away to prevent UI freeze
                          context.go(AppRoutes.login);
                          // 2. Then perform the heavy sign-out in background
                          ref.read(authControllerProvider.notifier).signOut();
                        } catch (e) {
                          debugPrint('Logout error: $e');
                        }
                      }
                    },
                  ),
                ].asMap().entries.map((e) =>
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: e.value,
                    )
                        .animate(delay: Duration(milliseconds: 250 + e.key * 50))
                        .fadeIn(duration: 400.ms)
                        .slideX(begin: 0.05),
                ).toList()),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: AppSizes.bottomNavHeight + AppSizes.xl)),
          ],
        ),
      ),
    );
  }

  void _showAvatarPicker(BuildContext context, WidgetRef ref, int currentAvatarId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        height: MediaQuery.sizeOf(ctx).height * 0.6,
        decoration: const BoxDecoration(
          color: Color(0xFF141F1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
            ),
            const Padding(
              padding: EdgeInsets.all(AppSizes.lg),
              child: Text('Pilih Karakter Kamu', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(AppSizes.lg),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: 6,
                itemBuilder: (ctxGrid, i) {
                  final id = i + 1;
                  final isSelected = id == currentAvatarId;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      ref.read(authControllerProvider.notifier).updateAvatar(id);
                      Navigator.pop(ctxGrid);
                      context.showSnackBar('Karakter berhasil diubah! ✨');
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryGreenLight.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? AppColors.primaryGreenLight : Colors.white.withOpacity(0.1),
                          width: 2,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset(
                          UserEntity.getAvatarPath(id),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;
  const _ProfileStat(this.emoji, this.value, this.label);
  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Column(children: [
      Text(emoji, style: const TextStyle(fontSize: 18)),
      const SizedBox(height: 2),
      Text(value, style: TextStyle(color: onSurface, fontSize: 13, fontWeight: FontWeight.w700)),
      Text(label, style: TextStyle(color: onSurface.withOpacity(0.4), fontSize: 9), textAlign: TextAlign.center),
    ]);
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _MenuItem({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final c = color ?? onSurface;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: onSurface.withOpacity(0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: onSurface.withOpacity(0.07)),
        ),
        child: Row(
          children: [
            Icon(icon, color: c.withOpacity(0.8), size: 22),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: TextStyle(color: c, fontSize: 15))),
            Icon(Icons.chevron_right_rounded, color: c.withOpacity(0.3), size: 20),
          ],
        ),
      ),
    );
  }
}
