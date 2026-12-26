import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/home_link.dart';
import 'home_layout.dart';
import 'home_tappable.dart';

/// The website's main menu as a row of buttons that scrolls sideways.
class HomeCategoryNav extends StatelessWidget {
  const HomeCategoryNav({super.key, required this.onSelected});

  final ValueChanged<HomeCategory> onSelected;

  static IconData _icon(HomeCategory category) => switch (category) {
    HomeCategory.flights => LucideIcons.plane,
    HomeCategory.holidays => LucideIcons.luggage,
    HomeCategory.hajjUmrah => LucideIcons.moonStar,
    HomeCategory.cityBreaks => LucideIcons.building2,
    HomeCategory.topDestinations => LucideIcons.mapPin,
  };

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(
        horizontal: homeGutter(context),
        vertical: AppSpacing.lg,
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          for (final category in HomeCategory.values)
            HomeTappable(
              onTap: () => onSelected(category),
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.control,
                side: BorderSide(color: theme.colorScheme.hairline),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.tapTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Row(
                    spacing: AppSpacing.sm,
                    children: [
                      Icon(
                        _icon(category),
                        size: 20,
                        color: theme.colorScheme.link,
                      ),
                      Text(category.label, style: theme.textTheme.small),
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
