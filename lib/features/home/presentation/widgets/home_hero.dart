import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/home_link.dart';
import '../home_providers.dart';
import 'hero_carousel.dart';
import 'home_layout.dart';

/// The panel at the top: the name, a contact button and the carousel.
class HomeHero extends ConsumerWidget {
  const HomeHero({super.key, required this.onOpen, this.onMenu});

  final ValueChanged<HomeLink> onOpen;

  /// Opens the menu. The button is left out when this is null.
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ShadTheme.of(context);
    final onHero = theme.colorScheme.onHero;
    final slides = ref.watch(heroSlidesProvider);
    return ColoredBox(
      color: theme.colorScheme.hero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xs),
          HomeGutter(
            child: Row(
              children: [
                if (onMenu != null) ...[
                  IconButton(
                    tooltip: 'Open menu',
                    onPressed: onMenu,
                    color: onHero,
                    // Lines the icon up with the text below it.
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                    constraints: const BoxConstraints.tightFor(
                      width: AppSpacing.tapTarget,
                      height: AppSpacing.tapTarget,
                    ),
                    icon: const Icon(LucideIcons.menu, size: 24),
                  ),
                ],
                Expanded(
                  // Shrinks to fit, so large text never splits the name.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Travelshook',
                      style: theme.textTheme.h3.copyWith(color: onHero),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                IconButton.outlined(
                  tooltip: 'Contact us',
                  onPressed: () => onOpen(const ContactLink()),
                  color: onHero,
                  style: ButtonStyle(
                    side: WidgetStatePropertyAll(
                      BorderSide(color: onHero.withValues(alpha: 0.6)),
                    ),
                  ),
                  constraints: const BoxConstraints.tightFor(
                    width: AppSpacing.tapTarget,
                    height: AppSpacing.tapTarget,
                  ),
                  icon: const Icon(LucideIcons.phone, size: 20),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (slides.isNotEmpty) HeroCarousel(slides: slides, onOpen: onOpen),
        ],
      ),
    );
  }
}
