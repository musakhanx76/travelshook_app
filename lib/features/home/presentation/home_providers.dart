import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_hero_slides.dart';
import '../data/mock_home_repository.dart';
import '../data/mock_package_catalogue.dart';
import '../domain/hero_slide.dart';
import '../domain/home_models.dart';
import '../domain/home_repository.dart';
import '../domain/package_builder.dart';

/// The one place that chooses between mock and live content.
final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return MockHomeRepository(
    scenario: HomeMockScenario.parse(const String.fromEnvironment('HOME_MOCK')),
  );
});

/// Loads the home page content.
///
/// Riverpod 3 retries a failed provider by itself. That is turned off here, so
/// the customer sees the error straight away and decides when to try again.
final homeFeedProvider = FutureProvider<HomeFeed>(
  (ref) => ref.watch(homeRepositoryProvider).fetchHome(),
  retry: (retryCount, error) => null,
);

/// The carousel at the top of Home. It ships with the app, so it shows at once
/// and does not depend on the feed loading.
final heroSlidesProvider = Provider<List<HeroSlide>>((ref) => mockHeroSlides);

/// Whether to show legal wording that the company has not approved yet.
///
/// Off unless the app is started with
/// `--dart-define=HOME_DRAFT_NOTICES=true`. Never turn it on for a release.
final showDraftNoticesProvider = Provider<bool>(
  (ref) => const bool.fromEnvironment('HOME_DRAFT_NOTICES'),
);

/// Asks Home to close the search and scroll to the top. The number only counts
/// the requests, so that each one is a change that Home can listen for.
final homeResetProvider = NotifierProvider<HomeReset, int>(HomeReset.new);

class HomeReset extends Notifier<int> {
  @override
  int build() => 0;

  void request() => state++;
}

/// What is typed in the search box.
final homeSearchProvider = NotifierProvider<HomeSearch, String>(HomeSearch.new);

class HomeSearch extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;

  void clear() => state = '';
}

/// The options in the package builder.
final packageCatalogueProvider = Provider<PackageCatalogue>(
  (ref) => mockPackageCatalogue,
);

/// What has been picked in the package builder. Kept in memory while the app is
/// open, so closing the sheet by accident loses nothing.
final packageBuilderProvider =
    NotifierProvider<PackageBuilder, PackageSelection>(PackageBuilder.new);

class PackageBuilder extends Notifier<PackageSelection> {
  @override
  PackageSelection build() => const PackageSelection();

  void startAgain() => state = const PackageSelection();

  void setTripType(TripType value) => state = state.copyWith(tripType: value);

  void setHoliday(String slug) => state = state.copyWith(holidaySlug: slug);

  void setTier(HotelTier value) => state = state.copyWith(tier: value);

  void setTravellers(int value) => state = state.copyWith(travellers: value);

  void setFlight(String? slug) =>
      state = state.copyWith(flightSlug: () => slug);

  void setTransport(String? slug) =>
      state = state.copyWith(transportSlug: () => slug);

  void toggleExtra(String slug) {
    final extras = {...state.extraSlugs};
    if (!extras.remove(slug)) extras.add(slug);
    state = state.copyWith(extraSlugs: extras);
  }

  void setNotes(String value) => state = state.copyWith(notes: value);

  void setHotel(String place, String slug) =>
      _updateStay(place, (stay) => stay.copyWith(hotelSlug: slug));

  /// Also sets the number of rooms to the fewest that hold everyone.
  void setRoom(String place, RoomType type) => _updateStay(
    place,
    (stay) => stay.copyWith(
      roomType: type,
      rooms: (state.travellers / type.sleeps).ceil(),
    ),
  );

  void setRooms(String place, int value) =>
      _updateStay(place, (stay) => stay.copyWith(rooms: value));

  void setNights(String place, int value) =>
      _updateStay(place, (stay) => stay.copyWith(nights: value));

  void _updateStay(String place, StayChoice Function(StayChoice) change) {
    final current = state.stays[place] ?? const StayChoice();
    state = state.copyWith(stays: {...state.stays, place: change(current)});
  }
}

/// The current selection, checked and priced.
final packageQuoteProvider = Provider<PackageQuote>(
  (ref) => PackageQuote(
    ref.watch(packageCatalogueProvider),
    ref.watch(packageBuilderProvider),
  ),
);
