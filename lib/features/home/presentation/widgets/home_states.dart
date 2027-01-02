import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import 'destination_card.dart';
import 'home_layout.dart';

/// Grey shapes in the final layout, so nothing jumps when content arrives.
/// They stay still. A shimmer would add movement without adding information.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading trips',
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HomeGutter(
            child: SizedBox(
              height: AppSpacing.tapTarget,
              child: _Block(width: 208, height: 24),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: homeGutter(context)),
            child: const Row(
              spacing: AppSpacing.md,
              children: [_CardShape(), _CardShape(), _CardShape()],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          const HomeGutter(
            child: SizedBox(
              height: AppSpacing.tapTarget,
              child: _Block(width: 176, height: 24),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const HomeGutter(child: _Block(width: double.infinity, height: 240)),
        ],
      ),
    );
  }
}

class _CardShape extends StatelessWidget {
  const _CardShape();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        _Block(
          width: DestinationCard.width,
          height: DestinationCard.width * 3 / 4,
        ),
        _Block(width: 120, height: 20),
        _Block(width: 160, height: 16),
        _Block(width: 96, height: 20),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Align(
      widthFactor: 1,
      alignment: Alignment.centerLeft,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: ShadTheme.of(context).colorScheme.muted,
          borderRadius: AppRadius.control,
        ),
      ),
    );
  }
}

/// Used when there is nothing to list: says why, and offers one next step.
class HomeMessage extends StatelessWidget {
  const HomeMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return HomeGutter(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Column(
          children: [
            Icon(icon, size: 32, color: theme.colorScheme.mutedForeground),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              liveRegion: true,
              child: Text(
                title,
                style: theme.textTheme.h4,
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
            ShadButton.outline(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
