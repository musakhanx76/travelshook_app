import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:travelshook_app/core/theme/app_theme.dart';
import 'package:travelshook_app/features/home/domain/package_builder.dart';
import 'package:travelshook_app/features/home/presentation/widgets/package_builder_sheet.dart';

Future<List<PackageInquiryDraft>> _open(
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
  final drafts = <PackageInquiryDraft>[];
  await tester.pumpWidget(
    ProviderScope(
      child: ShadApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showPackageBuilder(context, onInquiry: drafts.add),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return drafts;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) =>
    _tap(tester, find.text(text).first);

/// Picks a room priced by the room in both cities, for the default 2 people.
Future<void> _pickHotels(WidgetTester tester) async {
  for (final city in ['Makkah', 'Madinah']) {
    await _tapText(tester, '$city hotel');
    await _tapText(tester, '$city sample hotel A');
    await _tapText(tester, RoomType.double.label);
  }
}

bool _canSend(WidgetTester tester) => tester
    .widget<ShadButton>(find.widgetWithText(ShadButton, 'Send inquiry'))
    .enabled;

void main() {
  testWidgets('the total follows each choice, and sending hands over a draft', (
    tester,
  ) async {
    final drafts = await _open(tester);
    expect(_canSend(tester), isFalse);
    expect(
      find.text('Still to choose: Makkah hotel, Madinah hotel.'),
      findsOne,
    );

    await _pickHotels(tester);
    // £55 a room: 4 nights in Makkah and 3 in Madinah, not doubled for 2 people.
    expect(find.text('£385'), findsOne);
    expect(find.text('Estimated total'), findsOne);

    await _tapText(tester, 'Transport');
    await _tapText(tester, 'High-speed train between Makkah and Madinah');
    expect(find.text('Provisional total'), findsOne);
    expect(find.textContaining('Price to be confirmed'), findsWidgets);
    expect(find.textContaining('£0'), findsNothing);

    expect(_canSend(tester), isTrue);
    await tester.tap(find.text('Send inquiry'));
    await tester.pumpAndSettle();
    expect(find.byType(PackageBuilderSheet), findsNothing);
    final draft = drafts.single;
    expect(draft.travellers, 2);
    expect(draft.transportSlug, 'high-speed-train');
    expect(draft.knownTotalPence, 38500);
    expect(draft.totalState, TotalState.provisional);
  });

  testWidgets('too many people for the room gives a warning and a fix', (
    tester,
  ) async {
    await _open(tester);
    await _pickHotels(tester);
    await _tapText(tester, 'Trip');
    await _tap(tester, find.byTooltip('More travellers'));
    expect(find.textContaining('This room sleeps 2, but'), findsNWidgets(2));
    expect(find.text('Provisional total'), findsOne);

    await _tapText(tester, 'Madinah hotel');
    await _tapText(tester, 'Use 2 rooms');
    expect(find.textContaining('This room sleeps 2, but'), findsOne);
  });

  testWidgets('Flight only hides hotels and needs a flight', (tester) async {
    await _open(tester);
    await _tapText(tester, 'Flight only');
    expect(find.text('Makkah hotel'), findsNothing);
    expect(find.text('Hotel standard'), findsNothing);
    expect(_canSend(tester), isFalse);

    await _tapText(tester, 'Flights');
    expect(find.text('No flights'), findsNothing);
    await _tapText(tester, 'Manchester to Islamabad');
    expect(find.text('£1,050'), findsWidgets);
    expect(_canSend(tester), isTrue);
  });

  testWidgets('closing keeps the choices, and starting again clears them', (
    tester,
  ) async {
    final drafts = await _open(tester);
    await _tapText(tester, 'Holidays tour');
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(drafts, isEmpty);

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Dubai hotel'), findsOne);
    await _tapText(tester, 'Start again');
    expect(find.text('Makkah hotel'), findsOne);
  });

  testWidgets('the notes stay above the keyboard', (tester) async {
    await _open(tester);
    await _tapText(tester, 'Extras and notes');
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(ShadTextarea));
    await tester.enterText(find.byType(ShadTextarea), 'Ground floor room');
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(EditableText)).bottom,
      lessThanOrEqualTo(844 - 320),
    );
    expect(find.textContaining('notes added'), findsOne);
  });

  testWidgets('opens at the side on a wide screen', (tester) async {
    await _open(tester, size: const Size(1024, 768));
    final sheet = tester.getRect(find.byType(PackageBuilderSheet));
    expect(sheet.right, 1024);
    expect(sheet.width, 480);
  });

  for (final (name, size, scale) in [
    ('320 wide with 200% text', const Size(320, 640), 2.0),
    ('320 wide with 130% text', const Size(320, 640), 1.3),
    ('a small phone on its side', const Size(568, 320), 1.0),
    ('a phone on its side with 200% text', const Size(844, 390), 2.0),
  ]) {
    testWidgets('every section fits: $name', (tester) async {
      // An overflow is reported as an exception, which fails the test.
      final semantics = tester.ensureSemantics();
      await _open(tester, size: size, textScale: scale);
      await _pickHotels(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await _tapText(tester, 'Flights');
      await _tapText(tester, 'Transport');
      await _tapText(tester, 'Extras and notes');
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await _tapText(tester, 'Send inquiry');
      expect(find.byType(PackageBuilderSheet), findsNothing);
      semantics.dispose();
    });
  }
}
