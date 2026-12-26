import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Widest the content gets, so lines stay readable on a tablet.
const double _maxContentWidth = 640;

/// Space left and right of the content for the current screen width.
double homeGutter(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  return math.max(AppSpacing.lg, (width - _maxContentWidth) / 2);
}

/// Whether text is enlarged so much that side-by-side content should stack.
bool usesLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) >= 14;

/// How long a change on this page takes. Zero when the phone is set to reduce
/// motion.
Duration homeMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : const Duration(milliseconds: 200);

/// Keeps [child] inside the page gutter.
class HomeGutter extends StatelessWidget {
  const HomeGutter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: homeGutter(context)),
      child: child,
    );
  }
}

/// Makes a whole card or row one button, for touch and for screen readers.
class HomeTappable extends StatelessWidget {
  const HomeTappable({
    super.key,
    required this.onTap,
    required this.child,
    this.shape = const RoundedRectangleBorder(borderRadius: AppRadius.card),
    this.color = Colors.transparent,
  });

  final VoidCallback onTap;
  final Widget child;
  final ShapeBorder shape;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: color,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, child: child),
        ),
      ),
    );
  }
}

/// A section title with an optional "See all" link.
class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    super.key,
    required this.title,
    this.seeAllLabel,
    this.onSeeAll,
  });

  final String title;

  /// What a screen reader says for the link, such as "See all flights".
  final String? seeAllLabel;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final onSeeAll = this.onSeeAll;
    final heading = Semantics(
      header: true,
      child: Text(title, style: theme.textTheme.h3),
    );
    final seeAll = onSeeAll == null
        ? null
        : Semantics(
            button: true,
            label: seeAllLabel,
            excludeSemantics: true,
            onTap: onSeeAll,
            child: InkWell(
              onTap: onSeeAll,
              borderRadius: AppRadius.control,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.tapTarget,
                  minWidth: AppSpacing.tapTarget,
                ),
                child: Align(
                  widthFactor: 1,
                  heightFactor: 1,
                  alignment: Alignment.centerRight,
                  child: Text(
                    'See all',
                    style: theme.textTheme.small.copyWith(
                      color: theme.colorScheme.link,
                    ),
                  ),
                ),
              ),
            ),
          );

    return HomeGutter(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.tapTarget),
        child: usesLargeText(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [heading, ?seeAll],
              )
            : Row(
                children: [
                  Expanded(child: heading),
                  ?seeAll,
                ],
              ),
      ),
    );
  }
}

/// The thin line between rows.
class HomeDivider extends StatelessWidget {
  const HomeDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: ShadTheme.of(context).colorScheme.hairline,
    );
  }
}
