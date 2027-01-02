import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/home_models.dart';
import 'home_tappable.dart';
import 'price_text.dart';
import 'trip_artwork.dart';

/// An outlined card that shows how the nights are split between the two cities,
/// because that is what people compare first.
class UmrahPackageCard extends StatelessWidget {
  const UmrahPackageCard({
    super.key,
    required this.package,
    required this.onTap,
    this.showArtwork = false,
  });

  final UmrahPackage package;
  final VoidCallback onTap;

  /// Only the first package has a picture, so it stands out from the others.
  final bool showArtwork;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final mealBasis = package.mealBasis?.trim() ?? '';
    return HomeTappable(
      onTap: onTap,
      color: theme.colorScheme.background,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(color: theme.colorScheme.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showArtwork)
            const AspectRatio(
              aspectRatio: 21 / 9,
              child: PressTint(child: TripArtwork(scene: TripScene.domes)),
            ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(package.title, style: theme.textTheme.h4),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Icon(
                      LucideIcons.chevronRight,
                      size: 24,
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _Stay(
                        city: 'Makkah',
                        nights: package.makkahNights,
                      ),
                    ),
                    Expanded(
                      child: _Stay(
                        city: 'Madinah',
                        nights: package.madinahNights,
                      ),
                    ),
                  ],
                ),
                if (mealBasis.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.sm,
                    children: [
                      Icon(
                        LucideIcons.utensils,
                        size: 20,
                        color: theme.colorScheme.mutedForeground,
                      ),
                      Expanded(
                        child: Text(mealBasis, style: theme.textTheme.muted),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                PriceText(pence: package.fromPence),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stay extends StatelessWidget {
  const _Stay({required this.city, required this.nights});

  final String city;
  final int nights;

  @override
  Widget build(BuildContext context) {
    final text = ShadTheme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(city, style: text.small),
        Text(nights == 1 ? '1 night' : '$nights nights', style: text.muted),
      ],
    );
  }
}
