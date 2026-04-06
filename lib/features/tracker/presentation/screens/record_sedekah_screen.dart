import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/animated_button.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../goals/data/goals_repository.dart';
import '../../../dashboard/domain/entities.dart';

class RecordSedekahScreen extends ConsumerStatefulWidget {
  const RecordSedekahScreen({super.key});

  @override
  ConsumerState<RecordSedekahScreen> createState() =>
      _RecordSedekahScreenState();
}

class _RecordSedekahScreenState extends ConsumerState<RecordSedekahScreen> {
  int _selectedAmount = 2000;
  final _customCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _useCustom = false;
  String? _selectedMissionId; // null = Semua Misi

  final List<int> _quickAmounts = [1000, 2000, 5000, 10000, 20000, 50000];

  int get _finalAmount =>
      _useCustom ? (int.tryParse(_customCtrl.text.replaceAll('.', '')) ?? 0) : _selectedAmount;

  @override
  void dispose() {
    _customCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_finalAmount <= 0) {
      context.showSnackBar('Masukkan jumlah yang valid!', isError: true);
      return;
    }
    HapticFeedback.heavyImpact();
    await ref.read(dashboardControllerProvider.notifier).recordSedekah(
          amount: _finalAmount,
          missionId: _selectedMissionId,
          note: _noteCtrl.text.trim().isNotEmpty ? _noteCtrl.text.trim() : null,
        );
    if (context.mounted) {
      context.pop();
      _showSuccessToast();
    }
  }

  void _showSuccessToast() {
    context.showSnackBar('Alhamdulillah! Sedekah tercatat 🎉');
  }

  @override
  Widget build(BuildContext context) {
    final dashState = ref.watch(dashboardControllerProvider).value;
    final isLoading = dashState?.isRecording ?? false;

    return GradientScaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Handle bar
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: Icon(Icons.arrow_back_ios_new_rounded,
                              color: Theme.of(context).colorScheme.onSurface,
                              size: 20),
                        ),
                        const SizedBox(width: 4),
                        const Text('💰', style: TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Catat Sedekah',
                                style: TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.w700)),
                            Text(DateTime.now().displayDate,
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withOpacity(0.5),
                                    fontSize: 13)),
                          ],
                        ),
                      ],
                    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2),

                    const SizedBox(height: 28),

                    // Quick Amount Selector
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pilih Jumlah',
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: _quickAmounts.map((amt) {
                              final isSelected =
                                  !_useCustom && _selectedAmount == amt;
                              return GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _selectedAmount = amt;
                                    _useCustom = false;
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryGreenLight
                                        : Colors.white.withOpacity(0.07),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.transparent
                                          : Colors.white.withOpacity(0.15),
                                    ),
                                  ),
                                  child: Text(
                                    amt.toRupiah,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.white.withOpacity(0.7),
                                      fontSize: 13,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 12),
                          // Custom amount
                          GestureDetector(
                            onTap: () => setState(() => _useCustom = true),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: _useCustom
                                    ? AppColors.secondaryOrangeMed.withOpacity(0.15)
                                    : Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _useCustom
                                      ? AppColors.secondaryOrangeMed
                                      : Colors.white.withOpacity(0.12),
                                ),
                              ),
                              child: Text('✏️ Jumlah Lain...',
                                style: TextStyle(
                                  color: _useCustom
                                      ? AppColors.secondaryOrangeMed
                                      : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),

                          if (_useCustom) ...[
                            const SizedBox(height: 12),
                            TextField(
                              controller: _customCtrl,
                              keyboardType: TextInputType.number,
                              autofocus: true,
                                style: TextStyle(
                                    color: Theme.of(context).colorScheme.onSurface, fontSize: 24, fontWeight: FontWeight.w700),
                              decoration: InputDecoration(
                                prefix: Text('Rp ',
                                    style: TextStyle(
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                        fontSize: 24)),
                                hintText: '0',
                                hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2), fontSize: 24),
                                border: InputBorder.none,
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                          ],
                        ],
                      ),
                    ).animate(delay: 100.ms).fadeIn(duration: 500.ms).slideY(begin: 0.1),

                    const SizedBox(height: 16),

                    // Selected Amount Display
                    if (_finalAmount > 0)
                      Center(
                        child: Text(
                          _finalAmount.toRupiah,
                          style: const TextStyle(
                            color: AppColors.primaryGreenLight,
                            fontSize: 40,
                            fontWeight: FontWeight.w700,
                          ),
                        ).animate().fadeIn(duration: 300.ms).scaleXY(
                              begin: 0.8,
                              curve: Curves.elasticOut,
                            ),
                      ),

                    const SizedBox(height: 16),
                    
                    // Mission Selection
                    ref.watch(missionsStreamProvider).when(
                      data: (missions) {
                        if (missions.isEmpty) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GlassCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Tujuan Misi',
                                      style: TextStyle(
                                          color: Colors.white.withOpacity(0.7),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 12),
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        _MissionChip(
                                          title: '🌍 Semua Misi',
                                          isSelected: _selectedMissionId == null,
                                          onTap: () => setState(() => _selectedMissionId = null),
                                        ),
                                        ...missions.map((m) => _MissionChip(
                                          title: '${m.category.emoji} ${m.title}',
                                          isSelected: _selectedMissionId == m.missionId,
                                          onTap: () => setState(() => _selectedMissionId = m.missionId),
                                        )),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        );
                      },
                      loading: () => const ShimmerBox(width: double.infinity, height: 80, borderRadius: 20),
                      error: (_, __) => const SizedBox.shrink(),
                    ),

                    // Note Input
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Catatan (opsional)',
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _noteCtrl,
                            style: const TextStyle(color: Colors.white),
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: 'Contoh: Untuk pembangunan masjid...',
                              hintStyle: TextStyle(
                                  color: Colors.white.withOpacity(0.3),
                                  fontSize: 14),
                              border: InputBorder.none,
                            ),
                          ),
                        ],
                      ),
                    ).animate(delay: 200.ms).fadeIn(duration: 500.ms),

                    const SizedBox(height: 28),

                    if (DateTime.now().hour >= 7 || DateTime.now().hour < 3) ...[
                      // Late Warning
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryOrangeMed.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.secondaryOrangeMed.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Text('⏰', style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Waktu Subuh telah lewat. Ini akan dicatat sebagai Sedekah Harian biasa. Tetap semangat!',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
                      const SizedBox(height: 28),
                    ],

                    // Save Button
                    AnimatedButton(
                      onTap: isLoading ? null : _save,
                      isLoading: isLoading,
                      height: 60,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('💚 ', style: TextStyle(fontSize: 20)),
                          Text(
                            isLoading ? 'Menyimpan...' : 'Simpan Sedekah',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ).animate(delay: 300.ms).fadeIn(duration: 500.ms),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MissionChip extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _MissionChip({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryGreenLight.withOpacity(0.2)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryGreenLight
                : Colors.white.withOpacity(0.12),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.5),
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
