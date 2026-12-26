import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import 'home_layout.dart';

/// Makes a whole card or row one button, for touch and for screen readers.
///
/// It also tells any [PressTint] inside it when a finger is down. Only the tint
/// redraws, not the card.
class HomeTappable extends StatefulWidget {
  const HomeTappable({
    super.key,
    required this.onTap,
    required this.child,
    this.shape = const RoundedRectangleBorder(borderRadius: AppRadius.card),
    this.color = Colors.transparent,
    this.showInk = true,
  });

  final VoidCallback onTap;
  final Widget child;
  final ShapeBorder shape;
  final Color color;

  /// Whether to shade the whole area on press. Turn it off for a card without
  /// an outline, where the [PressTint] on its picture is enough.
  final bool showInk;

  @override
  State<HomeTappable> createState() => _HomeTappableState();
}

class _HomeTappableState extends State<HomeTappable> {
  final _active = ValueNotifier(false);

  @override
  void dispose() {
    _active.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: widget.color,
          shape: widget.shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            splashColor: widget.showInk ? null : Colors.transparent,
            highlightColor: widget.showInk ? null : Colors.transparent,
            onHighlightChanged: (pressed) => _active.value = pressed,
            child: _PressScope(notifier: _active, child: widget.child),
          ),
        ),
      ),
    );
  }
}

class _PressScope extends InheritedNotifier<ValueNotifier<bool>> {
  const _PressScope({required super.notifier, required super.child});

  static bool isActive(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_PressScope>()
          ?.notifier
          ?.value ??
      false;
}

/// Fades a dark tint and an arrow over a picture while its card is pressed.
///
/// This is the touch version of the website's hover effect. It changes the
/// alpha of plain colours, which is cheaper than an `Opacity` layer or a blur.
class PressTint extends StatelessWidget {
  const PressTint({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned.fill(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: _PressScope.isActive(context) ? 1 : 0),
            duration: homeMotion(context),
            curve: Curves.easeOutCubic,
            builder: (context, amount, _) {
              if (amount == 0) return const SizedBox.shrink();
              return ColoredBox(
                color: colors.hero.withValues(alpha: 0.55 * amount),
                child: Icon(
                  LucideIcons.arrowRight,
                  color: colors.onHero.withValues(alpha: amount),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
