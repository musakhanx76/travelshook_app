import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../home/presentation/widgets/home_layout.dart';
import '../domain/session.dart';
import 'auth_providers.dart';
import 'confirm_email_screen.dart';
import 'sign_in_screen.dart';

/// The page that opens for "Sign in". The session decides what is on it, so
/// neither screen has to know how to open the other.
class AuthPage extends ConsumerWidget {
  const AuthPage({super.key, required this.onContact});

  final VoidCallback onContact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    return Scaffold(
      backgroundColor: ShadTheme.of(context).colorScheme.background,
      body: AnimatedSwitcher(
        duration: homeMotion(context),
        child: switch (session) {
          Unverified() => ConfirmEmailScreen(session: session),
          // Still the form for a moment after signing in, until it closes.
          SignedOut() || SignedIn() => SignInScreen(onContact: onContact),
        },
      ),
    );
  }
}

/// The shared frame: a back button above one narrow, scrolling column.
class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.children, this.controller});

  final List<Widget> children;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              tooltip: 'Back',
              color: ShadTheme.of(context).colorScheme.foreground,
              constraints: const BoxConstraints.tightFor(
                width: AppSpacing.tapTarget,
                height: AppSpacing.tapTarget,
              ),
              icon: const Icon(LucideIcons.arrowLeft, size: 24),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One line that says what went wrong or what to do. Screen readers read it out
/// as soon as it appears.
class AuthNotice extends StatelessWidget {
  const AuthNotice(this.message, {super.key, this.isError = true});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final color = isError
        ? theme.colorScheme.destructive
        : theme.colorScheme.foreground;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              isError ? LucideIcons.circleAlert : LucideIcons.info,
              size: 20,
              color: color,
            ),
          ),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.p.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
