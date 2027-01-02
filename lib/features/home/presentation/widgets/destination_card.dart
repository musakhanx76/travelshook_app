import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/home_models.dart';
import 'home_tappable.dart';
import 'price_text.dart';
import 'trip_picture.dart';

/// A picture-led card for the "Popular destinations" carousel.
class DestinationCard extends StatelessWidget {
  const DestinationCard({
    super.key,
    required this.destination,
    required this.onTap,
  });

  final Destination destination;
  final VoidCallback onTap;

  static const double width = 216;

  @override
  Widget build(BuildContext context) {
    final text = ShadTheme.of(context).textTheme;
    return SizedBox(
      width: width,
      child: HomeTappable(
        onTap: onTap,
        showInk: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: AppRadius.card,
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: PressTint(
                  child: TripPicture(
                    scene: destination.scene,
                    imageAsset: destination.imageAsset,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(destination.name, style: text.h4),
            Text(
              '${destination.country}, ${destination.nights} nights',
              style: text.muted,
            ),
            const SizedBox(height: AppSpacing.xs),
            PriceText(pence: destination.fromPence),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}
