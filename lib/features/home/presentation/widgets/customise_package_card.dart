import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import 'home_layout.dart';
import 'home_tappable.dart';

/// The way into the package builder. The builder itself opens in a sheet, so
/// this stays small.
class CustomisePackageCard extends StatelessWidget {
  const CustomisePackageCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return HomeGutter(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: HomeTappable(
          onTap: onTap,
          color: theme.colorScheme.card,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Customise your package', style: theme.textTheme.h4),
                      Text(
                        'Pick hotels, rooms and transport, and see the price '
                        'add up.',
                        style: theme.textTheme.muted,
                      ),
                    ],
                  ),
                ),
                Icon(
                  LucideIcons.slidersHorizontal,
                  size: 24,
                  color: theme.colorScheme.link,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
