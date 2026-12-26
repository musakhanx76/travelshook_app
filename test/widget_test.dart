import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelshook_app/features/home/data/mock_home_repository.dart';
import 'package:travelshook_app/features/home/presentation/home_providers.dart';
import 'package:travelshook_app/features/home/presentation/widgets/hero_carousel.dart';
import 'package:travelshook_app/main.dart';

void main() {
  testWidgets('the app opens on Home, and a tap shows the placeholder route', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRepositoryProvider.overrideWithValue(
            const MockHomeRepository(delay: Duration.zero),
          ),
        ],
        child: const TravelShookApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(HeroCarousel), findsOne);

    await tester.tap(find.text('Holidays'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text("This page isn't ready yet"), findsOne);
    expect(find.text('/holidays'), findsOne);

    // Let the toast finish, so no timer is left running.
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });
}
