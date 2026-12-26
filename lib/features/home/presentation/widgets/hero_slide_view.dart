import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/hero_slide.dart';
import 'home_layout.dart';
import 'price_text.dart';
import 'trip_artwork.dart';

/// The content of one carousel slide.
class HeroSlideView extends StatelessWidget {
  const HeroSlideView({super.key, required this.slide, required this.onOpen});

  final HeroSlide slide;
  final VoidCallback onOpen;

  static const double _sceneHeight = 136;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final onHero = theme.colorScheme.onHero;
    return Stack(
      // Hands the carousel's height to the text column, so the button sits at
      // the bottom of every slide.
      fit: StackFit.passthrough,
      children: [
        // Large text needs the whole width, and would run over the picture.
        if (!usesLargeText(context))
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _sceneHeight,
            child: TripArtwork(scene: slide.scene, onHero: true),
          ),
        HomeGutter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  slide.title,
                  style: theme.textTheme.h1Large.copyWith(color: onHero),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                slide.subtitle,
                style: theme.textTheme.p.copyWith(color: onHero),
              ),
              if (slide.points.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [for (final point in slide.points) _Point(point)],
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              const Spacer(),
              PriceText(pence: slide.fromPence, color: onHero),
              const SizedBox(height: AppSpacing.sm),
              ShadButton(onPressed: onOpen, child: Text(slide.callToAction)),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        Icon(LucideIcons.check, size: 16, color: theme.colorScheme.primary),
        Flexible(
          child: Text(
            text,
            style: theme.textTheme.small.copyWith(
              color: theme.colorScheme.onHero,
            ),
          ),
        ),
      ],
    );
  }
}
