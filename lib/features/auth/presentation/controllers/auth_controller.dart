import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/auth_repository.dart';
import '../../domain/user_entity.dart';
import '../../../../core/errors/app_exception.dart';

// ═══════════════════════════════════════
//  AUTH STATE
// ═══════════════════════════════════════
sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  const AuthAuthenticated(this.user);
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

// ── Providers ─────────────────────────────────────────────────────
final splashFinishedProvider = StateProvider<bool>((ref) => false);

// ── Auth Controller ───────────────────────────────────────────────

// ═══════════════════════════════════════
//  AUTH CONTROLLER — AsyncNotifier
// ═══════════════════════════════════════
class AuthController extends AsyncNotifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<AuthState> build() async {
    // 1. Wait for Firebase Auth to settle
    final firebaseUser = await ref.read(authRepositoryProvider).authStateChanges.first;
    
    if (firebaseUser == null) return const AuthUnauthenticated();

    // 2. Watch profile changes in real-time
    _repo.watchUserProfile(firebaseUser.uid).listen((user) {
      if (user != null) {
        state = AsyncData(AuthAuthenticated(user));
      }
    });

    // 3. Fetch initial profile
    final result = await _repo.getUserProfile(firebaseUser.uid);
    return result.when(
      success: (user) => AuthAuthenticated(user),
      failure: (_) => const AuthUnauthenticated(),
    );
  }

  // ── Sign Up ───────────────────────────────────────────────────
  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
    int avatarId = 1,
  }) async {
    state = const AsyncLoading();
    final result = await _repo.signUpWithEmail(
      email: email,
      password: password,
      displayName: displayName,
      avatarId: avatarId,
    );
    state = AsyncData(result.when(
      success: (user) => AuthAuthenticated(user),
      failure: (e) => AuthError(e.message),
    ));
  }

  // ── Sign In with Email ────────────────────────────────────────
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await _repo.signInWithEmail(email: email, password: password);
    state = AsyncData(result.when(
      success: (user) => AuthAuthenticated(user),
      failure: (e) => AuthError(e.message),
    ));
  }

  // ── Sign In with Google ───────────────────────────────────────
  Future<void> signInWithGoogle() async {
    try {
      state = const AsyncLoading();
      final result = await _repo.signInWithGoogle();
      state = AsyncData(result.when(
        success: (user) => AuthAuthenticated(user),
        failure: (e) => AuthError(e.message),
      ));
    } catch (e) {
      state = AsyncData(AuthError('Google Sign-In Error: $e'));
    }
  }

  // ── Sign Out ──────────────────────────────────────────────────
  Future<void> signOut() async {
    await _repo.signOut();
    state = const AsyncData(AuthUnauthenticated());
  }

  // ── Update Avatar ─────────────────────────────────────────────
  Future<void> updateAvatar(int avatarId) async {
    final user = currentUser;
    if (user == null) return;
    
    // 1. Optimistic Update (Immediate UI feedback)
    state = AsyncData(AuthAuthenticated(user.copyWith(avatarId: avatarId)));
    
    // 2. Persistent Update
    final result = await _repo.updateProfile(uid: user.uid, avatarId: avatarId);
    
    // 3. Fallback on error (optional, but good practice)
    if (result is Failure) {
      // Revert if failed
      state = AsyncData(AuthAuthenticated(user));
    }
  }

  // ── Onboarding Persistence ───────────────────────────────────
  Future<bool> isOnboarded() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/onboarded.txt');
      return await file.exists();
    } catch (_) {
      return false;
    }
  }

  Future<void> markOnboarded() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/onboarded.txt');
      await file.writeAsString('true');
    } catch (_) {}
  }

  // ── Clear Error ───────────────────────────────────────────────
  void clearError() {
    if (state.value is AuthError) {
      state = const AsyncData(AuthUnauthenticated());
    }
  }

  // ── Get current user (convenience) ───────────────────────────
  UserEntity? get currentUser {
    final s = state.value;
    if (s is AuthAuthenticated) return s.user;
    return null;
  }
}

// ── Providers ─────────────────────────────────────────────────────
final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthState>(AuthController.new);

final onboardedProvider = FutureProvider<bool>((ref) {
  return ref.read(authControllerProvider.notifier).isOnboarded();
});

final currentUserProvider = Provider<UserEntity?>((ref) {
  final authState = ref.watch(authControllerProvider).value;
  if (authState is AuthAuthenticated) return authState.user;
  return null;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider) != null;
});
