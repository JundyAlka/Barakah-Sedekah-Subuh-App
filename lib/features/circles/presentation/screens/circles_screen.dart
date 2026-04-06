import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/circle_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/animated_button.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../dashboard/domain/entities.dart';

class CirclesScreen extends ConsumerStatefulWidget {
  const CirclesScreen({super.key});

  @override
  ConsumerState<CirclesScreen> createState() => _CirclesScreenState();
}

class _CirclesScreenState extends ConsumerState<CirclesScreen> {
  final _codeCtrl = TextEditingController();

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _joinWithCode() async {
    final code = _codeCtrl.text.trim();
    if (code.length < 6) {
      context.showSnackBar('Kode harus 6 karakter', isError: true);
      return;
    }
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final result = await ref.read(circlesRepositoryProvider).joinCircle(
          userId: user.uid,
          inviteCode: code,
        );
    if (!mounted) return;
    result.when(
      success: (circle) {
        HapticFeedback.heavyImpact();
        Navigator.pop(context); // dismiss dialog
        context.showSnackBar('Berhasil bergabung dengan ${circle.name}! 🎉');
        ref.invalidate(userCirclesStreamProvider);
      },
      failure: (e) => context.showSnackBar(e.message, isError: true),
    );
  }

  void _showJoinDialog() {
    _codeCtrl.clear();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Masukkan Kode', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Minta kode 6 digit dari admin circle.',
                style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
            const SizedBox(height: 16),
            TextField(
              controller: _codeCtrl,
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
              style: const TextStyle(
                  color: Colors.white, fontSize: 24, letterSpacing: 6, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                counterText: '',
                hintText: '------',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 24, letterSpacing: 6),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.primaryGreenLight, width: 2),
                ),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: _joinWithCode,
            child: const Text('Gabung', style: TextStyle(color: AppColors.primaryGreenLight, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, ) {
    final circlesAsync = ref.watch(userCirclesStreamProvider);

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
                    Text('👥 Circle Saya',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 24, fontWeight: FontWeight.w700)),
                    Row(
                      children: [
                        // Join
                        GestureDetector(
                          onTap: _showJoinDialog,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryOrangeMed.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.secondaryOrangeMed.withOpacity(0.4)),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.link_rounded, color: AppColors.secondaryOrangeMed, size: 16),
                                SizedBox(width: 4),
                                Text('Gabung', style: TextStyle(color: AppColors.secondaryOrangeMed, fontSize: 12, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Create
                        AnimatedButton(
                          onTap: () => context.push(AppRoutes.createCircle),
                          width: 40, height: 40, borderRadius: 10,
                          child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                        ),
                      ],
                    ),
                  ],
                ).animate().fadeIn(duration: 400.ms),
              ),
            ),

            circlesAsync.when(
              loading: () => SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg, vertical: 6),
                    child: ShimmerBox(width: double.infinity, height: 120, borderRadius: 20),
                  ),
                  childCount: 2,
                ),
              ),
              error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
              data: (circles) {
                if (circles.isEmpty) {
                  return SliverToBoxAdapter(
                    child: EmptyState(
                      title: 'Belum ada circle',
                      subtitle: 'Buat atau gabung circle untuk berjuang bersama teman-temanmu!',
                      icon: Icons.groups_rounded,
                      onAction: () => context.push(AppRoutes.createCircle),
                      actionLabel: 'Buat Circle Pertama',
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _CircleCard(circle: circles[i], index: i),
                      ),
                      childCount: circles.length,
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

class _CircleCard extends StatelessWidget {
  final CircleEntity circle;
  final int index;
  const _CircleCard({required this.circle, required this.index});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/circles/${circle.circleId}'),
      child: GradientCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(child: Text('👥', style: TextStyle(fontSize: 24))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(circle.name,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.w700)),
                      Text('${circle.memberCount} anggota • Kode: ${circle.inviteCode}',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontSize: 12)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white38),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _CircleStat('💰', 'Total Terkumpul', circle.totalCollected.toShortRupiah),
                const SizedBox(width: 12),
                _CircleStat('🎯', 'Target Harian', circle.dailyTarget.toShortRupiah),
              ],
            ),
          ],
        ),
      ),
    ).animate(delay: Duration(milliseconds: index * 80)).fadeIn(duration: 500.ms).slideY(begin: 0.1);
  }
}

class _CircleStat extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  const _CircleStat(this.emoji, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 13, fontWeight: FontWeight.w600)),
                Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4), fontSize: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
