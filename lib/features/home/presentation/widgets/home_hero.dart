import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/home_models.dart';
import 'home_layout.dart';
import 'trip_artwork.dart';

/// The panel at the top: who we are and what we sell.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key, required this.onContact});

  final VoidCallback onContact;

  static const double _sceneHeight = 136;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final onHero = theme.colorScheme.onHero;
    return ColoredBox(
      color: theme.colorScheme.hero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeGutter(
            child: Row(
              children: [
                Expanded(
                  // Shrinks to fit, so large text never splits the name.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'TravelShook',
                      style: theme.textTheme.h3.copyWith(color: onHero),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onContact,
                  tooltip: 'Contact us',
                  color: onHero,
                  // Lines the icon up with the edge of the content below.
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerRight,
                  constraints: const BoxConstraints.tightFor(
                    width: AppSpacing.tapTarget,
                    height: AppSpacing.tapTarget,
                  ),
                  icon: const Icon(LucideIcons.phone, size: 24),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          HomeGutter(
            child: Semantics(
              header: true,
              child: Text(
                'Umrah, holidays and flights from the UK',
                style: theme.textTheme.h1Large.copyWith(color: onHero),
              ),
            ),
          ),
          const SizedBox(
            height: _sceneHeight,
            width: double.infinity,
            child: TripArtwork(scene: TripScene.domes, onHero: true),
          ),
        ],
      ),
    );
  }
}
