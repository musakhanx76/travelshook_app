import '../domain/package_builder.dart';
import 'mock_home_repository.dart';

/// Made-up options for the package builder. Hotels and prices are not real.
///
/// Transport and extra names are assumed, because the signed-in customer portal
/// has not been seen. "VIP private Makkah Madinah transport", "Visa processing"
/// and "Ziyarah tour" follow the public website.
final PackageCatalogue mockPackageCatalogue = PackageCatalogue(
  umrahPlaces: const [
    StayPlace(
      slug: 'makkah',
      name: 'Makkah',
      arrivalCity: 'Jeddah',
      defaultNights: 4,
    ),
    StayPlace(
      slug: 'madinah',
      name: 'Madinah',
      arrivalCity: 'Jeddah',
      defaultNights: 3,
    ),
  ],
  holidayPlaces: const [
    StayPlace(
      slug: 'dubai-united-arab-emirates',
      name: 'Dubai',
      arrivalCity: 'Dubai',
      defaultNights: 4,
    ),
    StayPlace(
      slug: 'istanbul-turkey',
      name: 'Istanbul',
      arrivalCity: 'Istanbul',
      defaultNights: 3,
    ),
  ],
  hotels: [
    for (final (place, name) in const [
      ('makkah', 'Makkah'),
      ('madinah', 'Madinah'),
      ('dubai-united-arab-emirates', 'Dubai'),
      ('istanbul-turkey', 'Istanbul'),
    ])
      for (final tier in HotelTier.values) ...[
        _hotel(place, name, tier, 'A', BillingBasis.perRoom),
        _hotel(place, name, tier, 'B', BillingBasis.perPerson),
      ],
  ],
  // The same fares as the "Flights from the UK" section.
  flights: MockHomeRepository.sampleFeed.flights,
  transport: const [
    AddOn(
      slug: 'vip-private-transport',
      label: 'VIP private Makkah Madinah transport',
      basis: BillingBasis.perBooking,
      trips: {TripType.umrah},
      pence: 22000,
    ),
    AddOn(
      slug: 'shared-coach',
      label: 'Shared coach between Makkah and Madinah',
      basis: BillingBasis.perPerson,
      trips: {TripType.umrah},
      pence: 4500,
    ),
    AddOn(
      slug: 'high-speed-train',
      label: 'High-speed train between Makkah and Madinah',
      basis: BillingBasis.perPerson,
      trips: {TripType.umrah},
    ),
    AddOn(
      slug: 'private-car-with-driver',
      label: 'Private car with driver',
      basis: BillingBasis.perBooking,
      trips: {TripType.holiday},
      pence: 18000,
    ),
    AddOn(
      slug: 'shared-sightseeing-coach',
      label: 'Shared sightseeing coach',
      basis: BillingBasis.perPerson,
      trips: {TripType.holiday},
      pence: 3500,
    ),
  ],
  extras: const [
    AddOn(
      slug: 'visa-processing',
      label: 'Visa processing',
      basis: BillingBasis.perPerson,
      trips: {TripType.umrah, TripType.holiday, TripType.flightOnly},
      pence: 12000,
    ),
    AddOn(
      slug: 'extra-luggage',
      label: 'Extra luggage',
      basis: BillingBasis.perPerson,
      trips: {TripType.umrah, TripType.holiday, TripType.flightOnly},
      pence: 4000,
      needsFlight: true,
    ),
    AddOn(
      slug: 'airport-transfers',
      label: 'Airport transfers',
      basis: BillingBasis.perBooking,
      trips: {TripType.umrah, TripType.holiday, TripType.flightOnly},
      pence: 6000,
    ),
    AddOn(
      slug: 'ziyarah-tour',
      label: 'Ziyarah tour',
      basis: BillingBasis.perPerson,
      trips: {TripType.umrah},
    ),
  ],
);

/// Pounds for one night, in the order of [RoomType.values].
const Map<(HotelTier, BillingBasis), List<int?>> _nightlyPounds = {
  (HotelTier.three, BillingBasis.perRoom): [45, 55, 70, 85, null],
  (HotelTier.four, BillingBasis.perRoom): [80, 95, 120, 145, 210],
  (HotelTier.five, BillingBasis.perRoom): [150, 180, 225, 270, 390],
  (HotelTier.three, BillingBasis.perPerson): [45, 28, 24, 22, null],
  (HotelTier.four, BillingBasis.perPerson): [80, 48, 40, 36, 42],
  (HotelTier.five, BillingBasis.perPerson): [150, 90, 75, 68, null],
};

HotelOption _hotel(
  String place,
  String name,
  HotelTier tier,
  String letter,
  BillingBasis basis,
) {
  final pounds = _nightlyPounds[(tier, basis)]!;
  return HotelOption(
    slug: '$place-${tier.stars}-star-${letter.toLowerCase()}',
    name: '$name sample hotel $letter',
    placeSlug: place,
    tier: tier,
    rooms: [
      for (final type in RoomType.values)
        RoomRate(
          type: type,
          basis: basis,
          nightlyPence: switch (pounds[type.index]) {
            null => null,
            final value => value * 100,
          },
        ),
    ],
  );
}
