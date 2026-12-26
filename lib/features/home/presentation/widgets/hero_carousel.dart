import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/hero_slide.dart';
import '../../domain/home_link.dart';
import 'hero_slide_view.dart';
import 'home_layout.dart';

/// Slides that move on by themselves every few seconds.
///
/// It waits while a finger is on it, while it is scrolled off screen, while its
/// tab is hidden, while a sheet or menu covers it, while the app is in the background, and after the pause
/// button is pressed. It never moves by itself when the phone is set to reduce
/// motion or a screen reader is on.
class HeroCarousel extends StatefulWidget {
  const HeroCarousel({super.key, required this.slides, required this.onOpen});

  final List<HeroSlide> slides;
  final ValueChanged<HomeLink> onOpen;

  /// How long each slide stays.
  static const Duration interval = Duration(seconds: 6);

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  // Pages are numbered far beyond the number of slides, so "next" after the
  // last slide keeps moving forwards, and "previous" works on the first one.
  static const int _loops = 1000;

  late final PageController _pages;
  late final ValueNotifier<int> _page;
  final _paused = ValueNotifier(false);
  late final AppLifecycleListener _lifecycle;

  Timer? _timer;
  ScrollPosition? _scroll;
  bool _touching = false;
  bool _onScreen = true;
  bool _inForeground = true;
  bool _canAutoPlay = true;
  bool _uncovered = true;

  int get _count => widget.slides.length;

  @override
  void initState() {
    super.initState();
    final start = _count * _loops;
    _pages = PageController(initialPage: start);
    _page = ValueNotifier(start);
    _lifecycle = AppLifecycleListener(
      onShow: () => _setForeground(true),
      onHide: () => _setForeground(false),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _canAutoPlay =
        _count > 1 &&
        !MediaQuery.disableAnimationsOf(context) &&
        !MediaQuery.accessibleNavigationOf(context);
    _uncovered =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);

    final scroll = Scrollable.maybeOf(context)?.position;
    if (scroll != _scroll) {
      _scroll?.removeListener(_onScroll);
      _scroll = scroll?..addListener(_onScroll);
    }
    _restartTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll?.removeListener(_onScroll);
    _lifecycle.dispose();
    _pages.dispose();
    _page.dispose();
    _paused.dispose();
    super.dispose();
  }

  /// Starts a full wait, or stops waiting if something should hold the slides.
  void _restartTimer() {
    _timer?.cancel();
    _timer = null;
    final canRun =
        _canAutoPlay &&
        _uncovered &&
        _onScreen &&
        _inForeground &&
        !_touching &&
        !_paused.value;
    if (canRun) _timer = Timer(HeroCarousel.interval, () => _move(1));
  }

  void _setForeground(bool value) {
    _inForeground = value;
    _restartTimer();
  }

  void _setTouching(bool value) {
    _touching = value;
    _restartTimer();
  }

  void _togglePaused() {
    _paused.value = !_paused.value;
    _restartTimer();
  }

  void _onScroll() {
    final box = context.findRenderObject();
    final scroll = _scroll;
    if (scroll == null || box is! RenderBox || !box.hasSize) return;
    final top = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;
    final onScreen = scroll.pixels < top + box.size.height;
    if (onScreen == _onScreen) return;
    _onScreen = onScreen;
    _restartTimer();
  }

  void _move(int step) {
    if (!_pages.hasClients) return;
    final target = _page.value + step;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(target);
    } else {
      _pages.animateToPage(
        target,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _onPageChanged(int page) {
    _page.value = page;
    _restartTimer();
  }

  Widget _slide(HeroSlide slide) =>
      HeroSlideView(slide: slide, onOpen: () => widget.onOpen(slide.link));

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _setTouching(true),
      onPointerUp: (_) => _setTouching(false),
      onPointerCancel: (_) => _setTouching(false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            fit: StackFit.passthrough,
            children: [
              // A page view cannot size itself to its content. These hidden
              // copies are measured but never painted, so the carousel is as
              // tall as its tallest slide at any text size.
              for (final slide in widget.slides)
                Visibility(
                  visible: false,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: IntrinsicHeight(child: _slide(slide)),
                ),
              Positioned.fill(
                child: PageView.builder(
                  controller: _pages,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, page) =>
                      _slide(widget.slides[page % _count]),
                ),
              ),
            ],
          ),
          if (_count > 1)
            _Controls(
              page: _page,
              count: _count,
              paused: _canAutoPlay ? _paused : null,
              onTogglePaused: _togglePaused,
              onPrevious: () => _move(-1),
              onNext: () => _move(1),
            ),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.page,
    required this.count,
    required this.paused,
    required this.onTogglePaused,
    required this.onPrevious,
    required this.onNext,
  });

  final ValueNotifier<int> page;
  final int count;

  /// Null when the slides never move by themselves, so there is nothing to
  /// pause.
  final ValueNotifier<bool>? paused;
  final VoidCallback onTogglePaused;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final paused = this.paused;
    return HomeGutter(
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: ValueListenableBuilder(
                valueListenable: page,
                builder: (context, page, _) =>
                    _Dots(current: page % count, count: count),
              ),
            ),
          ),
          if (paused != null)
            ValueListenableBuilder(
              valueListenable: paused,
              builder: (context, isPaused, _) => _ControlButton(
                icon: isPaused ? LucideIcons.play : LucideIcons.pause,
                tooltip: isPaused ? 'Play slides' : 'Pause slides',
                onPressed: onTogglePaused,
              ),
            ),
          const SizedBox(width: AppSpacing.sm),
          _ControlButton(
            icon: LucideIcons.chevronLeft,
            tooltip: 'Previous slide',
            onPressed: onPrevious,
          ),
          const SizedBox(width: AppSpacing.sm),
          _ControlButton(
            icon: LucideIcons.chevronRight,
            tooltip: 'Next slide',
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      color: ShadTheme.of(context).colorScheme.onHero,
      constraints: const BoxConstraints.tightFor(
        width: AppSpacing.tapTarget,
        height: AppSpacing.tapTarget,
      ),
      icon: Icon(icon, size: 24),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.current, required this.count});

  final int current;
  final int count;

  @override
  Widget build(BuildContext context) {
    final onHero = ShadTheme.of(context).colorScheme.onHero;
    return Semantics(
      label: 'Slide ${current + 1} of $count',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: homeMotion(context),
              curve: Curves.easeOutCubic,
              // The current dot is wider as well as brighter, so it does not
              // depend on colour alone.
              width: i == current ? AppSpacing.xl : AppSpacing.sm,
              height: AppSpacing.sm,
              decoration: BoxDecoration(
                color: i == current ? onHero : onHero.withValues(alpha: 0.6),
                borderRadius: AppRadius.control,
              ),
            ),
        ],
      ),
    );
  }
}
