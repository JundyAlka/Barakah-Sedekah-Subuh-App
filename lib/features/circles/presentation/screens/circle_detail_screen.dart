import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/circle_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../dashboard/domain/entities.dart';

class CircleDetailScreen extends ConsumerWidget {
  final String circleId;
  const CircleDetailScreen({super.key, required this.circleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final circleStream = ref.watch(
      StreamProvider<CircleEntity?>((ref) =>
          ref.read(circlesRepositoryProvider).watchCircle(circleId)),
    );
    final currentUser = ref.watch(currentUserProvider);

    return GradientScaffold(
      body: SafeArea(
        child: circleStream.when(
          loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryGreenLight)),
          error: (_, __) => const Center(child: Text('Error memuat circle', style: TextStyle(color: Colors.white))),
          data: (circle) {
            if (circle == null) return const Center(child: Text('Circle tidak ditemukan', style: TextStyle(color: Colors.white)));
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.lg),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(circle.name,
                              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                        ),
                        // Invite button
                        GestureDetector(
                          onTap: () => context.push('/circles/$circleId/invite'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryGreenLight.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.primaryGreenLight.withOpacity(0.4)),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.person_add_rounded, color: AppColors.primaryGreenLight, size: 16),
                                SizedBox(width: 4),
                                Text('Undang', style: TextStyle(color: AppColors.primaryGreenLight, fontSize: 12, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(duration: 400.ms),
                  ),
                ),

                // Stats
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                    child: GlassCard(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _CircleStat2('👥', '${circle.memberCount}/${circle.maxMembers}', 'Anggota'),
                          Container(width: 1, height: 40, color: Colors.white12),
                          _CircleStat2('💰', circle.totalCollected.toShortRupiah, 'Terkumpul'),
                          Container(width: 1, height: 40, color: Colors.white12),
                          _CircleStat2('🎯', circle.dailyTarget.toShortRupiah, 'Target/Hari'),
                        ],
                      ),
                    ).animate(delay: 100.ms).fadeIn(duration: 500.ms),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // Spirit Boost Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Kirim Semangat 💪',
                              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 12),
                          const Text('Semangati anggota circleml!',
                              style: TextStyle(color: Colors.white54, fontSize: 12)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            children: ['💪', '🌟', '🔥', '🤲', '❤️', '👏'].map((emoji) {
                              return GestureDetector(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  context.showSnackBar('Semangat terkirim $emoji!');
                                },
                                child: Text(emoji, style: const TextStyle(fontSize: 32))
                                    .animate(onPlay: (c) => c.repeat(reverse: true))
                                    .scaleXY(begin: 1.0, end: 1.2, duration: 1200.ms),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ).animate(delay: 200.ms).fadeIn(duration: 500.ms),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // Invite Code Tile
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                    child: GlassCard(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.gold.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.vpn_key_rounded, color: AppColors.gold, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Kode Undangan', style: TextStyle(color: Colors.white54, fontSize: 12)),
                                Text(circle.inviteCode,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 6)),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: circle.inviteCode));
                              HapticFeedback.lightImpact();
                              context.showSnackBar('Kode disalin!');
                            },
                            child: const Icon(Icons.copy_rounded, color: Colors.white54),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () => Share.share('Bergabung ke circle "${circle.name}" di Sedekah Subuh! Gunakan kode: ${circle.inviteCode}'),
                            child: const Icon(Icons.share_rounded, color: AppColors.primaryGreenLight),
                          ),
                        ],
                      ),
                    ).animate(delay: 300.ms).fadeIn(duration: 500.ms),
                  ),
                ),

                SliverToBoxAdapter(child: SizedBox(height: AppSizes.bottomNavHeight + AppSizes.xl)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CircleStat2 extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;
  const _CircleStat2(this.emoji, this.value, this.label);
  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 10)),
        ],
      );
}
