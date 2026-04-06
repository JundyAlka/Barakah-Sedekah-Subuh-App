import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../dashboard/domain/daily_log_entity.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(dashboardControllerProvider);

    return GradientScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSizes.lg),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.arrow_back_rounded, color: Theme.of(context).colorScheme.onSurface),
                  ),
                  const SizedBox(width: 14),
                  const Text('Riwayat Sedekah',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700)),
                ],
              ).animate().fadeIn(duration: 400.ms),
            ),
            Expanded(
              child: dashAsync.when(
                loading: () => ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                  itemCount: 6,
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ShimmerBox(width: double.infinity, height: 80, borderRadius: 16),
                  ),
                ),
                error: (e, _) => Center(
                  child: Text(e.toString(), style: const TextStyle(color: Colors.white54)),
                ),
                data: (state) {
                  if (state.recentLogs.isEmpty) {
                    return const EmptyState(
                      title: 'Belum ada riwayat',
                      subtitle: 'Mulai catat sedekahmu hari ini!',
                      icon: Icons.history_rounded,
                    );
                  }
                  // Group by month
                  final grouped = <String, List<DailyLogEntity>>{};
                  for (final log in state.recentLogs) {
                    final date = DateTime.parse(log.date);
                    final key = date.displayMonthYear;
                    grouped.putIfAbsent(key, () => []).add(log);
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                    itemCount: grouped.length,
                    itemBuilder: (_, sectionIdx) {
                      final month = grouped.keys.elementAt(sectionIdx);
                      final logs = grouped[month]!;
                      final monthTotal = logs.fold(0, (s, l) => s + l.amount);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(month,
                                    style: TextStyle(
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600)),
                                Text(monthTotal.toShortRupiah,
                                    style: const TextStyle(
                                        color: AppColors.primaryGreenLight,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                          ...logs.asMap().entries.map((e) {
                            final log = e.value;
                            final date = DateTime.parse(log.date);
                            return GlassCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryGreenLight.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        date.day.toString(),
                                        style: const TextStyle(
                                            color: AppColors.primaryGreenLight,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(log.amount.toRupiah,
                                            style: TextStyle(
                                                color: Theme.of(context).colorScheme.onSurface,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600)),
                                        if (log.note != null && log.note!.isNotEmpty)
                                          Text(log.note!,
                                              style: TextStyle(
                                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                                                  fontSize: 12),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    log.createdAt.relativeTime,
                                    style: TextStyle(
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                                        fontSize: 11),
                                  ),
                                ],
                              ),
                            ).animate(delay: Duration(milliseconds: e.key * 50)).fadeIn(duration: 400.ms).slideX(begin: 0.1);
                          }),
                          const SizedBox(height: 8),
                        ],
                      );
                    },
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
