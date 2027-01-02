import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:travelshook_app/core/theme/app_theme.dart';
import 'package:travelshook_app/features/home/data/mock_home_repository.dart';
import 'package:travelshook_app/features/home/domain/home_link.dart';
import 'package:travelshook_app/features/home/domain/home_models.dart';
import 'package:travelshook_app/features/home/domain/home_repository.dart';
import 'package:travelshook_app/features/home/presentation/home_providers.dart';
import 'package:travelshook_app/features/home/presentation/home_screen.dart';
import 'package:travelshook_app/features/home/presentation/widgets/deal_row.dart';
import 'package:travelshook_app/features/home/presentation/widgets/destination_card.dart';
import 'package:travelshook_app/features/home/presentation/widgets/flight_row.dart';
import 'package:travelshook_app/features/home/presentation/widgets/hero_carousel.dart';
import 'package:travelshook_app/features/home/presentation/widgets/home_category_nav.dart';
import 'package:travelshook_app/features/home/presentation/widgets/home_search_bar.dart';
import 'package:travelshook_app/features/home/presentation/widgets/umrah_package_card.dart';

/// Answers each request with the next function in the list, then repeats the
/// last one.
class _FakeRepository implements HomeRepository {
  _FakeRepository(this.answers);

  final List<Future<HomeFeed> Function()> answers;
  int calls = 0;

  @override
  Future<HomeFeed> fetchHome() {
    final index = calls < answers.length ? calls : answers.length - 1;
    calls++;
    return answers[index]();
  }
}

Future<HomeFeed> _sample() async => MockHomeRepository.sampleFeed;
Future<HomeFeed> _empty() async => const HomeFeed();
Future<HomeFeed> _fail() async => throw Exception('500 from server');
Future<HomeFeed> _offline() async => throw const HomeOfflineException();

Future<List<HomeLink>> _pumpHome(
  WidgetTester tester,
  HomeRepository repository, {
  Size size = const Size(390, 844),
  double textScale = 1,
  bool settle = true,
  List<Override> overrides = const [],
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
        homeRepositoryProvider.overrideWithValue(repository),
        ...overrides,
      ],
      child: ShadApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: HomeScreen(onOpen: opened.add),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return opened;
}

/// Scrolls down the page until [finder] is on screen. Parts of the page that are
/// far below the screen are not built yet, so they cannot be found at first.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  final page = find
      .descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      )
      .first;
  for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
    await tester.drag(page, const Offset(0, -300));
    await tester.pump();
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows a placeholder while loading, then the sections', (
    tester,
  ) async {
    final answer = Completer<HomeFeed>();
    await _pumpHome(
      tester,
      _FakeRepository([() => answer.future]),
      settle: false,
    );
    expect(find.bySemanticsLabel('Loading trips'), findsOne);

    answer.complete(MockHomeRepository.sampleFeed);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Loading trips'), findsNothing);
    for (final title in [
      'Popular destinations',
      'Umrah packages',
      'Latest deals',
      'Flights from the UK',
      'Simple booking process',
      'Before you book',
    ]) {
      await _scrollTo(tester, find.text(title));
      expect(find.text(title), findsOne, reason: title);
    }
  });

  testWidgets('every kind of card reports a typed link with its slug', (
    tester,
  ) async {
    final opened = await _pumpHome(tester, _FakeRepository([_sample]));

    for (final card in [
      find.widgetWithText(DestinationCard, 'Istanbul'),
      find.widgetWithText(UmrahPackageCard, '7 nights 3 star Umrah package'),
      find.widgetWithText(DealRow, 'Baku winter city break'),
      find.widgetWithText(FlightRow, 'Jeddah'),
    ]) {
      await _scrollTo(tester, card);
      await tester.tap(card);
    }
    final contact = find.text('Contact our team').last;
    await _scrollTo(tester, contact);
    await tester.tap(contact);
    await tester.pumpAndSettle();

    expect(opened, const [
      DestinationLink('istanbul-turkey'),
      UmrahPackageLink('7-nights-3-star-umrah-package'),
      DealLink('baku-winter-city-break'),
      FlightLink('london-heathrow-to-jeddah'),
      ContactLink(),
    ]);
  });

  testWidgets('menu and "See all" report their category', (tester) async {
    final opened = await _pumpHome(tester, _FakeRepository([_sample]));

    await tester.tap(find.text('Hajj & Umrah'));
    final seeAll = find.bySemanticsLabel('See all flights');
    await _scrollTo(tester, seeAll);
    await tester.tap(seeAll);
    await tester.pumpAndSettle();

    expect(opened, const [
      CategoryLink(HomeCategory.hajjUmrah),
      CategoryLink(HomeCategory.flights),
    ]);
  });

  testWidgets('a missing or zero price is never shown as £0', (tester) async {
    await _pumpHome(
      tester,
      _FakeRepository([
        () async => const HomeFeed(
          flights: [
            FlightFare(
              slug: 'a',
              origin: 'Leeds',
              destination: 'Lahore',
              country: 'Pakistan',
            ),
            FlightFare(
              slug: 'b',
              origin: 'Leeds',
              destination: 'Doha',
              country: 'Qatar',
              returnPence: 0,
            ),
          ],
        ),
      ]),
    );
    expect(find.text('Price to be confirmed'), findsNWidgets(2));
    expect(find.textContaining('£0'), findsNothing);
    // Sections with nothing in them have no heading.
    expect(find.text('Latest deals'), findsNothing);
  });

  testWidgets('a deal is read out in full by a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpHome(tester, _FakeRepository([_sample]));
    await _scrollTo(tester, find.text('Baku winter city break'));
    final row = tester.getSemantics(find.text('Baku winter city break'));
    expect(
      row.label,
      'Baku winter city break\n4 nights from London\n'
      '£349 per person\nwas £399\nSave £50',
    );
    expect(row, isSemantics(isButton: true, hasTapAction: true));
    semantics.dispose();
  });

  testWidgets('unapproved legal wording is hidden unless it is switched on', (
    tester,
  ) async {
    await _pumpHome(tester, _FakeRepository([_sample]));
    await _scrollTo(tester, find.text('Before you book'));
    expect(find.textContaining('trips and prices are examples'), findsOne);
    expect(find.textContaining('ATOL'), findsNothing);
    expect(find.textContaining('FCDO'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await _pumpHome(
      tester,
      _FakeRepository([_sample]),
      overrides: [showDraftNoticesProvider.overrideWithValue(true)],
    );
    await _scrollTo(tester, find.text('Draft wording, not approved'));
    expect(find.textContaining('ATOL'), findsOne);
  });

  testWidgets('the contact button is large enough and typed', (tester) async {
    final opened = await _pumpHome(tester, _FakeRepository([_sample]));
    final contact = find.byTooltip('Contact us');
    expect(tester.getSize(contact).shortestSide, greaterThanOrEqualTo(48));
    await tester.tap(contact);
    expect(opened, const [ContactLink()]);
  });

  testWidgets('the menu buttons wrap, so none is cut off at 320 wide', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      _FakeRepository([_sample]),
      size: const Size(320, 1400),
    );
    for (final category in HomeCategory.values) {
      final button = tester.getRect(
        find.descendant(
          of: find.byType(HomeCategoryNav),
          matching: find.text(category.label),
        ),
      );
      expect(button.left, greaterThanOrEqualTo(16), reason: category.label);
      expect(button.right, lessThanOrEqualTo(304), reason: category.label);
    }
  });

  group('states', () {
    testWidgets('error offers a retry that works', (tester) async {
      final repository = _FakeRepository([_fail, _sample]);
      await _pumpHome(tester, repository);
      expect(find.text("We couldn't load our trips"), findsOne);
      expect(find.textContaining('500'), findsNothing);
      // The rest of the page still works.
      expect(find.text('Hajj & Umrah'), findsOne);
      expect(repository.calls, 1, reason: 'no hidden automatic retries');

      await _scrollTo(tester, find.text('Try again'));
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Popular destinations'), findsOne);
    });

    testWidgets('offline has its own message', (tester) async {
      await _pumpHome(tester, _FakeRepository([_offline]));
      expect(find.text("You're offline"), findsOne);
    });

    testWidgets('empty points to the team', (tester) async {
      final opened = await _pumpHome(tester, _FakeRepository([_empty]));
      await _scrollTo(tester, find.text('Contact us'));
      await tester.tap(find.text('Contact us'));
      expect(opened, const [ContactLink()]);
    });

    testWidgets('a failed refresh keeps the old trips', (tester) async {
      final repository = _FakeRepository([_sample, _fail]);
      await _pumpHome(tester, repository);
      await tester.fling(
        find.byType(HomeSearchBar),
        const Offset(0, 400),
        1200,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(repository.calls, 2);
      expect(find.text("Couldn't refresh"), findsOne);
      expect(find.text('Popular destinations'), findsOne);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });
  });

  group('search', () {
    testWidgets('filters in place, and closing it restores the page', (
      tester,
    ) async {
      await _pumpHome(tester, _FakeRepository([_sample]));
      await tester.enterText(find.byType(ShadInput), 'dubai');
      await tester.pumpAndSettle();
      expect(find.text('2 results'), findsOne);
      expect(find.text('Umrah packages'), findsNothing);
      expect(find.text('Simple booking process'), findsNothing);
      expect(find.byType(HeroCarousel), findsNothing);

      await tester.tap(find.byTooltip('Close search'));
      await tester.pumpAndSettle();
      expect(find.text('Umrah packages'), findsOne);
      expect(find.byType(HeroCarousel), findsOne);
      expect(find.byTooltip('Close search'), findsNothing);
    });

    testWidgets('no match says so and can be cleared', (tester) async {
      await _pumpHome(tester, _FakeRepository([_sample]));
      await tester.enterText(find.byType(ShadInput), 'narnia');
      await tester.pumpAndSettle();
      expect(find.text('No trips match “narnia”'), findsOne);

      await tester.tap(find.text('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('Popular destinations'), findsOne);
    });

    testWidgets('the back button closes search before leaving', (tester) async {
      await _pumpHome(tester, _FakeRepository([_sample]));
      await tester.enterText(find.byType(ShadInput), 'dubai');
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOne);
      expect(find.text('Umrah packages'), findsOne);
    });
  });

  group('layout does not overflow', () {
    // An overflow is reported as an exception, which fails the test.
    for (final (name, repository) in [
      ('content', _FakeRepository([_sample])),
      ('error', _FakeRepository([_fail])),
      ('empty', _FakeRepository([_empty])),
    ]) {
      testWidgets('$name at 320 wide with 200% text', (tester) async {
        await _pumpHome(
          tester,
          repository,
          size: const Size(320, 640),
          textScale: 2,
        );
        await _scrollTo(tester, find.text('Before you book'));
      });
    }

    testWidgets('content on a phone on its side, clear of the cut-out', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(left: 44);
      await _pumpHome(
        tester,
        _FakeRepository([_sample]),
        size: const Size(844, 390),
      );
      await _scrollTo(tester, find.text('Before you book'));
      expect(
        tester.getTopLeft(find.text('Before you book')).dx,
        greaterThanOrEqualTo(60),
      );
    });

    testWidgets('content on a tablet', (tester) async {
      await _pumpHome(
        tester,
        _FakeRepository([_sample]),
        size: const Size(1024, 1366),
      );
    });
  });

  testWidgets('tap targets are large enough and have labels', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpHome(
      tester,
      _FakeRepository([_sample]),
      size: const Size(390, 3600),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
