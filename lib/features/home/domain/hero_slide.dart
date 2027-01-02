import 'home_link.dart';
import 'home_models.dart';

/// One slide in the carousel at the top of Home.
class HeroSlide {
  const HeroSlide({
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.callToAction,
    required this.link,
    required this.scene,
    this.points = const [],
    this.fromPence,
  });

  final String slug;
  final String title;
  final String subtitle;

  /// Short facts shown with ticks, such as what a package includes.
  final List<String> points;

  final String callToAction;

  /// Where the button goes.
  final HomeLink link;

  final TripScene scene;

  /// Lowest price per person, or null when it is not known.
  final int? fromPence;
}
