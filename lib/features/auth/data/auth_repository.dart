import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import '../domain/user_entity.dart';
import '../../../core/errors/app_exception.dart';

// ═══════════════════════════════════════
//  AUTH REPOSITORY — Firebase Auth + Firestore
// ═══════════════════════════════════════
class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  // ── Current User Stream ──────────────────────────────────────
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentFirebaseUser => _auth.currentUser;

  // ── Get User Profile from Firestore ──────────────────────────
  Future<Result<UserEntity>> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists || doc.data() == null) {
        return const Failure(DataNotFoundException());
      }
      return Success(UserEntity.fromFirestore(doc.data()!));
    } on FirebaseException catch (e) {
      return Failure(_mapFirebaseException(e));
    } catch (e) {
      return Failure(FirestoreException(e.toString()));
    }
  }

  // ── User Profile Stream ───────────────────────────────────────
  Stream<UserEntity?> watchUserProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return UserEntity.fromFirestore(snap.data()!);
    });
  }

  // ── Sign Up with Email/Password ───────────────────────────────
  Future<Result<UserEntity>> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    int avatarId = 1,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user?.updateDisplayName(displayName);
      await credential.user?.sendEmailVerification();

      final user = UserEntity(
        uid: credential.user!.uid,
        displayName: displayName,
        email: email,
        avatarId: avatarId,
        createdAt: DateTime.now(),
        lastActiveAt: DateTime.now(),
      );
      await _createUserDocument(user);
      return Success(user);
    } on FirebaseAuthException catch (e) {
      return Failure(_mapAuthException(e));
    } catch (e) {
      return Failure(AuthException(e.toString()));
    }
  }

  // ── Sign In with Email/Password ───────────────────────────────
  Future<Result<UserEntity>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = credential.user!.uid;
      await _updateLastActive(uid);
      return getUserProfile(uid);
    } on FirebaseAuthException catch (e) {
      return Failure(_mapAuthException(e));
    } catch (e) {
      return Failure(AuthException(e.toString()));
    }
  }

  // ── Sign In with Google ───────────────────────────────────────
  Future<Result<UserEntity>> signInWithGoogle() async {
    try {
      UserCredential userCred;
      if (kIsWeb) {
        userCred = await _auth.signInWithPopup(GoogleAuthProvider());
      } else {
        final googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          return const Failure(AuthException('Sign in dibatalkan.'));
        }
        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        userCred = await _auth.signInWithCredential(credential);
      }
      final uid = userCred.user!.uid;

      // Check if user doc exists
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) {
        final user = UserEntity(
          uid: uid,
          displayName: userCred.user?.displayName ?? 'Pengguna',
          email: userCred.user?.email ?? '',
          photoUrl: userCred.user?.photoURL,
          createdAt: DateTime.now(),
          lastActiveAt: DateTime.now(),
        );
        await _createUserDocument(user);
        return Success(user);
      }
      await _updateLastActive(uid);
      return Success(UserEntity.fromFirestore(doc.data()!));
    } on FirebaseAuthException catch (e) {
      return Failure(_mapAuthException(e));
    } catch (e) {
      return Failure(AuthException(e.toString()));
    }
  }

  // ── Sign Out ──────────────────────────────────────────────────
  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  // ── Update User Profile ───────────────────────────────────────
  Future<Result<void>> updateProfile({
    required String uid,
    String? displayName,
    int? avatarId,
    String? photoUrl,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (displayName != null) updates['displayName'] = displayName;
      if (avatarId != null) updates['avatarId'] = avatarId;
      if (photoUrl != null) updates['photoUrl'] = photoUrl;

      await _firestore.collection('users').doc(uid).update(updates);
      return const Success(null);
    } on FirebaseException catch (e) {
      return Failure(_mapFirebaseException(e));
    }
  }

  // ── Private Helpers ───────────────────────────────────────────
  Future<void> _createUserDocument(UserEntity user) async {
    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(user.toFirestore());
  }

  Future<void> _updateLastActive(String uid) async {
    await _firestore.collection('users').doc(uid).update({
      'lastActiveAt': FieldValue.serverTimestamp(),
    });
  }

  AppException _mapAuthException(FirebaseAuthException e) {
    return switch (e.code) {
      'user-not-found' => const UserNotFoundException(),
      'wrong-password' => const WrongPasswordException(),
      'email-already-in-use' => const EmailAlreadyInUseException(),
      'weak-password' => const WeakPasswordException(),
      'too-many-requests' => const TooManyRequestsException(),
      'network-request-failed' => const NetworkException(),
      _ => AuthException(e.message ?? 'Terjadi kesalahan.', code: e.code),
    };
  }

  AppException _mapFirebaseException(FirebaseException e) {
    return switch (e.code) {
      'permission-denied' => const PermissionDeniedException(),
      'not-found' => const DataNotFoundException(),
      _ => FirestoreException(e.message ?? 'Firebase error.', code: e.code),
    };
  }
}

// ── Provider ─────────────────────────────────────────────────────
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(),
);
