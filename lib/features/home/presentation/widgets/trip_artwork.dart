import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/home_models.dart';

/// A flat, drawn scene that stands in for a photo.
///
/// Nothing is decoded or downloaded, and there is no photo licence to manage.
/// Cards use `TripPicture`, which shows a photo instead when there is one.
class TripArtwork extends StatelessWidget {
  const TripArtwork({super.key, required this.scene, this.onHero = false});

  final TripScene scene;

  /// Draws the scene on the hero's own background colour, so there is no
  /// visible edge between the picture and the panel.
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    // Decoration only. The card's text already says where this is.
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ScenePainter(scene, onHero: onHero),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.scene, {required this.onHero});

  final TripScene scene;
  final bool onHero;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    switch (scene) {
      case TripScene.skyline:
        _skyline(canvas, size);
      case TripScene.flight:
        _flight(canvas, size);
      case TripScene.domes:
        onHero ? _heroDomes(canvas, size) : _domes(canvas, size);
      case TripScene.island:
        onHero ? _heroIsland(canvas, size) : _island(canvas, size);
      case TripScene.mountains:
        _mountains(canvas, size);
      case TripScene.desert:
        _desert(canvas, size);
    }
    canvas.restore();
  }

  static Paint _fill(Color color) => Paint()..color = color;

  static void _sky(Canvas canvas, Size size, Color color) =>
      canvas.drawRect(Offset.zero & size, _fill(color));

  void _skyline(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _sky(canvas, size, ArtworkColors.night);
    canvas.drawCircle(
      // On the hero the sun moves right, away from the price and button.
      Offset(w * (onHero ? 0.8 : 0.27), h * 0.62),
      h * 0.24,
      _fill(ArtworkColors.sun),
    );

    // Far buildings: left edge, width and height as a share of the picture.
    const far = [
      (0.00, 0.10, 0.30),
      (0.10, 0.07, 0.42),
      (0.19, 0.10, 0.26),
      (0.36, 0.08, 0.46),
      (0.46, 0.09, 0.34),
      (0.68, 0.09, 0.50),
      (0.79, 0.08, 0.36),
      (0.89, 0.11, 0.44),
    ];
    for (final (left, width, height) in far) {
      canvas.drawRect(
        Rect.fromLTWH(w * left, h * (1 - height), w * width, h * height),
        _fill(ArtworkColors.nightRaised),
      );
    }

    // One tall stepped tower, narrowing towards the top.
    final tower = _fill(ArtworkColors.haze);
    final centre = w * 0.6;
    const steps = [(0.13, 0.34), (0.095, 0.52), (0.06, 0.68), (0.025, 0.80)];
    for (final (width, height) in steps) {
      canvas.drawRect(
        Rect.fromLTWH(
          centre - h * width / 2,
          h * (1 - height),
          h * width,
          h * height,
        ),
        tower,
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(centre - h * 0.006, h * 0.08, h * 0.012, h * 0.2),
      tower,
    );

    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.9, w, h * 0.1),
      _fill(ArtworkColors.deepBlue),
    );
  }

  void _domes(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _sky(canvas, size, ArtworkColors.sand);
    canvas.drawCircle(
      Offset(w * 0.74, h * 0.34),
      h * 0.15,
      _fill(ArtworkColors.sun),
    );
    _mosque(
      canvas,
      centre: w * 0.46,
      ground: h * 0.88,
      unit: h,
      body: ArtworkColors.deepBlue,
      minaret: ArtworkColors.night,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.86, w, h * 0.14),
      _fill(ArtworkColors.night),
    );
  }

  void _heroDomes(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawCircle(
      Offset(w * 0.7, h * 0.72),
      h * 0.46,
      _fill(ArtworkColors.sun),
    );
    // Low hills keep the ground from being a hard line.
    final hills = Path()
      ..moveTo(0, h * 0.82)
      ..quadraticBezierTo(w * 0.22, h * 0.56, w * 0.5, h * 0.84)
      ..quadraticBezierTo(w * 0.8, h * 0.66, w, h * 0.8)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hills, _fill(ArtworkColors.nightRaised));
    _mosque(
      canvas,
      centre: w * 0.7,
      ground: h,
      unit: h * 0.98,
      body: ArtworkColors.deepBlue,
      minaret: ArtworkColors.haze,
    );
  }

  /// A dome on a wide base with a minaret on each side.
  static void _mosque(
    Canvas canvas, {
    required double centre,
    required double ground,
    required double unit,
    required Color body,
    required Color minaret,
  }) {
    void minaretAt(double x, double height) {
      final paint = _fill(minaret);
      final top = ground - unit * height;
      canvas
        ..drawRect(
          Rect.fromLTRB(x - unit * 0.022, top, x + unit * 0.022, ground),
          paint,
        )
        ..drawRect(
          Rect.fromCenter(
            center: Offset(x, top + unit * 0.12),
            width: unit * 0.075,
            height: unit * 0.025,
          ),
          paint,
        )
        ..drawPath(
          Path()
            ..moveTo(x - unit * 0.032, top)
            ..lineTo(x, top - unit * 0.11)
            ..lineTo(x + unit * 0.032, top)
            ..close(),
          paint,
        );
    }

    void domeAt(double x, double roof, double radius) {
      // Starts just below the roof line, so no gap shows between the two.
      final base = roof + 1;
      canvas.drawPath(
        Path()
          ..moveTo(x - radius, base)
          ..cubicTo(
            x - radius * 1.12,
            base - radius * 0.85,
            x - radius * 0.35,
            base - radius * 1.05,
            x,
            base - radius * 1.42,
          )
          ..cubicTo(
            x + radius * 0.35,
            base - radius * 1.05,
            x + radius * 1.12,
            base - radius * 0.85,
            x + radius,
            base,
          )
          ..close(),
        _fill(body),
      );
    }

    minaretAt(centre - unit * 0.42, 0.58);
    minaretAt(centre + unit * 0.42, 0.58);
    final roof = ground - unit * 0.26;
    canvas.drawRect(
      Rect.fromLTRB(centre - unit * 0.34, roof, centre + unit * 0.34, ground),
      _fill(body),
    );
    domeAt(centre, roof, unit * 0.18);
    domeAt(centre - unit * 0.26, roof, unit * 0.075);
    domeAt(centre + unit * 0.26, roof, unit * 0.075);
  }

  void _island(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _sky(canvas, size, ArtworkColors.daySky);
    canvas
      ..drawCircle(
        Offset(w * 0.24, h * 0.3),
        h * 0.13,
        _fill(ArtworkColors.sun),
      )
      ..drawRect(
        Rect.fromLTRB(0, h * 0.62, w, h),
        _fill(ArtworkColors.deepBlue),
      )
      ..drawRect(
        Rect.fromLTRB(0, h * 0.62, w, h * 0.7),
        _fill(ArtworkColors.haze),
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.66, h * 0.92),
          width: h * 1.15,
          height: h * 0.44,
        ),
        _fill(ArtworkColors.sand),
      );

    _palm(
      canvas,
      foot: Offset(w * 0.66, h * 0.76),
      unit: h,
      trunk: ArtworkColors.clay,
    );
  }

  /// Sunset behind a palm, wide enough to fill the hero.
  void _heroIsland(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas
      ..drawCircle(
        Offset(w * 0.72, h * 0.6),
        h * 0.46,
        _fill(ArtworkColors.sun),
      )
      ..drawRect(
        Rect.fromLTRB(0, h * 0.72, w, h),
        _fill(ArtworkColors.nightRaised),
      )
      ..drawRect(
        Rect.fromLTRB(0, h * 0.86, w, h),
        _fill(ArtworkColors.deepBlue),
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.72, h),
          width: h * 1.1,
          height: h * 0.4,
        ),
        _fill(ArtworkColors.sand),
      );
    _palm(
      canvas,
      foot: Offset(w * 0.69, h * 0.86),
      unit: h,
      trunk: ArtworkColors.night,
    );
  }

  /// A plane climbing past the sun, with its trail behind it.
  void _flight(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (!onHero) _sky(canvas, size, ArtworkColors.haze);
    final sun = Offset(w * 0.72, h * 0.62);
    canvas
      ..drawCircle(sun, h * 0.36, _fill(ArtworkColors.sun))
      ..drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 1.5),
          width: w * 1.7,
          height: h * 1.44,
        ),
        _fill(ArtworkColors.deepBlue),
      )
      ..drawLine(
        sun + Offset(-h * 0.62, h * 0.18),
        sun + Offset(-h * 0.2, h * 0.02),
        Paint()
          ..color = ArtworkColors.haze
          ..strokeWidth = h * 0.02
          ..strokeCap = StrokeCap.round,
      )
      ..save()
      ..translate(sun.dx + h * 0.05, sun.dy - h * 0.08)
      ..rotate(-0.36);
    // Seen from the side, nose to the right.
    final body = Path()
      ..moveTo(-h * 0.3, -h * 0.03)
      ..lineTo(h * 0.2, -h * 0.045)
      ..quadraticBezierTo(h * 0.33, -h * 0.03, h * 0.34, h * 0.015)
      ..quadraticBezierTo(h * 0.3, h * 0.045, h * 0.2, h * 0.045)
      ..lineTo(-h * 0.22, h * 0.035)
      ..close();
    final tail = Path()
      ..moveTo(-h * 0.3, -h * 0.02)
      ..lineTo(-h * 0.35, -h * 0.17)
      ..lineTo(-h * 0.27, -h * 0.17)
      ..lineTo(-h * 0.17, -h * 0.03)
      ..close();
    final wing = Path()
      ..moveTo(h * 0.09, h * 0.005)
      ..lineTo(-h * 0.12, h * 0.21)
      ..lineTo(-h * 0.19, h * 0.21)
      ..lineTo(-h * 0.06, h * 0.005)
      ..close();
    canvas
      ..drawPath(tail, _fill(ArtworkColors.haze))
      ..drawPath(body, _fill(ArtworkColors.snow))
      ..drawPath(wing, _fill(ArtworkColors.haze))
      ..restore();
  }

  /// A curved trunk, then leaves fanning out from its top.
  static void _palm(
    Canvas canvas, {
    required Offset foot,
    required double unit,
    required Color trunk,
  }) {
    final h = unit;
    final crown = foot + Offset(h * 0.1, -h * 0.49);
    canvas.drawPath(
      Path()
        ..moveTo(foot.dx, foot.dy)
        ..quadraticBezierTo(foot.dx, foot.dy - h * 0.28, crown.dx, crown.dy),
      Paint()
        ..color = trunk
        ..style = PaintingStyle.stroke
        ..strokeWidth = h * 0.032
        ..strokeCap = StrokeCap.round,
    );
    const leafAngles = [-3.0, -2.45, -1.85, -1.2, -0.6, -0.08];
    for (final angle in leafAngles) {
      final direction = Offset(math.cos(angle), math.sin(angle) * 0.7);
      final tip = crown + direction * h * 0.27 + Offset(0, h * 0.09);
      final middle = crown + direction * h * 0.17;
      canvas.drawPath(
        Path()
          ..moveTo(crown.dx, crown.dy)
          ..quadraticBezierTo(middle.dx, middle.dy - h * 0.07, tip.dx, tip.dy)
          ..quadraticBezierTo(
            middle.dx,
            middle.dy + h * 0.02,
            crown.dx,
            crown.dy,
          )
          ..close(),
        _fill(ArtworkColors.night),
      );
    }
  }

  void _mountains(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _sky(canvas, size, ArtworkColors.haze);
    canvas.drawCircle(
      Offset(w * 0.8, h * 0.28),
      h * 0.12,
      _fill(ArtworkColors.sun),
    );

    void peak(double x, double top, double halfWidth, Color color) {
      final height = h - top;
      canvas.drawPath(
        Path()
          ..moveTo(x - halfWidth, h)
          ..lineTo(x, top)
          ..lineTo(x + halfWidth, h)
          ..close(),
        _fill(color),
      );
      // Snow follows the same slope down, then a jagged lower edge.
      final snow = height * 0.26;
      final edge = halfWidth * snow / height;
      canvas.drawPath(
        Path()
          ..moveTo(x, top)
          ..lineTo(x + edge, top + snow)
          ..lineTo(x + edge * 0.35, top + snow * 0.72)
          ..lineTo(x, top + snow * 1.12)
          ..lineTo(x - edge * 0.4, top + snow * 0.75)
          ..lineTo(x - edge, top + snow)
          ..close(),
        _fill(ArtworkColors.snow),
      );
    }

    peak(w * 0.7, h * 0.38, h * 0.62, ArtworkColors.deepBlue);
    peak(w * 0.36, h * 0.2, h * 0.72, ArtworkColors.nightRaised);
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.86)
        ..quadraticBezierTo(w * 0.4, h * 0.74, w, h * 0.9)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      _fill(ArtworkColors.night),
    );
  }

  void _desert(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _sky(canvas, size, ArtworkColors.sand);
    canvas
      ..drawCircle(
        Offset(w * 0.66, h * 0.44),
        h * 0.2,
        _fill(ArtworkColors.sun),
      )
      ..drawPath(
        Path()
          ..moveTo(0, h * 0.62)
          ..quadraticBezierTo(w * 0.3, h * 0.4, w * 0.62, h * 0.64)
          ..quadraticBezierTo(w * 0.82, h * 0.52, w, h * 0.6)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        _fill(ArtworkColors.clay),
      )
      ..drawPath(
        Path()
          ..moveTo(0, h * 0.86)
          ..quadraticBezierTo(w * 0.52, h * 0.52, w, h * 0.84)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        _fill(ArtworkColors.night),
      );
  }

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) =>
      oldDelegate.scene != scene || oldDelegate.onHero != onHero;
}
