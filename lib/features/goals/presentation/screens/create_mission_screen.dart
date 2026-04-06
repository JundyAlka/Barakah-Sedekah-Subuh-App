import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/goals_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/animated_button.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../dashboard/domain/entities.dart';

class CreateMissionScreen extends ConsumerStatefulWidget {
  const CreateMissionScreen({super.key});

  @override
  ConsumerState<CreateMissionScreen> createState() => _CreateMissionScreenState();
}

class _CreateMissionScreenState extends ConsumerState<CreateMissionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _motivationCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  MissionCategory _selectedCategory = MissionCategory.custom;
  DateTime? _deadline;
  bool _isLoading = false;

  final List<MissionCategory> _categories = MissionCategory.values;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _motivationCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primaryGreenLight,
            surface: AppColors.cardDark,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    final target = int.tryParse(_targetCtrl.text.replaceAll('.', '')) ?? 0;
    if (target <= 0) {
      context.showSnackBar('Target harus lebih dari 0', isError: true);
      return;
    }
    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final result = await ref.read(goalsRepositoryProvider).createMission(
          userId: user.uid,
          title: _titleCtrl.text.trim(),
          category: _selectedCategory,
          targetAmount: target,
          motivation: _motivationCtrl.text.trim(),
          deadline: _deadline,
        );
    setState(() => _isLoading = false);

    if (!mounted) return;
    result.when(
      success: (_) {
        HapticFeedback.heavyImpact();
        context.pop();
        context.showSnackBar('Misi berhasil dibuat! 🎯');
      },
      failure: (e) => context.showSnackBar(e.message, isError: true),
    );
  }

  InputDecoration _inputDecor(String label, IconData icon) => InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
        prefixIcon: Icon(icon, color: AppColors.primaryGreenLight, size: 20),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          borderSide: const BorderSide(color: AppColors.primaryGreenLight, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      );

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
                          const Text('🎯', style: TextStyle(fontSize: 26)),
                          const SizedBox(width: 12),
                          const Text('Buat Misi Baru',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ).animate().fadeIn(duration: 400.ms),

                      const SizedBox(height: 24),

                      // Category Selector
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Kategori Misi',
                                style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _categories.map((cat) {
                                final isSelected = _selectedCategory == cat;
                                return GestureDetector(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _selectedCategory = cat);
                                  },
                                  child: AnimatedContainer(
                                    duration: 200.ms,
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primaryGreenLight
                                          : Colors.white.withOpacity(0.06),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isSelected
                                            ? Colors.transparent
                                            : Colors.white.withOpacity(0.12),
                                      ),
                                    ),
                                    child: Text(cat.label,
                                        style: TextStyle(
                                            color: isSelected
                                                ? Colors.white
                                                : Colors.white.withOpacity(0.6),
                                            fontSize: 13,
                                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ).animate(delay: 100.ms).fadeIn(duration: 500.ms),

                      const SizedBox(height: 16),

                      // Form Fields
                      GlassCard(
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _titleCtrl,
                              style: const TextStyle(color: Colors.white),
                              decoration: _inputDecor('Judul Misi', Icons.flag_rounded),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Judul wajib diisi';
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _motivationCtrl,
                              style: const TextStyle(color: Colors.white),
                              maxLines: 3,
                              decoration: _inputDecor('Motivasi (kenapa misi ini penting?)', Icons.favorite_rounded),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _targetCtrl,
                              style: const TextStyle(color: Colors.white),
                              keyboardType: TextInputType.number,
                              decoration: _inputDecor('Target (Rp)', Icons.attach_money_rounded),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Target wajib diisi';
                                return null;
                              },
                            ),
                          ],
                        ),
                      ).animate(delay: 200.ms).fadeIn(duration: 500.ms),

                      const SizedBox(height: 16),

                      // Deadline Picker
                      GestureDetector(
                        onTap: _pickDate,
                        child: GlassCard(
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded,
                                  color: AppColors.primaryGreenLight, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _deadline == null
                                      ? 'Atur Batas Waktu (opsional)'
                                      : 'Batas: ${_deadline!.displayDate}',
                                  style: TextStyle(
                                    color: _deadline == null
                                        ? Colors.white.withOpacity(0.4)
                                        : Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              if (_deadline != null)
                                GestureDetector(
                                  onTap: () => setState(() => _deadline = null),
                                  child: const Icon(Icons.close_rounded,
                                      color: Colors.white54, size: 18),
                                ),
                              const Icon(Icons.chevron_right_rounded,
                                  color: Colors.white38),
                            ],
                          ),
                        ),
                      ).animate(delay: 300.ms).fadeIn(duration: 500.ms),

                      const SizedBox(height: 28),

                      AnimatedButton(
                        onTap: _isLoading ? null : _create,
                        isLoading: _isLoading,
                        height: 58,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('🎯 ', style: TextStyle(fontSize: 20)),
                            Text('Buat Misi!',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ).animate(delay: 400.ms).fadeIn(duration: 500.ms),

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
}
