import 'session.dart';

/// How the app talks to whatever checks passwords. Screens do not know whether
/// the answer comes from the mock or, later, from the live API.
abstract interface class AuthRepository {
  /// Returns [SignedIn], or [Unverified] when the password is right but the
  /// email address is not confirmed (relies on A3 in docs/ARCHITECTURE.md).
  ///
  /// Throws an [AuthException] when it fails.
  Future<Session> signIn({required String email, required String password});

  /// Sends the confirmation email again. Throws an [AuthException].
  Future<void> resendConfirmation(String email);

  /// Tells the server to cancel the session.
  Future<void> signOut();
}

enum AuthProblem {
  /// Never says whether the email or the password was wrong. That would tell a
  /// stranger which addresses have an account.
  wrongDetails('Email or password is incorrect.'),
  offline("You're offline. Check your connection, then try again."),
  tooManyAttempts('Too many attempts. Please try again shortly.'),
  server("There's a problem on our side. Please try again shortly.");

  const AuthProblem(this.message);

  /// What the customer reads.
  final String message;
}

class AuthException implements Exception {
  const AuthException(this.problem);

  final AuthProblem problem;
}
