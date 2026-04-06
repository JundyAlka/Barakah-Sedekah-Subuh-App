import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/animated_button.dart';
import '../../presentation/controllers/auth_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageCtrl = PageController();
  int _currentPage = 0;

  final List<_OnboardingData> _pages = const [
    _OnboardingData(
      icon: Icons.volunteer_activism_rounded,
      iconColor: AppColors.primaryGreenLight,
      title: 'Sedekah Subuh Setiap Hari',
      subtitle: 'Bangun kebiasaan mulia sedekah di waktu subuh.\nSedikit demi sedikit, berkat mengalir deras.',
      gradient: AppColors.primaryGradient,
    ),
    _OnboardingData(
      icon: Icons.groups_rounded,
      iconColor: AppColors.secondaryOrangeMed,
      title: 'Berjuang Bersama Circle',
      subtitle: 'Undang teman & keluarga.\nSaling semangat, saling mengingatkan setiap hari.',
      gradient: AppColors.orangeGradient,
    ),
    _OnboardingData(
      icon: Icons.emoji_events_rounded,
      iconColor: AppColors.gold,
      title: 'Raih Misi & Pencapaian',
      subtitle: 'Tetapkan tujuan sedekahmu.\nDapatkan lencana dan naiki level spiritualmu!',
      gradient: AppColors.goldGradient,
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } else {
      // Mark as onboarded
      ref.read(authControllerProvider.notifier).markOnboarded();
      context.go(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Safety check: If already authenticated, go to dashboard
    final isAuth = ref.watch(isAuthenticatedProvider);
    if (isAuth) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(AppRoutes.dashboard);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.sunriseGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Skip button
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: () {
                    ref.read(authControllerProvider.notifier).markOnboarded();
                    context.go(AppRoutes.login);
                  },
                  child: Text(
                    'Lewati',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              // Pages
              Expanded(
                child: PageView.builder(
                  controller: _pageCtrl,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemCount: _pages.length,
                  itemBuilder: (_, i) => _OnboardingPage(data: _pages[i]),
                ),
              ),

              // Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == i
                          ? AppColors.primaryGreenLight
                          : Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // CTA Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
                child: AnimatedButton(
                  onTap: _nextPage,
                  child: Text(
                    _currentPage == _pages.length - 1
                        ? 'Mulai Sekarang 🚀'
                        : 'Selanjutnya',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Onboarding Page ─────────────────────────────────────────────
class _OnboardingPage extends StatelessWidget {
  final _OnboardingData data;
  const _OnboardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon container with glow
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              gradient: data.gradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: data.iconColor.withOpacity(0.4),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Icon(data.icon, size: 70, color: Colors.white),
          )
              .animate()
              .fadeIn(duration: 600.ms)
              .scale(
                begin: const Offset(0.6, 0.6),
                curve: Curves.elasticOut,
                duration: 800.ms,
              ),

          const SizedBox(height: 48),

          Text(
            data.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ).animate(delay: 200.ms).fadeIn(duration: 500.ms).slideY(begin: 0.2),

          const SizedBox(height: 16),

          Text(
            data.subtitle,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.65),
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ).animate(delay: 350.ms).fadeIn(duration: 500.ms).slideY(begin: 0.2),
        ],
      ),
    );
  }
}

class _OnboardingData {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Gradient gradient;
  const _OnboardingData({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.gradient,
  });
}
