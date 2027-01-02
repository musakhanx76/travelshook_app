import 'package:flutter/widgets.dart' as w show debugOnRebuildDirtyWidget;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:travelshook_app/core/theme/app_theme.dart';
import 'package:travelshook_app/features/home/data/mock_hero_slides.dart';
import 'package:travelshook_app/features/home/domain/home_link.dart';
import 'package:travelshook_app/features/home/presentation/widgets/hero_carousel.dart';

const _interval = HeroCarousel.interval;

Future<List<HomeLink>> _pump(
  WidgetTester tester, {
  bool reduceMotion = false,
  bool tabVisible = true,
  double textScale = 1,
  Size size = const Size(390, 844),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
      disableAnimations: reduceMotion,
    );
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final opened = <HomeLink>[];
  await tester.pumpWidget(
    ShadApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: TickerMode(
          enabled: tabVisible,
          child: SingleChildScrollView(
            child: Column(
              children: [
                HeroCarousel(slides: mockHeroSlides, onOpen: opened.add),
                const SizedBox(height: 3000),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return opened;
}

Finder _slide(int number) => find.bySemanticsLabel('Slide $number of 4');

/// Waits, then lets the slide animation finish.
Future<void> _wait(WidgetTester tester, Duration time) async {
  await tester.pump(time);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('moves on by itself, and loops after the last slide', (
    tester,
  ) async {
    await _pump(tester);
    expect(_slide(1), findsOne);
    for (final next in [2, 3, 4, 1]) {
      await _wait(tester, _interval);
      expect(_slide(next), findsOne);
    }
  });

  testWidgets('arrows go both ways, including back from the first slide', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byTooltip('Previous slide'));
    await tester.pumpAndSettle();
    expect(_slide(4), findsOne);
    await tester.tap(find.byTooltip('Next slide'));
    await tester.pumpAndSettle();
    expect(_slide(1), findsOne);
  });

  testWidgets('waits while a finger is down, and can be dragged', (
    tester,
  ) async {
    await _pump(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PageView)),
    );
    await _wait(tester, _interval * 2);
    expect(_slide(1), findsOne);
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(_slide(2), findsOne);
  });

  testWidgets('the pause button stops it and play starts it again', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byTooltip('Pause slides'));
    await _wait(tester, _interval * 2);
    expect(_slide(1), findsOne);

    await tester.tap(find.byTooltip('Play slides'));
    await tester.pump();
    await _wait(tester, _interval);
    expect(_slide(2), findsOne);
  });

  testWidgets('waits while scrolled off screen', (tester) async {
    await _pump(tester);
    final page = Scrollable.of(tester.element(find.byType(HeroCarousel)))
        .position;
    page.jumpTo(1500);
    await tester.pump();
    await _wait(tester, _interval * 3);
    page.jumpTo(0);
    await tester.pumpAndSettle();
    expect(_slide(1), findsOne);

    await _wait(tester, _interval);
    expect(_slide(2), findsOne);
  });

  testWidgets('waits while the app is in the background', (tester) async {
    await _pump(tester);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump(_interval * 3);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(_slide(1), findsOne);
  });

  testWidgets('waits while its tab is hidden', (tester) async {
    await _pump(tester, tabVisible: false);
    await tester.pump(_interval * 3);
    expect(_slide(1), findsOne);
  });

  testWidgets('with reduced motion it only moves when asked, in one step', (
    tester,
  ) async {
    await _pump(tester, reduceMotion: true);
    await _wait(tester, _interval * 3);
    expect(_slide(1), findsOne);
    expect(find.byTooltip('Pause slides'), findsNothing);

    await tester.tap(find.byTooltip('Next slide'));
    await tester.pump();
    final pages = tester.widget<PageView>(find.byType(PageView)).controller!;
    expect(pages.page! % 1, 0, reason: 'no sliding in between');
    expect(_slide(2), findsOne);
  });

  testWidgets('each button opens its typed link', (tester) async {
    final opened = await _pump(tester);
    for (final slide in mockHeroSlides) {
      await tester.tap(find.text(slide.callToAction).hitTestable());
      await tester.tap(find.byTooltip('Next slide'));
      await tester.pumpAndSettle();
    }
    expect(opened, [for (final slide in mockHeroSlides) slide.link]);
  });

  testWidgets('changing slide does not rebuild the carousel itself', (
    tester,
  ) async {
    await _pump(tester);
    final rebuilt = <Type>{};
    w.debugOnRebuildDirtyWidget = (element, _) =>
        rebuilt.add(element.widget.runtimeType);
    addTearDown(() => w.debugOnRebuildDirtyWidget = null);
    await _wait(tester, _interval);
    w.debugOnRebuildDirtyWidget = null;
    expect(_slide(2), findsOne);
    expect(rebuilt, isNotEmpty);
    expect(rebuilt, isNot(contains(HeroCarousel)));
  });

  testWidgets('fills the width of a tablet', (tester) async {
    await _pump(tester, size: const Size(1024, 768));
    expect(tester.getSize(find.byType(PageView)).width, 1024);
  });

  testWidgets('fits at 320 wide with 200% text', (tester) async {
    await _pump(tester, textScale: 2, size: const Size(320, 640));
    for (var i = 0; i < mockHeroSlides.length; i++) {
      final next = find.byTooltip('Next slide');
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
  });
}
