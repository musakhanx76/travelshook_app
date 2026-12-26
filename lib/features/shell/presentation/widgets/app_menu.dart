import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/domain/home_link.dart';
import '../shell_providers.dart';

/// The menu that slides in from the left. It holds what has no tab of its own.
class AppMenu extends ConsumerWidget {
  const AppMenu({super.key, required this.onOpen});

  /// Called after the menu closes.
  final ValueChanged<HomeLink> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ShadTheme.of(context);
    final signedIn = ref.watch(mockSignedInProvider);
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
              MergeSemantics(
                child: Semantics(
                  button: true,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      onOpen(link);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Row(
                        spacing: AppSpacing.lg,
                        children: [
                          Icon(icon, size: 24, color: theme.colorScheme.link),
                          Expanded(
                            child: Text(label, style: theme.textTheme.p),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
