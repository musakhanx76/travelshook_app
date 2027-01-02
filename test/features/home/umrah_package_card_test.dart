import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:travelshook_app/core/theme/app_theme.dart';
import 'package:travelshook_app/features/home/domain/home_models.dart';
import 'package:travelshook_app/features/home/presentation/widgets/umrah_package_card.dart';

Future<void> _pump(
  WidgetTester tester, {
  String? mealBasis,
  int? fromPence,
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = const Size(320, 800)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    ShadApp(
      theme: AppTheme.light,
      home: Align(
        alignment: Alignment.topCenter,
        child: UmrahPackageCard(
          package: UmrahPackage(
            slug: 'test-package',
            title: 'Test package',
            hotelStars: 3,
            makkahNights: 4,
            madinahNights: 3,
            mealBasis: mealBasis,
            fromPence: fromPence,
          ),
          onTap: () {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows the meals between the nights and the price', (
    tester,
  ) async {
    await _pump(tester, mealBasis: 'Bed & Breakfast', fromPence: 74500);
    expect(find.byIcon(LucideIcons.utensils), findsOne);
    final meals = tester.getRect(find.text('Bed & Breakfast'));
    expect(
      meals.top,
      greaterThan(tester.getRect(find.text('4 nights')).bottom),
    );
    expect(
      meals.bottom,
      lessThan(tester.getRect(find.textContaining('£745')).top),
    );
  });

  for (final mealBasis in [null, '', '  ']) {
    testWidgets('hides the meals line when it is "$mealBasis"', (tester) async {
      await _pump(tester, mealBasis: mealBasis, fromPence: 0);
      expect(find.byIcon(LucideIcons.utensils), findsNothing);
      expect(find.text('4 nights'), findsOne);
      expect(find.text('3 nights'), findsOne);
      expect(find.text('Price to be confirmed'), findsOne);
      expect(find.textContaining('£0'), findsNothing);
    });
  }

  testWidgets('long meals wrap at 320 wide with 200% text', (tester) async {
    // An overflow is reported as an exception, which fails the test.
    await _pump(
      tester,
      mealBasis: 'Half board with breakfast and evening meal',
      textScale: 2,
    );
    expect(
      tester.getRect(find.textContaining('Half board')).right,
      lessThanOrEqualTo(320 - 16),
    );
  });
}
