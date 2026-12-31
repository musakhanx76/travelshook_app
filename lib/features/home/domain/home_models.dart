import 'home_link.dart';

/// Which drawn scene stands in for a photo until there are licensed ones.
enum TripScene { skyline, domes, island, mountains, desert, flight }

/// One thing on the home page that can be opened.
sealed class FeaturedItem {
  const FeaturedItem({required this.slug});

  /// Stable, readable ID used in routes, such as `dubai-united-arab-emirates`.
  final String slug;

  HomeLink get link;

  /// Words the search box can match.
  String get searchText;

  /// True when every word typed appears somewhere in [searchText], in any
  /// order. An empty query matches everything.
  bool matches(String query) {
    final text = searchText.toLowerCase();
    return query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .every((word) => text.contains(word));
  }
}

final class Destination extends FeaturedItem {
  const Destination({
    required super.slug,
    required this.name,
    required this.country,
    required this.nights,
    required this.scene,
    this.imageAsset,
    this.fromPence,
  });

  final String name;
  final String country;
  final int nights;
  final TripScene scene;

  /// A photo in the app's assets. The drawn [scene] is used while this is null.
  final String? imageAsset;

  /// Lowest price per person, or null when it is not known.
  final int? fromPence;

  @override
  HomeLink get link => DestinationLink(slug);

  @override
  String get searchText => '$name $country holiday top destination';
}

final class UmrahPackage extends FeaturedItem {
  const UmrahPackage({
    required super.slug,
    required this.title,
    required this.hotelStars,
    required this.makkahNights,
    required this.madinahNights,
    this.mealBasis,
    this.fromPence,
  });

  final String title;
  final int hotelStars;
  final int makkahNights;
  final int madinahNights;

  /// The meals included, in words, such as "Bed & Breakfast". The card leaves the
  /// line out when this is null or blank.
  final String? mealBasis;
  final int? fromPence;

  int get nights => makkahNights + madinahNights;

  @override
  HomeLink get link => UmrahPackageLink(slug);

  @override
  String get searchText =>
      '$title $hotelStars star hajj umrah makkah madinah saudi arabia';
}

final class Deal extends FeaturedItem {
  const Deal({
    required super.slug,
    required this.title,
    required this.country,
    required this.departureCity,
    required this.nights,
    required this.scene,
    this.imageAsset,
    this.pricePence,
    this.previousPricePence,
  });

  final String title;
  final String country;
  final String departureCity;
  final int nights;
  final TripScene scene;

  /// A photo in the app's assets. The drawn [scene] is used while this is null.
  final String? imageAsset;

  final int? pricePence;
  final int? previousPricePence;

  /// The amount saved, worked out from the two prices so it cannot disagree
  /// with them. Null when there is no real saving to show.
  int? get savingPence {
    final now = pricePence;
    final before = previousPricePence;
    if (now == null || before == null || now <= 0 || before <= now) return null;
    return before - now;
  }

  @override
  HomeLink get link => DealLink(slug);

  @override
  String get searchText => '$title $country $departureCity deal holiday';
}

final class FlightFare extends FeaturedItem {
  const FlightFare({
    required super.slug,
    required this.origin,
    required this.destination,
    required this.country,
    this.returnPence,
  });

  final String origin;
  final String destination;
  final String country;

  /// Lowest return fare per person, or null when it is not known.
  final int? returnPence;

  @override
  HomeLink get link => FlightLink(slug);

  @override
  String get searchText => '$origin $destination $country flight flights';
}

/// Everything the home page shows.
class HomeFeed {
  const HomeFeed({
    this.destinations = const [],
    this.umrahPackages = const [],
    this.deals = const [],
    this.flights = const [],
  });

  final List<Destination> destinations;
  final List<UmrahPackage> umrahPackages;
  final List<Deal> deals;
  final List<FlightFare> flights;

  int get itemCount =>
      destinations.length +
      umrahPackages.length +
      deals.length +
      flights.length;

  bool get isEmpty => itemCount == 0;

  /// The same feed with only the items that match [query].
  HomeFeed matching(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return this;
    List<T> keep<T extends FeaturedItem>(List<T> items) => [
      for (final item in items)
        if (item.matches(trimmed)) item,
    ];
    return HomeFeed(
      destinations: keep(destinations),
      umrahPackages: keep(umrahPackages),
      deals: keep(deals),
      flights: keep(flights),
    );
  }
}
