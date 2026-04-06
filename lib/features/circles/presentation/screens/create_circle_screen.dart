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
import '../../../../core/widgets/animated_button.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../../core/errors/app_exception.dart';

class CreateCircleScreen extends ConsumerStatefulWidget {
  const CreateCircleScreen({super.key});

  @override
  ConsumerState<CreateCircleScreen> createState() => _CreateCircleScreenState();
}

class _CreateCircleScreenState extends ConsumerState<CreateCircleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  int _dailyTarget = 2000;
  bool _isLoading = false;

  final List<int> _targetOptions = [1000, 2000, 5000, 10000, 20000, 50000];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final result = await ref.read(circlesRepositoryProvider).createCircle(
          userId: user.uid,
          name: _nameCtrl.text.trim(),
          description: _descCtrl.text.trim().isNotEmpty ? _descCtrl.text.trim() : null,
          dailyTarget: _dailyTarget,
        );
    setState(() => _isLoading = false);
    if (!mounted) return;
    result.when(
      success: (circle) {
        HapticFeedback.heavyImpact();
        context.pop();
        context.showSnackBar('Circle "${circle.name}" berhasil dibuat! 🎉');
        ref.invalidate(userCirclesStreamProvider);
      },
      failure: (e) => context.showSnackBar(e.message, isError: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => context.pop(),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 4),
                          const Text('👥', style: TextStyle(fontSize: 26)),
                          const SizedBox(width: 8),
                          const Text('Buat Circle Baru',
                              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                        ],
                      ).animate().fadeIn(duration: 400.ms),
                      const SizedBox(height: 8),
                      Text('Undang teman & berjuang bersama setiap hari!',
                          style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13))
                          .animate(delay: 50.ms).fadeIn(duration: 400.ms),
                      const SizedBox(height: 24),

                      GlassCard(
                        child: Column(
                          children: [
                            // Name
                            TextFormField(
                              controller: _nameCtrl,
                              style: const TextStyle(color: Colors.white),
                              textCapitalization: TextCapitalization.words,
                              decoration: _inputDecor('Nama Circle', Icons.groups_rounded),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Nama circle wajib diisi';
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            // Description
                            TextFormField(
                              controller: _descCtrl,
                              style: const TextStyle(color: Colors.white),
                              maxLines: 2,
                              decoration: _inputDecor('Deskripsi (opsional)', Icons.description_rounded),
                            ),
                          ],
                        ),
                      ).animate(delay: 100.ms).fadeIn(duration: 500.ms),

                      const SizedBox(height: 16),

                      // Daily Target
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Target Harian Anggota',
                                style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8, runSpacing: 8,
                              children: _targetOptions.map((amt) {
                                final isSelected = _dailyTarget == amt;
                                return GestureDetector(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _dailyTarget = amt);
                                  },
                                  child: AnimatedContainer(
                                    duration: 200.ms,
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSelected ? AppColors.primaryGreenLight : Colors.white.withOpacity(0.06),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: isSelected ? Colors.transparent : Colors.white.withOpacity(0.12)),
                                    ),
                                    child: Text(amt.toRupiah,
                                        style: TextStyle(
                                            color: isSelected ? Colors.white : Colors.white.withOpacity(0.6),
                                            fontSize: 13,
                                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ).animate(delay: 200.ms).fadeIn(duration: 500.ms),

                      const SizedBox(height: 28),

                      AnimatedButton(
                        onTap: _isLoading ? null : _create,
                        isLoading: _isLoading,
                        height: 58,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('👥 ', style: TextStyle(fontSize: 20)),
                            Text('Buat Circle!',
                                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ).animate(delay: 300.ms).fadeIn(duration: 500.ms),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecor(String label, IconData icon) => InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
        prefixIcon: Icon(icon, color: AppColors.primaryGreenLight, size: 20),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSizes.radiusLg), borderSide: BorderSide(color: Colors.white.withOpacity(0.15))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSizes.radiusLg), borderSide: BorderSide(color: Colors.white.withOpacity(0.15))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSizes.radiusLg), borderSide: const BorderSide(color: AppColors.primaryGreenLight, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSizes.radiusLg), borderSide: const BorderSide(color: AppColors.error)),
      );
}
