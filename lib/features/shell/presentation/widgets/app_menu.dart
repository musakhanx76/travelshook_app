import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/session.dart';
import '../../../auth/presentation/auth_providers.dart';
import '../../../home/domain/home_link.dart';
import '../../../home/presentation/home_providers.dart';

/// The menu that slides in from the left. It holds what has no tab of its own.
class AppMenu extends ConsumerWidget {
  const AppMenu({super.key, required this.onOpen});

  /// Called after the menu closes.
  final ValueChanged<HomeLink> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ShadTheme.of(context);
    final signedIn = ref.watch(sessionProvider) is SignedIn;
    final items = <(IconData, String, HomeLink)>[
      (LucideIcons.tag, 'Deals', const AllDealsLink()),
      (
        LucideIcons.slidersHorizontal,
        'Customise package',
        const CustomisePackageLink(),
      ),
      (LucideIcons.phone, 'Contact and support', const ContactLink()),
      signedIn
          ? (LucideIcons.layoutDashboard, 'Dashboard', const DashboardLink())
          : (LucideIcons.logIn, 'Sign in', const SignInLink()),
    ];
    return Drawer(
      backgroundColor: theme.colorScheme.background,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.xs,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text('Menu', style: theme.textTheme.h3),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close menu',
                    color: theme.colorScheme.foreground,
                    constraints: const BoxConstraints.tightFor(
                      width: AppSpacing.tapTarget,
                      height: AppSpacing.tapTarget,
                    ),
                    icon: const Icon(LucideIcons.x, size: 24),
                  ),
                ],
              ),
            ),
            for (final (icon, label, link) in items)
              _MenuItem(
                icon: icon,
                label: label,
                onTap: () {
                  Navigator.of(context).pop();
                  onOpen(link);
                },
              ),
            if (signedIn)
              _MenuItem(
                icon: LucideIcons.logOut,
                label: 'Sign out',
                onTap: () {
                  ref.read(sessionProvider.notifier).signOut();
                  // Its notes may be personal, and the next person to use this
                  // phone must not see them.
                  ref.read(packageBuilderProvider.notifier).startAgain();
                  Navigator.of(context).pop();
                  ShadToaster.of(context)
                      .show(const ShadToast(title: Text("You've signed out")));
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              spacing: AppSpacing.lg,
              children: [
                Icon(icon, size: 24, color: theme.colorScheme.link),
                Expanded(child: Text(label, style: theme.textTheme.p)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
