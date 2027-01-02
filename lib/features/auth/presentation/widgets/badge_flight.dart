import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

enum FlightPhase {
  /// The badge as it is, standing still.
  parked,

  /// The aeroplane circles the badge.
  flying,

  /// The aeroplane slows down and stays where it stops.
  landed,
}

/// The Travelshook badge. While [phase] is [FlightPhase.flying], the small
/// aeroplane on its left side takes off and follows the badge's outer ring.
///
/// It only shows a phase. It never decides when something is finished, so a
/// dropped frame cannot hold up sign-in. With reduced motion it is a still
/// picture, and the screen has to show progress some other way.
class BadgeFlight extends StatefulWidget {
  const BadgeFlight({super.key, required this.phase});

  final FlightPhase phase;

  static const double size = 128;

  /// One time around the badge.
  static const Duration lap = Duration(milliseconds: 2600);

  /// From full speed to a stop.
  static const Duration landing = Duration(milliseconds: 450);

  @override
  State<BadgeFlight> createState() => _BadgeFlightState();
}

class _BadgeFlightState extends State<BadgeFlight>
    with TickerProviderStateMixin {
  static const double _cruise = 1000 / 2600;

  /// How far the aeroplane has flown, in laps.
  late final _distance = AnimationController.unbounded(vsync: this);

  /// 0 leaves the badge untouched. 1 shows the flying aeroplane.
  late final _opacity =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 200),
      )..addStatusListener((status) {
        if (status.isDismissed) _distance.value = 0;
      });

  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion == _reduceMotion) return;
    _reduceMotion = reduceMotion;
    if (reduceMotion) {
      _opacity.value = 0;
    } else if (widget.phase == FlightPhase.flying) {
      _takeOff();
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.phase == FlightPhase.flying) _takeOff();
  }

  @override
  void didUpdateWidget(BadgeFlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.phase == oldWidget.phase || _reduceMotion) return;
    switch (widget.phase) {
      case FlightPhase.flying:
        _takeOff();
      case FlightPhase.landed:
        _distance.animateWith(
          _Glide(
            from: _distance.value,
            startSpeed: _distance.velocity,
            endSpeed: 0,
            seconds: BadgeFlight.landing.inMilliseconds / 1000,
          ),
        );
      case FlightPhase.parked:
        _opacity.reverse();
    }
  }

  void _takeOff() {
    _distance.value = 0;
    // At distance 0 the drawn aeroplane covers the one in the picture exactly,
    // so showing it at once is not visible.
    _opacity.value = 1;
    _distance.animateWith(
      _Glide(from: 0, startSpeed: 0, endSpeed: _cruise, seconds: 0.5),
    );
  }

  @override
  void dispose() {
    _distance.dispose();
    _opacity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pixels = BadgeFlight.size * MediaQuery.devicePixelRatioOf(context);
    return SizedBox.square(
      dimension: BadgeFlight.size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/travelshook_badge.png',
            cacheWidth: math.min(pixels.round(), 512),
            filterQuality: FilterQuality.medium,
            semanticLabel: 'Travelshook',
          ),
          // The painter listens to the controllers itself. Each frame redraws
          // this small layer only: nothing is rebuilt, and the picture below is
          // not drawn again.
          RepaintBoundary(
            child: CustomPaint(painter: _FlightPainter(_distance, _opacity)),
          ),
        ],
      ),
    );
  }
}

/// Changes speed evenly for [seconds], then holds it. Used for take-off and for
/// landing, so the aeroplane never jumps to a new speed.
class _Glide extends Simulation {
  _Glide({
    required this.from,
    required this.startSpeed,
    required this.endSpeed,
    required this.seconds,
  });

  final double from;
  final double startSpeed;
  final double endSpeed;
  final double seconds;

  @override
  double x(double time) {
    final t = math.min(time, seconds);
    return from +
        startSpeed * t +
        (endSpeed - startSpeed) * t * t / (2 * seconds) +
        endSpeed * (time - t);
  }

  @override
  double dx(double time) =>
      startSpeed + (endSpeed - startSpeed) * math.min(time, seconds) / seconds;

  @override
  bool isDone(double time) => endSpeed == 0 && time >= seconds;
}

/// Lengths are shares of the badge's radius, measured on the logo file.
class _FlightPainter extends CustomPainter {
  _FlightPainter(this.distance, this.opacity)
    : super(repaint: Listenable.merge([distance, opacity]));

  final Animation<double> distance;
  final Animation<double> opacity;

  /// Where the aeroplane sits in the logo. It already points clockwise.
  static const double _homeAngle = 170.55 * math.pi / 180;
  static const double _homeRadius = 0.790;
  static const double _homeLength = 0.155;

  static const double _ringRadius = 0.995;
  static const double _flyingLength = 0.30;

  /// The share of a lap it takes to climb from the logo to the ring.
  static const double _climb = 0.10;

  static double _height(double laps) =>
      Curves.easeInOut.transform((laps / _climb).clamp(0, 1));

  static double _radius(double laps) =>
      _homeRadius + (_ringRadius - _homeRadius) * _height(laps);

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = opacity.value;
    if (alpha == 0) return;
    final laps = distance.value;
    final unit = size.width / 2;
    canvas.translate(unit, unit);
    canvas.scale(unit);

    // Cover the aeroplane in the picture while it is away.
    final cover = ArtworkColors.sun.withValues(alpha: alpha);
    _draw(canvas, 0, _homeLength, fill: cover, edge: cover, edgeWidth: 0.08);

    final height = _height(laps);
    _draw(
      canvas,
      laps,
      _homeLength + (_flyingLength - _homeLength) * height,
      // Blue with a white edge, like the lettering on the badge, so it shows up
      // on the orange, on a white page and on a dark one.
      fill: Color.lerp(
        ArtworkColors.snow,
        ArtworkColors.deepBlue,
        height,
      )!.withValues(alpha: alpha),
      edge: ArtworkColors.snow.withValues(alpha: alpha),
      edgeWidth: 0.16 * height,
    );
  }

  void _draw(
    Canvas canvas,
    double laps,
    double length, {
    required Color fill,
    required Color edge,
    required double edgeWidth,
  }) {
    final angle = _homeAngle + laps * 2 * math.pi;
    final radius = _radius(laps);
    // Turn the nose slightly outwards while climbing.
    const step = 0.002;
    final climbRate =
        (_radius(laps + step) - _radius(laps)) / (step * 2 * math.pi);
    canvas
      ..save()
      ..translate(radius * math.cos(angle), radius * math.sin(angle))
      ..rotate(angle + math.pi / 2 - math.atan2(climbRate, radius))
      ..scale(length);
    if (edgeWidth > 0) {
      canvas.drawPath(
        _plane,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = edgeWidth
          ..color = edge,
      );
    }
    canvas
      ..drawPath(_plane, Paint()..color = fill)
      ..restore();
  }

  @override
  bool shouldRepaint(_FlightPainter oldDelegate) =>
      distance != oldDelegate.distance || opacity != oldDelegate.opacity;

  /// Traced from the logo. One unit long, with the nose pointing right.
  static final Path _plane = Path()
    ..addPolygon(const [
      Offset(0.558, -0.013),
      Offset(0.550, 0.034),
      Offset(0.500, 0.079),
      Offset(0.383, 0.100),
      Offset(0.217, 0.095),
      Offset(-0.046, 0.413),
      Offset(-0.079, 0.431),
      Offset(-0.133, 0.433),
      Offset(-0.167, 0.422),
      Offset(-0.175, 0.396),
      Offset(-0.039, 0.092),
      Offset(-0.239, 0.081),
      Offset(-0.342, 0.195),
      Offset(-0.431, 0.191),
      Offset(-0.431, 0.120),
      Offset(-0.397, -0.006),
      Offset(-0.442, -0.156),
      Offset(-0.424, -0.195),
      Offset(-0.375, -0.198),
      Offset(-0.320, -0.177),
      Offset(-0.246, -0.087),
      Offset(-0.036, -0.092),
      Offset(-0.174, -0.396),
      Offset(-0.150, -0.433),
      Offset(-0.090, -0.435),
      Offset(-0.052, -0.416),
      Offset(0.209, -0.097),
      Offset(0.400, -0.100),
      Offset(0.481, -0.086),
      Offset(0.530, -0.059),
    ], true);
}
