import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../home/presentation/widgets/home_layout.dart';
import '../domain/session.dart';
import 'auth_page.dart';
import 'auth_providers.dart';

/// Shown when the password was right but the email address is not confirmed.
class ConfirmEmailScreen extends ConsumerWidget {
  const ConfirmEmailScreen({super.key, required this.session});

  final Unverified session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ShadTheme.of(context);
    final status = ref.watch(resendProvider);
    // With large text, buttons grow so that their words can use two lines.
    final height = usesLargeText(context) ? 0.0 : null;
    const padding = EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.sm,
    );
    return AuthLayout(
      children: [
        Icon(
          LucideIcons.mail,
          size: 32,
          color: theme.colorScheme.mutedForeground,
        ),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          header: true,
          child: Text(
            'Confirm your email',
            style: theme.textTheme.h3,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Open the link in the email we sent to ${session.maskedEmail}, then '
          'sign in again.',
          style: theme.textTheme.p,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xl),
        if (status case ResendFailed(:final problem)) ...[
          AuthNotice(problem.message, key: ObjectKey(status)),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (status is ResendSent) ...[
          const AuthNotice(
            "Email sent. If you can't see it, check your spam folder.",
            isError: false,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        ShadButton(
          height: height,
          padding: padding,
          expands: true,
          onPressed: ref.read(sessionProvider.notifier).signInAgain,
          child: const Text('Sign in again'),
        ),
        const SizedBox(height: AppSpacing.sm),
        ShadButton.outline(
          height: height,
          padding: padding,
          expands: true,
          enabled: status is! ResendSent,
          onPressed: status is ResendSending
              ? null
              : () => ref.read(resendProvider.notifier).send(session.email),
          child: Text(switch (status) {
            ResendReady() || ResendFailed() => 'Send the email again',
            ResendSending() => 'Sending…',
            ResendSent(:final secondsLeft) => 'Send again in $secondsLeft s',
          }),
        ),
        const SizedBox(height: AppSpacing.sm),
        ShadButton.link(
          height: height,
          padding: padding,
          expands: true,
          onPressed: ref.read(sessionProvider.notifier).signOut,
          foregroundColor: theme.colorScheme.link,
          child: const Text('Use another account'),
        ),
      ],
    );
  }
}
