import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/controllers/auth_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/animated_button.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shared_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    // Mark as onboarded as soon as we reach login screen to avoid loops
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authControllerProvider.notifier).markOnboarded();
    });
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _loginWithEmail() async {
    if (!_formKey.currentState!.validate()) return;
    context.hideKeyboard();
    await ref.read(authControllerProvider.notifier).signInWithEmail(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
        );
    if (!mounted) return;
    final state = ref.read(authControllerProvider).value;
    if (state is AuthAuthenticated) {
      context.go(AppRoutes.dashboard);
    } else if (state is AuthError) {
      context.showSnackBar(state.message, isError: true);
    }
  }

  Future<void> _loginWithGoogle() async {
    try {
      await ref.read(authControllerProvider.notifier).signInWithGoogle();
      if (!mounted) return;
      
      final state = ref.read(authControllerProvider).value;
      if (state is AuthAuthenticated) {
        // Redirection should be handled by GoRouter automatically now,
        // but adding an explicit move as a safety measure.
        context.go(AppRoutes.dashboard);
      } else if (state is AuthError) {
        context.showSnackBar(state.message, isError: true);
      }
    } catch (e) {
      if (mounted) context.showSnackBar('Gagal masuk: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GradientScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSizes.lg),

              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.mosque_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppStrings.appName,
                          style: context.textTheme.titleLarge?.copyWith(
                              color: onSurface, fontWeight: FontWeight.w700)),
                      Text(
                        AppStrings.appTagline,
                        style: TextStyle(
                            fontSize: 11, color: onSurface.withOpacity(0.5)),
                      ),
                    ],
                  ),
                ],
              ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.2),

              const SizedBox(height: AppSizes.xxl),

              Text(
                'Selamat Datang! 👋',
                style: context.textTheme.headlineMedium
                    ?.copyWith(color: onSurface, fontWeight: FontWeight.w700),
              ).animate(delay: 100.ms).fadeIn(duration: 500.ms).slideY(begin: 0.2),

              const SizedBox(height: 6),
              Text(
                'Masuk & mulai perjalanan sedekahmu.',
                style: TextStyle(color: onSurface.withOpacity(0.6), fontSize: 15),
              ).animate(delay: 150.ms).fadeIn(duration: 500.ms),

              const SizedBox(height: AppSizes.xl),

              // Form Card
              GlassCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Email
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        style: TextStyle(color: onSurface),
                        decoration: _inputDecor(
                            'Email', Icons.email_outlined, onSurface),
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
                        obscureText: _obscurePassword,
                        style: TextStyle(color: onSurface),
                        decoration: _inputDecor(
                          'Kata Sandi',
                          Icons.lock_outline_rounded,
                          onSurface,
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: onSurface.withOpacity(0.4),
                            ),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
                          return null;
                        },
                      ),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {},
                          child: Text(AppStrings.forgotPassword,
                              style: const TextStyle(
                                  color: AppColors.primaryGreenLight,
                                  fontSize: 13)),
                        ),
                      ),

                      const SizedBox(height: AppSizes.sm),

                      // Login Button
                      AnimatedButton(
                        onTap: isLoading ? null : _loginWithEmail,
                        isLoading: isLoading,
                        child: const Text(
                          'Masuk',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ).animate(delay: 200.ms).fadeIn(duration: 600.ms).slideY(begin: 0.15),

              const SizedBox(height: AppSizes.lg),

              // OR divider
              Row(
                children: [
                  Expanded(child: Divider(color: onSurface.withOpacity(0.12))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('atau',
                        style: TextStyle(
                            color: onSurface.withOpacity(0.4), fontSize: 13)),
                  ),
                  Expanded(child: Divider(color: onSurface.withOpacity(0.12))),
                ],
              ),

              const SizedBox(height: AppSizes.lg),

              // Google Sign In
              AnimatedButton(
                onTap: isLoading ? null : _loginWithGoogle,
                gradient: null,
                backgroundColor: isDark ? AppColors.cardDark : Colors.grey[100],
                border: Border.all(color: onSurface.withOpacity(0.12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.g_mobiledata_rounded,
                        color: isDark ? Colors.white : Colors.redAccent, size: 28),
                    const SizedBox(width: 10),
                    Text(
                      AppStrings.loginWithGoogle,
                      style: TextStyle(
                          color: onSurface,
                          fontSize: 15,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ).animate(delay: 300.ms).fadeIn(duration: 500.ms),

              const SizedBox(height: AppSizes.xl),

              // Register link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(AppStrings.noAccount,
                      style: TextStyle(
                          color: onSurface.withOpacity(0.6), fontSize: 14)),
                  GestureDetector(
                    onTap: () => context.go(AppRoutes.register),
                    child: const Text(' Daftar',
                        style: TextStyle(
                            color: AppColors.primaryGreenLight,
                            fontWeight: FontWeight.w600,
                            fontSize: 14)),
                  ),
                ],
              ).animate(delay: 350.ms).fadeIn(duration: 500.ms),

              const SizedBox(height: AppSizes.lg),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecor(String label, IconData icon, Color onSurface, {Widget? suffixIcon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: onSurface.withOpacity(0.4)),
      prefixIcon: Icon(icon, color: AppColors.primaryGreenLight, size: 20),
      suffixIcon: suffixIcon,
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
}
