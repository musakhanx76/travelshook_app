import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/session.dart';
import '../../../auth/presentation/auth_providers.dart';
import '../shell_tab.dart';

/// Fills a tab whose page has not been built yet.
class ComingSoonTab extends StatelessWidget {
  const ComingSoonTab({
    super.key,
    required this.tab,
    required this.onMenu,
    required this.onGoHome,
  });

  final ShellTab tab;
  final VoidCallback onMenu;
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) => _TabMessage(
    icon: tab.icon,
    title: tab.label,
    body: "This page isn't ready yet. You can find our featured trips on Home.",
    onMenu: onMenu,
    action: ShadButton.outline(
      onPressed: onGoHome,
      child: const Text('Back to Home'),
    ),
  );
}

/// The Bookings tab. It asks for sign-in, or says that the dashboard is still
/// to come. It never shows a booking.
class BookingsTab extends ConsumerWidget {
  const BookingsTab({
    super.key,
    required this.onMenu,
    required this.onSignIn,
    required this.onGoHome,
  });

  final VoidCallback onMenu;
  final VoidCallback onSignIn;
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(sessionProvider)) {
      SignedIn() => ComingSoonTab(
        tab: ShellTab.bookings,
        onMenu: onMenu,
        onGoHome: onGoHome,
      ),
      Unverified() => _TabMessage(
        icon: ShellTab.bookings.icon,
        title: 'Confirm your email to see your bookings',
        body: 'We need to check that the address is yours.',
        onMenu: onMenu,
        action: ShadButton(
          onPressed: onSignIn,
          child: const Text('Confirm email'),
        ),
      ),
      SignedOut() => _TabMessage(
        icon: ShellTab.bookings.icon,
        title: 'Sign in to see your bookings',
        body: 'Your trips with Travelshook will be listed here.',
        onMenu: onMenu,
        action: ShadButton(onPressed: onSignIn, child: const Text('Sign in')),
      ),
    };
  }
}

class _TabMessage extends StatelessWidget {
  const _TabMessage({
    required this.icon,
    required this.title,
    required this.body,
    required this.onMenu,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onMenu;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: IconButton(
              onPressed: onMenu,
              tooltip: 'Open menu',
              color: theme.colorScheme.foreground,
              constraints: const BoxConstraints.tightFor(
                width: AppSpacing.tapTarget,
                height: AppSpacing.tapTarget,
              ),
              icon: const Icon(LucideIcons.menu, size: 24),
            ),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  children: [
                    Icon(
                      icon,
                      size: 32,
                      color: theme.colorScheme.mutedForeground,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: theme.textTheme.h3,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      body,
                      style: theme.textTheme.p.copyWith(
                        color: theme.colorScheme.mutedForeground,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    action,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
