// ═══════════════════════════════════════
//  APP EXCEPTIONS — Custom Error Hierarchy
// ═══════════════════════════════════════
abstract class AppException implements Exception {
  final String message;
  final String? code;
  const AppException(this.message, {this.code});

  @override
  String toString() => message;
}

// Auth Exceptions
class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}
class UserNotFoundException extends AuthException {
  const UserNotFoundException() : super('Akun tidak ditemukan.', code: 'user-not-found');
}
class WrongPasswordException extends AuthException {
  const WrongPasswordException() : super('Kata sandi salah.', code: 'wrong-password');
}
class EmailAlreadyInUseException extends AuthException {
  const EmailAlreadyInUseException() : super('Email sudah digunakan.', code: 'email-already-in-use');
}
class WeakPasswordException extends AuthException {
  const WeakPasswordException() : super('Kata sandi terlalu lemah.', code: 'weak-password');
}
class TooManyRequestsException extends AuthException {
  const TooManyRequestsException() : super('Terlalu banyak percobaan. Coba lagi nanti.', code: 'too-many-requests');
}

// Network Exceptions
class NetworkException extends AppException {
  const NetworkException({String message = 'Tidak ada koneksi internet.'}) : super(message, code: 'network-error');
}
class TimeoutException extends AppException {
  const TimeoutException() : super('Koneksi timeout. Coba lagi.', code: 'timeout');
}

// Firestore Exceptions
class FirestoreException extends AppException {
  const FirestoreException(super.message, {super.code});
}
class PermissionDeniedException extends FirestoreException {
  const PermissionDeniedException() : super('Akses ditolak.', code: 'permission-denied');
}
class DataNotFoundException extends FirestoreException {
  const DataNotFoundException() : super('Data tidak ditemukan.', code: 'not-found');
}

// Business Logic Exceptions
class CircleFullException extends AppException {
  const CircleFullException() : super('Circle sudah penuh.', code: 'circle-full');
}
class InvalidInviteCodeException extends AppException {
  const InvalidInviteCodeException() : super('Kode undangan tidak valid.', code: 'invalid-invite-code');
}
class AlreadyInCircleException extends AppException {
  const AlreadyInCircleException() : super('Kamu sudah ada di circle ini.', code: 'already-in-circle');
}
class DailyLimitReachedException extends AppException {
  const DailyLimitReachedException() : super('Sedekah sudah dicatat hari ini.', code: 'daily-limit-reached');
}

// ═══════════════════════════════════════
//  RESULT — Functional error handling
// ═══════════════════════════════════════
sealed class Result<T> {
  const Result();
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

class Failure<T> extends Result<T> {
  final AppException exception;
  const Failure(this.exception);
}

extension ResultExtensions<T> on Result<T> {
  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;
  T get data => (this as Success<T>).data;
  AppException get exception => (this as Failure<T>).exception;

  R when<R>({
    required R Function(T data) success,
    required R Function(AppException exception) failure,
  }) {
    return switch (this) {
      Success<T> s => success(s.data),
      Failure<T> f => failure(f.exception),
    };
  }
}
