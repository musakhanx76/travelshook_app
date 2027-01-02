import '../domain/auth_repository.dart';
import '../domain/session.dart';

/// Pretends to be the server. Every account is made up, and each one acts out
/// one situation. They all use [password].
///
/// | Email | What happens |
/// |---|---|
/// | `verified@example.com` | Signs in |
/// | `slow@example.com` | Signs in after about 10 seconds |
/// | `unverified@example.com` | Asks to confirm the email address |
/// | `offline@example.com` | No connection |
/// | `busy@example.com` | Too many attempts |
/// | `error@example.com` | Server problem |
/// | Anything else | Wrong details |
class MockAuthRepository implements AuthRepository {
  const MockAuthRepository({this.delay = const Duration(milliseconds: 1200)});

  static const String password = 'demo-pass';

  final Duration delay;

  @override
  Future<Session> signIn({
    required String email,
    required String password,
  }) async {
    final account = email.toLowerCase();
    await Future<void>.delayed(
      account == 'slow@example.com' ? delay * 8 : delay,
    );
    if (password != MockAuthRepository.password) {
      throw const AuthException(AuthProblem.wrongDetails);
    }
    return switch (account) {
      'verified@example.com' || 'slow@example.com' => SignedIn(account),
      'unverified@example.com' => Unverified(account),
      'offline@example.com' => throw const AuthException(AuthProblem.offline),
      'busy@example.com' => throw const AuthException(
        AuthProblem.tooManyAttempts,
      ),
      'error@example.com' => throw const AuthException(AuthProblem.server),
      _ => throw const AuthException(AuthProblem.wrongDetails),
    };
  }

  @override
  Future<void> resendConfirmation(String email) => Future<void>.delayed(delay);

  @override
  Future<void> signOut() => Future<void>.delayed(delay);
}
