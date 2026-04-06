import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/tracker/presentation/screens/record_sedekah_screen.dart';
import '../../features/tracker/presentation/screens/history_screen.dart';
import '../../features/goals/presentation/screens/goals_screen.dart';
import '../../features/goals/presentation/screens/create_mission_screen.dart';
import '../../features/circles/presentation/screens/circles_screen.dart';
import '../../features/circles/presentation/screens/create_circle_screen.dart';
import '../../features/circles/presentation/screens/circle_detail_screen.dart';
import '../../features/circles/presentation/screens/invite_screen.dart';
import '../../features/reminders/presentation/screens/reminders_screen.dart';
import '../../features/achievements/presentation/screens/achievements_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../widgets/main_shell.dart';

// ─── Route Names ────────────────────────────────────────────────
abstract class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const dashboard = '/dashboard';
  static const recordSedekah = '/record';
  static const history = '/history';
  static const goals = '/goals';
  static const createMission = '/goals/create';
  static const circles = '/circles';
  static const createCircle = '/circles/create';
  static const circleDetail = '/circles/:circleId';
  static const invite = '/circles/:circleId/invite';
  static const reminders = '/reminders';
  static const achievements = '/achievements';
  static const profile = '/profile';
  static const settings = '/settings';
}

// ─── Custom Page Transitions ─────────────────────────────────────
Page<T> _slidePage<T>(Widget child, GoRouterState state) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (_, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      final tween = Tween(begin: begin, end: end)
          .chain(CurveTween(curve: Curves.easeOutCubic));
      return SlideTransition(
        position: animation.drive(tween),
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}

Page<T> _fadePage<T>(Widget child, GoRouterState state) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (_, animation, __, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
        child: child,
      );
    },
  );
}

Page<T> _slideUpPage<T>(Widget child, GoRouterState state) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (_, animation, __, child) {
      const begin = Offset(0.0, 1.0);
      const end = Offset.zero;
      final tween = Tween(begin: begin, end: end)
          .chain(CurveTween(curve: Curves.easeOutCubic));
      return SlideTransition(
        position: animation.drive(tween),
        child: child,
      );
    },
  );
}

// ─── Router Notifier ─────────────────────────────────────────────
class RouterNotifier extends ChangeNotifier {
  final Ref _ref;
  RouterNotifier(this._ref) {
    // Listen to important states and notify GoRouter to re-redirect
    _ref.listen(authControllerProvider, (_, __) => notifyListeners());
    _ref.listen(splashFinishedProvider, (_, __) => notifyListeners());
    _ref.listen(onboardedProvider, (_, __) => notifyListeners());
  }

  String? redirect(BuildContext context, GoRouterState state) {
    // 1. Splash Logic (Wait for timer and Auth initialization)
    final isSplashDone = _ref.watch(splashFinishedProvider);
    final authState = _ref.watch(authControllerProvider);
    
    if (!isSplashDone || authState.isLoading) return null;

    final isAuth = authState.value is AuthAuthenticated;
    final location = state.matchedLocation;
    final isPublic = [
      AppRoutes.splash,
      AppRoutes.onboarding,
      AppRoutes.login,
      AppRoutes.register,
    ].contains(location);

    // 2. Initial Flow (Splash -> Onboarding/Login/Dashboard)
    if (location == AppRoutes.splash) {
      if (isAuth) return AppRoutes.dashboard;
      final hasSeenOnboarding = _ref.read(onboardedProvider).value ?? false;
      return hasSeenOnboarding ? AppRoutes.login : AppRoutes.onboarding;
    }

    // 3. Main Auth Logic
    if (isAuth) {
      return isPublic ? AppRoutes.dashboard : null;
    } else {
      return isPublic ? null : AppRoutes.login;
    }
  }
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) => RouterNotifier(ref));

// ─── Router Provider ─────────────────────────────────────────────
final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.read(routerNotifierProvider);
  ref.watch(onboardedProvider); // Trigger rebuild on onboarding status change
  
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (c, s) => _fadePage(const SplashScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (c, s) => _fadePage(const OnboardingScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (c, s) => _slidePage(const LoginScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (c, s) => _slidePage(const RegisterScreen(), s),
      ),

      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            pageBuilder: (c, s) => _fadePage(const DashboardScreen(), s),
          ),
          GoRoute(
            path: AppRoutes.goals,
            pageBuilder: (c, s) => _fadePage(const GoalsScreen(), s),
          ),
          GoRoute(
            path: AppRoutes.circles,
            pageBuilder: (c, s) => _fadePage(const CirclesScreen(), s),
          ),
          GoRoute(
            path: AppRoutes.achievements,
            pageBuilder: (c, s) => _fadePage(const AchievementsScreen(), s),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (c, s) => _fadePage(const ProfileScreen(), s),
          ),
        ],
      ),

      GoRoute(
        path: AppRoutes.recordSedekah,
        pageBuilder: (c, s) => _slideUpPage(const RecordSedekahScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.history,
        pageBuilder: (c, s) => _slidePage(const HistoryScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.createMission,
        pageBuilder: (c, s) => _slideUpPage(const CreateMissionScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.createCircle,
        pageBuilder: (c, s) => _slideUpPage(const CreateCircleScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.circleDetail,
        pageBuilder: (c, s) => _slidePage(
          CircleDetailScreen(circleId: s.pathParameters['circleId']!),
          s,
        ),
      ),
      GoRoute(
        path: AppRoutes.invite,
        pageBuilder: (c, s) => _slideUpPage(
          InviteScreen(circleId: s.pathParameters['circleId']!),
          s,
        ),
      ),
      GoRoute(
        path: AppRoutes.reminders,
        pageBuilder: (c, s) => _slidePage(const RemindersScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (c, s) => _slidePage(const SettingsScreen(), s),
      ),
    ],
  );
});
