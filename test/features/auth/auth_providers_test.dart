import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelshook_app/features/auth/domain/auth_repository.dart';
import 'package:travelshook_app/features/auth/domain/session.dart';
import 'package:travelshook_app/features/auth/presentation/auth_providers.dart';

import 'fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeAuthRepository();
    container = ProviderContainer.test(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
  });

  Session session() => container.read(sessionProvider);
  SessionController controller() => container.read(sessionProvider.notifier);

  test('starts signed out', () {
    expect(
      session(),
      isA<SignedOut>().having((s) => s.expired, 'expired', false),
    );
  });

  test('leaving the form while waiting does not sign in', () async {
    final form = container.listen(signInProvider, (_, _) {});
    unawaited(
      container
          .read(signInProvider.notifier)
          .submit(email: 'a@example.com', password: 'x'),
    );
    form.close();
    await container.pump();
    repository.answer.complete(const SignedIn('a@example.com'));
    await pumpEventQueue();
    expect(session(), isA<SignedOut>());
  });

  test('an unexpected exception becomes a server problem', () async {
    container.listen(signInProvider, (_, _) {});
    final done = container
        .read(signInProvider.notifier)
        .submit(email: 'a@example.com', password: 'x');
    repository.answer.completeError(const FormatException('<html>'));
    await done;
    expect(
      container.read(signInProvider),
      isA<SignInFailed>().having(
        (s) => s.problem,
        'problem',
        AuthProblem.server,
      ),
    );
  });

  test('sign-out works at once, and even when the server fails', () async {
    controller().start(const SignedIn('a@example.com'));
    repository.signOutError = const AuthException(AuthProblem.offline);
    final done = controller().signOut();
    expect(session(), isA<SignedOut>().having((s) => s.email, 'email', ''));
    await done;
    expect(repository.signOuts, 1);
  });

  test('an ended session gives the reason and keeps the email', () {
    controller().expire();
    expect((session() as SignedOut).expired, isFalse);

    controller()
      ..start(const SignedIn('a@example.com'))
      ..expire();
    final ended = session() as SignedOut;
    expect(ended.expired, isTrue);
    expect(ended.email, 'a@example.com');
  });

  test('a provider that watches the session empties between customers', () {
    // AUTH-10. Stands in for any provider that holds customer data.
    final trips = Provider<List<String>>(
      (ref) => switch (ref.watch(sessionProvider)) {
        SignedIn(:final email) => ['trip of $email'],
        _ => const [],
      },
    );
    controller().start(const SignedIn('a@example.com'));
    expect(container.read(trips), ['trip of a@example.com']);
    controller().signOut();
    expect(container.read(trips), isEmpty);
    controller().start(const SignedIn('b@example.com'));
    expect(container.read(trips), ['trip of b@example.com']);
  });
}
