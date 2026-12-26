import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:travelshook_app/core/theme/app_theme.dart';
import 'package:travelshook_app/features/home/data/mock_home_repository.dart';
import 'package:travelshook_app/features/home/domain/home_link.dart';
import 'package:travelshook_app/features/home/presentation/home_providers.dart';
import 'package:travelshook_app/features/home/presentation/widgets/hero_carousel.dart';
import 'package:travelshook_app/features/shell/presentation/app_shell.dart';
import 'package:travelshook_app/features/shell/presentation/shell_tab.dart';

Future<List<HomeLink>> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final opened = <HomeLink>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        homeRepositoryProvider.overrideWithValue(
          const MockHomeRepository(delay: Duration.zero),
        ),
      ],
      child: ShadApp(
        theme: AppTheme.light,
        home: AppShell(onOpen: opened.add),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return opened;
}

Finder _tab(ShellTab tab) => find.descendant(
  of: find.byType(NavigationBar),
  matching: find.text(tab.label),
);

ShellTab _current(WidgetTester tester) =>
    ShellTab.values[tester
        .widget<NavigationBar>(find.byType(NavigationBar))
        .selectedIndex];

ScrollPosition _homeScroll(WidgetTester tester) => Scrollable.of(
  tester.element(find.byType(HeroCarousel, skipOffstage: false)),
).position;

void main() {
  testWidgets('every other tab shows a placeholder with a way back', (
    tester,
  ) async {
    await _pump(tester);
    for (final tab in ShellTab.values.skip(1)) {
      await tester.tap(_tab(tab));
      await tester.pumpAndSettle();
      expect(_current(tester), tab);
      expect(find.textContaining("This page isn't ready yet"), findsOne);

      await tester.tap(find.text('Back to Home'));
      await tester.pumpAndSettle();
      expect(_current(tester), ShellTab.home);
    }
  });

  testWidgets('links that match a tab switch to it, others are passed on', (
    tester,
  ) async {
    final opened = await _pump(tester);
    await tester.tap(find.text('View packages').hitTestable());
    await tester.pumpAndSettle();
    expect(_current(tester), ShellTab.hajjUmrah);
    expect(opened, isEmpty);

    await tester.tap(_tab(ShellTab.home));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Holidays'));
    await tester.pumpAndSettle();
    expect(_current(tester), ShellTab.home);
    expect(opened, const [CategoryLink(HomeCategory.holidays)]);
  });

  test('the deals list has its own tab', () {
    expect(ShellTab.forLink(const AllDealsLink()), ShellTab.deals);
    expect(ShellTab.forLink(const DealLink('a-deal')), isNull);
  });

  testWidgets('Home keeps its place, and tapping it again goes to the top', (
    tester,
  ) async {
    await _pump(tester);
    _homeScroll(tester).jumpTo(900);
    await tester.pumpAndSettle();
    await tester.tap(_tab(ShellTab.deals));
    await tester.pumpAndSettle();
    await tester.tap(_tab(ShellTab.home));
    await tester.pumpAndSettle();
    expect(_homeScroll(tester).pixels, 900);

    await tester.tap(_tab(ShellTab.home));
    await tester.pumpAndSettle();
    expect(_homeScroll(tester).pixels, 0);
  });

  testWidgets('tapping Home closes an open search', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byType(ShadInput), 'dubai');
    await tester.pumpAndSettle();
    await tester.tap(_tab(ShellTab.home));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Close search'), findsNothing);
    expect(find.byType(HeroCarousel), findsOne);
  });

  testWidgets('back goes to Home first, and leaves an open search alone', (
    tester,
  ) async {
    await _pump(tester);
    await tester.enterText(find.byType(ShadInput), 'dubai');
    await tester.pumpAndSettle();
    await tester.tap(_tab(ShellTab.flights));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_current(tester), ShellTab.home);
    expect(find.text('2 results'), findsOne);
  });

  testWidgets('the slides wait while another tab is open', (tester) async {
    await _pump(tester);
    await tester.tap(_tab(ShellTab.flights));
    await tester.pumpAndSettle();
    await tester.pump(HeroCarousel.interval * 3);
    await tester.tap(_tab(ShellTab.home));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Slide 1 of 4'), findsOne);
  });

  testWidgets('tabs fit at 320 wide with 200% text', (tester) async {
    await _pump(tester, size: const Size(320, 640), textScale: 2);
    for (final tab in ShellTab.values) {
      await tester.tap(_tab(tab));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('tap targets are large enough and have labels', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
