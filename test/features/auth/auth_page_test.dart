import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:travelshook_app/core/theme/app_theme.dart';
import 'package:travelshook_app/features/auth/domain/auth_repository.dart';
import 'package:travelshook_app/features/auth/domain/session.dart';
import 'package:travelshook_app/features/auth/presentation/auth_page.dart';
import 'package:travelshook_app/features/auth/presentation/auth_providers.dart';
import 'package:travelshook_app/features/auth/presentation/widgets/badge_flight.dart';

import 'fake_auth_repository.dart';

class _StartWith extends SessionController {
  _StartWith(this.session);

  final Session session;

  @override
  Session build() => session;
}

late FakeAuthRepository _repository;
late int _contacts;

/// Opens the page on top of a first page, as the app does.
Future<void> _open(
  WidgetTester tester, {
  Session session = const SignedOut(),
  Size size = const Size(390, 844),
  double textScale = 1,
  bool reduceMotion = false,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
      disableAnimations: reduceMotion,
    );
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  _repository = FakeAuthRepository();
  _contacts = 0;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(_repository),
        sessionProvider.overrideWith(() => _StartWith(session)),
      ],
      child: ShadApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AuthPage(onContact: () => _contacts++),
              ),
            ),
            child: const Text('first page'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('first page'));
  await tester.pumpAndSettle();
}

Finder get _emailBox => find.byType(EditableText).first;
Finder get _passwordBox => find.byType(EditableText).last;
Finder get _button => find.widgetWithText(ShadButton, 'Sign in');

Future<void> _send(
  WidgetTester tester, {
  String email = 'someone@example.com',
  String password = 'secret',
}) async {
  await tester.enterText(_emailBox, email);
  await tester.enterText(_passwordBox, password);
  await tester.ensureVisible(_button);
  await tester.tap(_button);
  await tester.pump();
}

String _typed(WidgetTester tester, Finder box) =>
    tester.widget<EditableText>(box).controller.text;

FlightPhase _phase(WidgetTester tester) =>
    tester.widget<BadgeFlight>(find.byType(BadgeFlight)).phase;

Session _session(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.text('first page', skipOffstage: false)),
).read(sessionProvider);

void main() {
  group('form', () {
    testWidgets('empty boxes show an error each, and nothing is sent', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(_button);
      await tester.pump();
      expect(find.text('Enter your email address.'), findsOne);
      expect(find.text('Enter your password.'), findsOne);
      expect(_repository.signIns, isEmpty);

      await tester.enterText(_emailBox, 's');
      await tester.pump();
      expect(find.text('Enter your email address.'), findsNothing);
    });

    testWidgets('a badly formed email is not sent', (tester) async {
      await _open(tester);
      for (final email in ['someone', 'someone@example', 'a b@example.com']) {
        await _send(tester, email: email);
        expect(find.textContaining('Enter a full email address'), findsOne);
      }
      expect(_repository.signIns, isEmpty);
    });

    testWidgets('spaces around the email go, spaces in the password stay', (
      tester,
    ) async {
      await _open(tester);
      await _send(tester, email: ' someone@example.com ', password: ' a b ');
      expect(_repository.signIns, [('someone@example.com', ' a b ')]);
    });

    testWidgets('the password can be shown and hidden', (tester) async {
      await _open(tester);
      bool hidden() => tester.widget<EditableText>(_passwordBox).obscureText;
      expect(hidden(), isTrue);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(hidden(), isFalse);
      await tester.tap(find.byTooltip('Hide password'));
      await tester.pump();
      expect(hidden(), isTrue);
    });

    testWidgets('Contact us is reported', (tester) async {
      await _open(tester);
      await tester.tap(find.text('Contact us'));
      expect(_contacts, 1);
    });

    testWidgets('an ended session says why, with the email filled in', (
      tester,
    ) async {
      await _open(
        tester,
        session: const SignedOut(expired: true, email: 'someone@example.com'),
      );
      expect(find.text('Please sign in again to continue.'), findsOne);
      expect(_typed(tester, _emailBox), 'someone@example.com');
    });
  });

  group('sending', () {
    testWidgets('the request starts on the tap, and a second tap is ignored', (
      tester,
    ) async {
      await _open(tester);
      await _send(tester);
      expect(_repository.signIns, hasLength(1));
      expect(_phase(tester), FlightPhase.flying);
      expect(find.text('Signing in…'), findsOne);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.tap(find.text('Signing in…'));
      await tester.pump(const Duration(seconds: 5));
      expect(_repository.signIns, hasLength(1));
    });

    testWidgets('success signs in at once, lands, then closes the page', (
      tester,
    ) async {
      await _open(tester);
      await _send(tester);
      await tester.pump(const Duration(seconds: 1));
      _repository.answer.complete(const SignedIn('someone@example.com'));
      await tester.pump();
      await tester.pump();
      // The session does not wait for the animation.
      expect(_session(tester), isA<SignedIn>());
      expect(_phase(tester), FlightPhase.landed);
      expect(find.text('Signed in'), findsOne);

      await tester.pump(BadgeFlight.landing);
      await tester.pumpAndSettle();
      expect(find.byType(AuthPage), findsNothing);
      expect(find.text('first page'), findsOne);
    });

    for (final problem in AuthProblem.values) {
      testWidgets('${problem.name} shows a message and can be tried again', (
        tester,
      ) async {
        await _open(tester);
        await _send(tester);
        await tester.pump(const Duration(seconds: 1));
        _repository.fail(problem);
        await tester.pumpAndSettle();
        expect(find.text(problem.message), findsOne);
        expect(_phase(tester), FlightPhase.parked);
        expect(_typed(tester, _emailBox), 'someone@example.com');
        expect(_typed(tester, _passwordBox), 'secret');

        await tester.tap(_button);
        await tester.pump();
        expect(_repository.signIns, hasLength(2));
        expect(_phase(tester), FlightPhase.flying);
      });
    }

    testWidgets('going back while waiting does not sign in', (tester) async {
      await _open(tester);
      await _send(tester);
      await tester.tap(find.byTooltip('Back'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      _repository.answer.complete(const SignedIn('someone@example.com'));
      await tester.pumpAndSettle();
      expect(_session(tester), isA<SignedOut>());
    });

    testWidgets('going back during the landing closes only this page', (
      tester,
    ) async {
      await _open(tester);
      await _send(tester);
      _repository.answer.complete(const SignedIn('someone@example.com'));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.text('first page'), findsOne);
      expect(_session(tester), isA<SignedIn>());
    });
  });

  group('reduced motion', () {
    testWidgets('shows a normal spinner and a still badge', (tester) async {
      await _open(tester, reduceMotion: true);
      await _send(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(CircularProgressIndicator), findsOne);
      final painter = tester
          .widget<CustomPaint>(
            find.descendant(
              of: find.byType(BadgeFlight),
              matching: find.byType(CustomPaint),
            ),
          )
          .painter!;
      expect(
        (Canvas canvas) => painter.paint(canvas, const Size(128, 128)),
        paintsNothing,
      );
    });

    testWidgets('closes without waiting for a landing', (tester) async {
      await _open(tester, reduceMotion: true);
      await _send(tester);
      _repository.answer.complete(const SignedIn('someone@example.com'));
      await tester.pumpAndSettle(const Duration(milliseconds: 1));
      expect(find.byType(AuthPage), findsNothing);
    });
  });

  group('confirm your email', () {
    const unverified = Unverified('someone@example.com');

    testWidgets('opens after a right password, without signing in', (
      tester,
    ) async {
      await _open(tester);
      await _send(tester);
      _repository.answer.complete(unverified);
      await tester.pumpAndSettle();
      expect(find.text('Confirm your email'), findsOne);
      expect(find.textContaining('s•••@example.com'), findsOne);
      expect(find.textContaining('someone@example.com'), findsNothing);
      expect(_session(tester), isA<Unverified>());
    });

    testWidgets('sends the email again, then makes you wait', (tester) async {
      await _open(tester, session: unverified);
      await tester.tap(find.text('Send the email again'));
      await tester.pump();
      await tester.tap(find.text('Sending…'));
      _repository.resendAnswer.complete();
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('Email sent.'), findsOne);
      await tester.tap(find.text('Send again in 60 s'), warnIfMissed: false);
      expect(_repository.resends, ['someone@example.com']);

      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Send again in 59 s'), findsOne);
      await tester.pump(const Duration(seconds: 59));
      expect(find.text('Send the email again'), findsOne);
    });

    testWidgets('says so when the email cannot be sent', (tester) async {
      await _open(tester, session: unverified);
      await tester.tap(find.text('Send the email again'));
      _repository.resendAnswer.completeError(
        const AuthException(AuthProblem.offline),
      );
      await tester.pumpAndSettle();
      expect(find.text(AuthProblem.offline.message), findsOne);
      expect(find.text('Send the email again'), findsOne);
    });

    testWidgets('Sign in again keeps the email', (tester) async {
      await _open(tester, session: unverified);
      await tester.tap(find.text('Sign in again'));
      await tester.pumpAndSettle();
      expect(_typed(tester, _emailBox), 'someone@example.com');
      expect(_button, findsOne);
    });

    testWidgets('Use another account starts with an empty form', (
      tester,
    ) async {
      await _open(tester, session: unverified);
      await tester.tap(find.text('Use another account'));
      await tester.pumpAndSettle();
      expect(_typed(tester, _emailBox), isEmpty);
      expect(_repository.signOuts, 1);
    });
  });

  for (final (name, session) in const [
    ('sign in', SignedOut(expired: true)),
    ('confirm email', Unverified('someone@example.com')),
  ]) {
    testWidgets('$name: fits at 320 wide with 200% text, with large targets', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _open(
        tester,
        session: session,
        size: const Size(320, 1400),
        textScale: 2,
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  }

  testWidgets('errors and sending also fit at 320 wide with 200% text', (
    tester,
  ) async {
    await _open(
      tester,
      size: const Size(320, 640),
      textScale: 2,
      reduceMotion: true,
    );
    await tester.ensureVisible(_button);
    await tester.tap(_button);
    await tester.pump();
    await _send(tester);
    await tester.pump(const Duration(milliseconds: 100));
    // The badge and any message are at the top, so the page goes there.
    expect(tester.getTopLeft(find.byType(BadgeFlight)).dy, greaterThan(0));
    _repository.fail(AuthProblem.tooManyAttempts);
    await tester.pumpAndSettle();
    expect(find.text(AuthProblem.tooManyAttempts.message), findsOne);
  });
}
