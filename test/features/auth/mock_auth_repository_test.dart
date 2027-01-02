import 'package:flutter_test/flutter_test.dart';
import 'package:travelshook_app/features/auth/data/mock_auth_repository.dart';
import 'package:travelshook_app/features/auth/domain/auth_repository.dart';
import 'package:travelshook_app/features/auth/domain/session.dart';

void main() {
  const repository = MockAuthRepository(delay: Duration.zero);

  Future<Session> signIn(
    String email, [
    String password = MockAuthRepository.password,
  ]) => repository.signIn(email: email, password: password);

  Matcher fails(AuthProblem problem) => throwsA(
    isA<AuthException>().having((e) => e.problem, 'problem', problem),
  );

  test('each made-up account acts out its own situation', () async {
    expect(await signIn('verified@example.com'), isA<SignedIn>());
    expect(await signIn('Verified@Example.com'), isA<SignedIn>());
    expect(await signIn('unverified@example.com'), isA<Unverified>());
    await expectLater(
      signIn('offline@example.com'),
      fails(AuthProblem.offline),
    );
    await expectLater(
      signIn('busy@example.com'),
      fails(AuthProblem.tooManyAttempts),
    );
    await expectLater(signIn('error@example.com'), fails(AuthProblem.server));
  });

  test('an unknown email and a wrong password look the same', () async {
    await expectLater(
      signIn('nobody@example.com'),
      fails(AuthProblem.wrongDetails),
    );
    await expectLater(
      signIn('verified@example.com', 'wrong'),
      fails(AuthProblem.wrongDetails),
    );
  });

  test('the address is partly hidden', () {
    expect(
      const Unverified('someone@example.com').maskedEmail,
      's•••@example.com',
    );
    expect(const Unverified('@example.com').maskedEmail, '•••');
  });
}
