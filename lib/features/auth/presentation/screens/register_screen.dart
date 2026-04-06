import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/user_entity.dart';
import '../../presentation/controllers/auth_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/animated_button.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shared_widgets.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  int _selectedAvatar = 1;

  final List<int> _avatarIds = [1, 2, 3, 4, 5, 6];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    context.hideKeyboard();
    await ref.read(authControllerProvider.notifier).signUp(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
          displayName: _nameCtrl.text.trim(),
          avatarId: _selectedAvatar,
        );
    if (!mounted) return;
    final s = ref.read(authControllerProvider).value;
    if (s is AuthAuthenticated) {
      context.go(AppRoutes.dashboard);
    } else if (s is AuthError) {
      context.showSnackBar(s.message, isError: true);
    }
  }

  InputDecoration _inputDecor(String label, IconData icon, Color onSurface, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: onSurface.withOpacity(0.4)),
      prefixIcon: Icon(icon, color: AppColors.primaryGreenLight, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: onSurface.withOpacity(0.04),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        borderSide: BorderSide(color: onSurface.withOpacity(0.1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        borderSide: BorderSide(color: onSurface.withOpacity(0.1)),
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
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return GradientScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button
              IconButton(
                onPressed: () => context.pop(),
                icon: Icon(Icons.arrow_back_rounded, color: onSurface),
              ).animate().fadeIn(duration: 400.ms),

              const SizedBox(height: AppSizes.md),

              Text('Buat Akun Baru 🎉',
                  style: context.textTheme.headlineMedium?.copyWith(
                      color: onSurface, fontWeight: FontWeight.w700))
                  .animate(delay: 50.ms)
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: 0.2),

              const SizedBox(height: 6),
              Text('Bergabung dan mulai berbuat kebaikan!',
                  style: TextStyle(
                      color: onSurface.withOpacity(0.6), fontSize: 15))
                  .animate(delay: 100.ms)
                  .fadeIn(duration: 500.ms),

              const SizedBox(height: AppSizes.xl),

              // Avatar Picker
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pilih Avatar Kamu',
                        style: TextStyle(
                            color: onSurface.withOpacity(0.8),
                            fontWeight: FontWeight.w600,
                            fontSize: 14)),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 70,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _avatarIds.length,
                        itemBuilder: (_, i) {
                          final id = _avatarIds[i];
                          final isSelected = _selectedAvatar == id;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedAvatar = id),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.only(right: 12),
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryGreenLight.withOpacity(0.2)
                                    : onSurface.withOpacity(0.04),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryGreenLight
                                      : onSurface.withOpacity(0.1),
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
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
              ).animate(delay: 150.ms).fadeIn(duration: 500.ms),

              const SizedBox(height: AppSizes.md),

              // Form
              GlassCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Name
                      TextFormField(
                        controller: _nameCtrl,
                        style: TextStyle(color: onSurface),
                        textCapitalization: TextCapitalization.words,
                        decoration:
                            _inputDecor('Nama Lengkap', Icons.person_outline_rounded, onSurface),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Nama wajib diisi';
                          if (v.trim().length < 2) return 'Nama terlalu pendek';
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSizes.md),

                      // Email
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        style: TextStyle(color: onSurface),
                        decoration: _inputDecor('Email', Icons.email_outlined, onSurface),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Email wajib diisi';
                          if (!v.isValidEmail) return AppStrings.errorInvalidEmail;
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSizes.md),

                      // Password
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: _obscurePass,
                        style: TextStyle(color: onSurface),
                        decoration: _inputDecor(
                          'Kata Sandi',
                          Icons.lock_outline_rounded,
                          onSurface,
                          suffix: IconButton(
                            onPressed: () =>
                                setState(() => _obscurePass = !_obscurePass),
                            icon: Icon(
                              _obscurePass
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: onSurface.withOpacity(0.4),
                            ),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
                          if (!v.isValidPassword)
                            return AppStrings.errorWeakPassword;
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSizes.md),

                      // Confirm Password
                      TextFormField(
                        controller: _confirmPassCtrl,
                        obscureText: _obscureConfirm,
                        style: TextStyle(color: onSurface),
                        decoration: _inputDecor(
                          'Konfirmasi Kata Sandi',
                          Icons.lock_outline_rounded,
                          onSurface,
                          suffix: IconButton(
                            onPressed: () => setState(
                                () => _obscureConfirm = !_obscureConfirm),
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: onSurface.withOpacity(0.4),
                            ),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Konfirmasi kata sandi wajib diisi';
                          if (v != _passCtrl.text)
                            return AppStrings.errorPasswordMismatch;
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSizes.lg),

                      AnimatedButton(
                        onTap: isLoading ? null : _register,
                        isLoading: isLoading,
                        child: const Text('Daftar Sekarang',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ).animate(delay: 200.ms).fadeIn(duration: 600.ms).slideY(begin: 0.15),

              const SizedBox(height: AppSizes.lg),

              // Login link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(AppStrings.hasAccount,
                      style: TextStyle(
                          color: onSurface.withOpacity(0.6), fontSize: 14)),
                  GestureDetector(
                    onTap: () => context.go(AppRoutes.login),
                    child: const Text(' Masuk',
                        style: TextStyle(
                            color: AppColors.primaryGreenLight,
                            fontWeight: FontWeight.w600,
                            fontSize: 14)),
                  ),
                ],
              ).animate(delay: 300.ms).fadeIn(duration: 500.ms),

              const SizedBox(height: AppSizes.xl),
            ],
          ),
        ),
      ),
    );
  }
}
