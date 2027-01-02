import '../domain/home_models.dart';
import '../domain/home_repository.dart';

/// Which situation the mock should act out.
///
/// Pick one when starting the app, for example:
/// `flutter run --dart-define=HOME_MOCK=offline`
enum HomeMockScenario {
  normal,
  slow,
  empty,
  error,
  offline;

  static HomeMockScenario parse(String name) =>
      values.asNameMap()[name] ?? normal;
}

/// Made-up content for building the home page. None of these prices are real.
class MockHomeRepository implements HomeRepository {
  const MockHomeRepository({
    this.scenario = HomeMockScenario.normal,
    this.delay = const Duration(milliseconds: 700),
  });

  final HomeMockScenario scenario;
  final Duration delay;

  @override
  Future<HomeFeed> fetchHome() async {
    await Future<void>.delayed(
      scenario == HomeMockScenario.slow ? delay * 8 : delay,
    );
    return switch (scenario) {
      HomeMockScenario.normal || HomeMockScenario.slow => sampleFeed,
      HomeMockScenario.empty => const HomeFeed(),
      HomeMockScenario.error => throw Exception('Mock server error'),
      HomeMockScenario.offline => throw const HomeOfflineException(),
    };
  }

  static const HomeFeed sampleFeed = HomeFeed(
    destinations: [
      Destination(
        slug: 'dubai-united-arab-emirates',
        name: 'Dubai',
        country: 'United Arab Emirates',
        nights: 4,
        scene: TripScene.skyline,
        fromPence: 41500,
      ),
      Destination(
        slug: 'istanbul-turkey',
        name: 'Istanbul',
        country: 'Turkey',
        nights: 3,
        scene: TripScene.domes,
        fromPence: 28900,
      ),
      Destination(
        slug: 'maldives',
        name: 'Maldives',
        country: 'Indian Ocean',
        nights: 7,
        scene: TripScene.island,
        fromPence: 114900,
      ),
      Destination(
        slug: 'marrakech-morocco',
        name: 'Marrakech',
        country: 'Morocco',
        nights: 4,
        scene: TripScene.desert,
        fromPence: 26500,
      ),
      // No price on purpose, to show how a missing one looks.
      Destination(
        slug: 'hunza-valley-pakistan',
        name: 'Hunza Valley',
        country: 'Pakistan',
        nights: 8,
        scene: TripScene.mountains,
      ),
    ],
    umrahPackages: [
      UmrahPackage(
        slug: '10-nights-4-star-umrah-package',
        title: '10 nights 4 star Umrah package',
        hotelStars: 4,
        makkahNights: 6,
        madinahNights: 4,
        mealBasis: 'Bed & Breakfast',
        fromPence: 109500,
      ),
      UmrahPackage(
        slug: '7-nights-3-star-umrah-package',
        title: '7 nights 3 star Umrah package',
        hotelStars: 3,
        makkahNights: 4,
        madinahNights: 3,
        mealBasis: 'Bed & Breakfast',
        fromPence: 74500,
      ),
      UmrahPackage(
        slug: '14-nights-5-star-ramadan-umrah-package',
        title: '14 nights 5 star Ramadan Umrah package',
        hotelStars: 5,
        makkahNights: 9,
        madinahNights: 5,
        mealBasis: 'Bed & Breakfast',
      ),
    ],
    deals: [
      Deal(
        slug: 'baku-winter-city-break',
        title: 'Baku winter city break',
        country: 'Azerbaijan',
        departureCity: 'London',
        nights: 4,
        scene: TripScene.skyline,
        pricePence: 34900,
        previousPricePence: 39900,
      ),
      Deal(
        slug: 'antalya-summer-beach-holiday',
        title: 'Antalya summer beach holiday',
        country: 'Turkey',
        departureCity: 'Manchester',
        nights: 7,
        scene: TripScene.island,
        pricePence: 47900,
        previousPricePence: 52900,
      ),
      Deal(
        slug: 'cape-town-table-mountain-escape',
        title: 'Cape Town and Table Mountain',
        country: 'South Africa',
        departureCity: 'Birmingham',
        nights: 6,
        scene: TripScene.mountains,
        pricePence: 89900,
        previousPricePence: 94900,
      ),
    ],
    flights: [
      FlightFare(
        slug: 'london-heathrow-to-jeddah',
        origin: 'London Heathrow',
        destination: 'Jeddah',
        country: 'Saudi Arabia',
        returnPence: 43900,
      ),
      FlightFare(
        slug: 'manchester-to-islamabad',
        origin: 'Manchester',
        destination: 'Islamabad',
        country: 'Pakistan',
        returnPence: 52500,
      ),
      FlightFare(
        slug: 'birmingham-to-dubai',
        origin: 'Birmingham',
        destination: 'Dubai',
        country: 'United Arab Emirates',
        returnPence: 32900,
      ),
      FlightFare(
        slug: 'london-gatwick-to-istanbul',
        origin: 'London Gatwick',
        destination: 'Istanbul',
        country: 'Turkey',
        returnPence: 15900,
      ),
    ],
  );
}
