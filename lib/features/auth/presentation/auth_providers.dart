import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/session.dart';

/// The one place that chooses between mock and live sign-in.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => const MockAuthRepository(),
);

/// Who is using the app. Anything that holds customer data must watch this, so
/// that it empties when the customer changes.
///
/// Kept in memory only, so closing the app signs out. Start the app with
/// `--dart-define=AUTH_MOCK=expired` to act out a session that has ended.
final sessionProvider = NotifierProvider<SessionController, Session>(
  SessionController.new,
);

class SessionController extends Notifier<Session> {
  @override
  Session build() => const SignedOut(
    expired: String.fromEnvironment('AUTH_MOCK') == 'expired',
  );

  void start(Session session) => state = session;

  /// For a 401: the server no longer accepts the session.
  void expire() {
    if (state case SignedIn(:final email)) {
      state = SignedOut(expired: true, email: email);
    }
  }

  /// Back to the form after confirming an email address, which stays filled in.
  void signInAgain() {
    if (state case Unverified(:final email)) state = SignedOut(email: email);
  }

  /// Signs out on this phone first, so a slow or failed request can never leave
  /// the customer signed in.
  Future<void> signOut() async {
    state = const SignedOut();
    try {
      await ref.read(authRepositoryProvider).signOut();
    } on Exception {
      // Already signed out here. There is nothing useful to tell the customer.
    }
  }
}

/// What the sign-in form is doing.
sealed class SignInStatus {
  const SignInStatus();
}

final class SignInIdle extends SignInStatus {
  const SignInIdle();
}

final class SignInSending extends SignInStatus {
  const SignInSending();
}

final class SignInFailed extends SignInStatus {
  const SignInFailed(this.problem);

  final AuthProblem problem;
}

final class SignInDone extends SignInStatus {
  const SignInDone(this.session);

  final Session session;
}

/// `autoDispose` ties this to the form: leaving the screen forgets the attempt.
final signInProvider =
    NotifierProvider.autoDispose<SignInController, SignInStatus>(
      SignInController.new,
    );

class SignInController extends Notifier<SignInStatus> {
  @override
  SignInStatus build() => const SignInIdle();

  Future<void> submit({required String email, required String password}) async {
    // A second tap while the first request is running does nothing.
    if (state is SignInSending || state is SignInDone) return;
    state = const SignInSending();
    try {
      final session = await ref
          .read(authRepositoryProvider)
          .signIn(email: email, password: password);
      // The customer went back while waiting, so do not sign them in.
      if (!ref.mounted) return;
      ref.read(sessionProvider.notifier).start(session);
      state = SignInDone(session);
    } on Exception catch (error) {
      if (!ref.mounted) return;
      state = SignInFailed(
        error is AuthException ? error.problem : AuthProblem.server,
      );
    }
  }
}

/// What the "Send again" button is doing.
sealed class ResendStatus {
  const ResendStatus();
}

final class ResendReady extends ResendStatus {
  const ResendReady();
}

final class ResendSending extends ResendStatus {
  const ResendSending();
}

/// Sent. The button comes back when [secondsLeft] runs out.
final class ResendSent extends ResendStatus {
  const ResendSent(this.secondsLeft);

  final int secondsLeft;
}

final class ResendFailed extends ResendStatus {
  const ResendFailed(this.problem);

  final AuthProblem problem;
}

final resendProvider =
    NotifierProvider.autoDispose<ResendController, ResendStatus>(
      ResendController.new,
    );

class ResendController extends Notifier<ResendStatus> {
  /// A courtesy, not a security limit. The server must have its own.
  static const int waitSeconds = 60;

  Timer? _countdown;

  @override
  ResendStatus build() {
    ref.onDispose(() => _countdown?.cancel());
    return const ResendReady();
  }

  Future<void> send(String email) async {
    if (state is ResendSending || state is ResendSent) return;
    state = const ResendSending();
    try {
      await ref.read(authRepositoryProvider).resendConfirmation(email);
      if (!ref.mounted) return;
      state = const ResendSent(waitSeconds);
      _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
        final left = waitSeconds - timer.tick;
        if (left <= 0) timer.cancel();
        state = left <= 0 ? const ResendReady() : ResendSent(left);
      });
    } on Exception catch (error) {
      if (!ref.mounted) return;
      state = ResendFailed(
        error is AuthException ? error.problem : AuthProblem.server,
      );
    }
  }
}
