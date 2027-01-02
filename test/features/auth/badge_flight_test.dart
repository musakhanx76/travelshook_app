import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:travelshook_app/features/auth/presentation/widgets/badge_flight.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    FlightPhase phase, {
    bool reduceMotion = false,
  }) => tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: BadgeFlight(phase: phase)),
      ),
    ),
  );

  RenderObject layer(WidgetTester tester) => tester.renderObject(
    find.descendant(
      of: find.byType(BadgeFlight),
      matching: find.byType(CustomPaint),
    ),
  );

  bool moving(WidgetTester tester) => tester.hasRunningAnimations;

  testWidgets('parked draws nothing over the logo', (tester) async {
    await show(tester, FlightPhase.parked);
    expect(layer(tester), paintsNothing);
    expect(moving(tester), isFalse);
  });

  testWidgets('flies for as long as it takes, then comes to rest', (
    tester,
  ) async {
    await show(tester, FlightPhase.parked);
    await show(tester, FlightPhase.flying);
    await tester.pump(BadgeFlight.lap * 4);
    expect(moving(tester), isTrue);
    expect(layer(tester), paints..path());

    await show(tester, FlightPhase.landed);
    await tester.pump();
    await tester.pump(BadgeFlight.landing);
    await tester.pump();
    expect(moving(tester), isFalse);
    expect(layer(tester), paints..path());
  });

  testWidgets('an error clears the aeroplane, even if tried again at once', (
    tester,
  ) async {
    await show(tester, FlightPhase.flying);
    await tester.pump(const Duration(seconds: 1));
    await show(tester, FlightPhase.parked);
    await tester.pumpAndSettle();
    expect(layer(tester), paintsNothing);
    expect(moving(tester), isFalse);

    await show(tester, FlightPhase.flying);
    await tester.pump(const Duration(milliseconds: 300));
    await show(tester, FlightPhase.parked);
    await tester.pump(const Duration(milliseconds: 50));
    await show(tester, FlightPhase.flying);
    await tester.pump(const Duration(seconds: 3));
    expect(moving(tester), isTrue);
    expect(layer(tester), paints..path());
  });

  testWidgets('stays still with reduced motion, also when switched on late', (
    tester,
  ) async {
    await show(tester, FlightPhase.flying, reduceMotion: true);
    expect(layer(tester), paintsNothing);
    expect(moving(tester), isFalse);

    await show(tester, FlightPhase.flying);
    await tester.pump(const Duration(seconds: 1));
    expect(layer(tester), paints..path());

    await show(tester, FlightPhase.flying, reduceMotion: true);
    await tester.pump();
    expect(layer(tester), paintsNothing);
    expect(moving(tester), isFalse);
  });
}
