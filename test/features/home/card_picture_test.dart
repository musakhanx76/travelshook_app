import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:travelshook_app/core/theme/app_theme.dart';
import 'package:travelshook_app/features/home/domain/home_models.dart';
import 'package:travelshook_app/features/home/presentation/widgets/home_tappable.dart';
import 'package:travelshook_app/features/home/presentation/widgets/trip_artwork.dart';
import 'package:travelshook_app/features/home/presentation/widgets/trip_picture.dart';

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    ShadApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(child: SizedBox(width: 200, height: 150, child: child)),
      ),
    ),
  );
}

void main() {
  testWidgets('without a photo, no image is decoded', (tester) async {
    await _pump(tester, const TripPicture(scene: TripScene.island));
    expect(find.byType(TripArtwork), findsOne);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('a photo is decoded at the size shown, not at full size', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _pump(
      tester,
      const TripPicture(scene: TripScene.island, imageAsset: 'missing.jpg'),
    );
    final image = tester.widget<Image>(find.byType(Image)).image;
    expect(image, isA<ResizeImage>().having((i) => i.width, 'width', 600));
  });

  testWidgets('a photo that cannot be read leaves the drawing in place', (
    tester,
  ) async {
    await _pump(
      tester,
      const TripPicture(scene: TripScene.island, imageAsset: 'missing.jpg'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TripArtwork), findsOne);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pressing fades a tint in, and letting go fades it out', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      HomeTappable(
        onTap: () => taps++,
        child: const PressTint(child: TripArtwork(scene: TripScene.island)),
      ),
    );
    final arrow = find.byIcon(LucideIcons.arrowRight);
    expect(arrow, findsNothing);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(HomeTappable)),
    );
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 250));
    expect(arrow, findsOne);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(arrow, findsNothing);
    expect(taps, 1);
  });
}
