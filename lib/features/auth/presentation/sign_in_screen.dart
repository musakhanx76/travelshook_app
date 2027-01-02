import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../home/presentation/widgets/home_layout.dart';
import '../domain/session.dart';
import 'auth_page.dart';
import 'auth_providers.dart';
import 'widgets/badge_flight.dart';

/// Email and password. Closes itself once the customer is signed in.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, required this.onContact});

  final VoidCallback onContact;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  late final TextEditingController _email;
  final _password = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _scroll = ScrollController();
  String? _emailError;
  String? _passwordError;
  bool _showPassword = false;
  Timer? _closing;

  @override
  void initState() {
    super.initState();
    final session = ref.read(sessionProvider);
    _email = TextEditingController(
      text: session is SignedOut ? session.email : '',
    );
  }

  @override
  void dispose() {
    _closing?.cancel();
    _email.dispose();
    _password.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _email.text.trim();
    setState(() {
      _emailError = switch (email) {
        '' => 'Enter your email address.',
        _ when !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email) =>
          'Enter a full email address, such as name@example.com.',
        _ => null,
      };
      _passwordError = _password.text.isEmpty ? 'Enter your password.' : null;
    });
    if (_emailError != null) return _emailFocus.requestFocus();
    if (_passwordError != null) return _passwordFocus.requestFocus();

    // Close the keyboard and go to the top, where the badge and any message are.
    FocusManager.instance.primaryFocus?.unfocus();
    final motion = homeMotion(context);
    motion == Duration.zero
        ? _scroll.jumpTo(0)
        : _scroll.animateTo(0, duration: motion, curve: Curves.easeOutCubic);
    ref
        .read(signInProvider.notifier)
        .submit(email: email, password: _password.text);
  }

  /// The session has already changed by now. Only closing the page waits, so
  /// that the aeroplane can land. It is a timer and not the end of the
  /// animation, so the page closes even if the animation never runs.
  void _onStatus(SignInStatus? previous, SignInStatus status) {
    if (status case SignInDone(session: SignedIn())) {
      TextInput.finishAutofillContext();
      _closing = Timer(
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : BadgeFlight.landing,
        () {
          if (ModalRoute.of(context)?.isCurrent ?? false) {
            Navigator.of(context).pop();
          }
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(signInProvider, _onStatus);
    final status = ref.watch(signInProvider);
    final session = ref.watch(sessionProvider);
    final theme = ShadTheme.of(context);
    final busy = status is SignInSending || status is SignInDone;
    final notice = switch (status) {
      SignInFailed(:final problem) => AuthNotice(
        problem.message,
        key: ObjectKey(status),
      ),
      _ when session is SignedOut && session.expired => const AuthNotice(
        'Please sign in again to continue.',
        isError: false,
      ),
      _ => null,
    };

    return AuthLayout(
      controller: _scroll,
      children: [
        Center(
          child: BadgeFlight(
            phase: switch (status) {
              SignInSending() => FlightPhase.flying,
              SignInDone() => FlightPhase.landed,
              SignInIdle() || SignInFailed() => FlightPhase.parked,
            },
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Semantics(
          header: true,
          child: Text(
            'Sign in',
            style: theme.textTheme.h3,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AnimatedSwitcher(
          duration: homeMotion(context),
          child: notice == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  key: notice.key,
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: notice,
                ),
        ),
        AutofillGroup(
          // Only a successful sign-in may offer to save the password.
          onDisposeAction: AutofillContextAction.cancel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              _Field(
                label: 'Email address',
                error: _emailError,
                controller: _email,
                focusNode: _emailFocus,
                readOnly: busy,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.email,
                ],
                onChanged: (_) => setState(() => _emailError = null),
                onSubmitted: (_) => _passwordFocus.requestFocus(),
              ),
              _Field(
                label: 'Password',
                error: _passwordError,
                controller: _password,
                focusNode: _passwordFocus,
                readOnly: busy,
                obscureText: !_showPassword,
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onChanged: (_) => setState(() => _passwordError = null),
                onSubmitted: (_) => _submit(),
                trailing: IconButton(
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  tooltip: _showPassword ? 'Hide password' : 'Show password',
                  color: theme.colorScheme.mutedForeground,
                  constraints: const BoxConstraints.tightFor(
                    width: AppSpacing.tapTarget,
                    height: AppSpacing.tapTarget,
                  ),
                  icon: Icon(
                    _showPassword ? LucideIcons.eyeOff : LucideIcons.eye,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        ShadButton(
          onPressed: busy ? null : _submit,
          child: _ButtonLabel(status),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              "Don't have an account?",
              style: theme.textTheme.muted,
              textAlign: TextAlign.center,
            ),
            ShadButton.link(
              onPressed: widget.onContact,
              foregroundColor: theme.colorScheme.link,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: const Text('Contact us'),
            ),
          ],
        ),
      ],
    );
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel(this.status);

  final SignInStatus status;

  @override
  Widget build(BuildContext context) {
    final (icon, text) = switch (status) {
      SignInIdle() || SignInFailed() => (null, 'Sign in'),
      SignInSending() => (
        // With motion on, the aeroplane is the progress indicator.
        MediaQuery.disableAnimationsOf(context) ? const _Spinner() : null,
        'Signing in…',
      ),
      SignInDone() => (const Icon(LucideIcons.check, size: 20), 'Signed in'),
    };
    return Semantics(
      liveRegion: status is SignInSending || status is SignInDone,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [?icon, Text(text)],
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 20,
    child: CircularProgressIndicator(
      strokeWidth: 2,
      color: ShadTheme.of(context).colorScheme.primaryForeground,
    ),
  );
}

/// A label, a box to type in, and the error for that box.
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.error,
    required this.controller,
    required this.focusNode,
    required this.readOnly,
    required this.keyboardType,
    required this.textInputAction,
    required this.autofillHints,
    required this.onChanged,
    required this.onSubmitted,
    this.obscureText = false,
    this.trailing,
  });

  final String label;
  final String? error;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool readOnly;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final List<String> autofillHints;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final bool obscureText;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final error = this.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        // Read out with the box below instead of on its own.
        ExcludeSemantics(child: Text(label, style: theme.textTheme.small)),
        Semantics(
          label: label,
          child: ShadInput(
            controller: controller,
            focusNode: focusNode,
            readOnly: readOnly,
            obscureText: obscureText,
            autocorrect: false,
            enableSuggestions: false,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            padding: const EdgeInsets.only(left: AppSpacing.md),
            inputPadding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            // The extra 2 is the border, so both boxes are the same height.
            constraints: const BoxConstraints(
              minHeight: AppSpacing.tapTarget + 2,
            ),
            crossAxisAlignment: CrossAxisAlignment.center,
            style: theme.textTheme.p,
            decoration: ShadDecoration(
              hasError: error != null,
              errorBorder: ShadBorder.all(
                color: theme.colorScheme.destructive,
                width: 2,
                radius: AppRadius.control,
              ),
            ),
            trailing: trailing,
          ),
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: theme.textTheme.muted.copyWith(
                color: theme.colorScheme.destructive,
              ),
            ),
          ),
      ],
    );
  }
}
