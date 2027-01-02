import 'package:flutter_test/flutter_test.dart';
import 'package:travelshook_app/features/home/data/mock_package_catalogue.dart';
import 'package:travelshook_app/features/home/domain/package_builder.dart';

/// Round numbers, so the sums below can be checked by eye.
const _catalogue = PackageCatalogue(
  umrahPlaces: [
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
  holidayPlaces: [
    StayPlace(
      slug: 'dubai',
      name: 'Dubai',
      arrivalCity: 'Dubai',
      defaultNights: 4,
    ),
  ],
  hotels: [
    HotelOption(
      slug: 'room-priced',
      name: 'Room priced',
      placeSlug: 'makkah',
      tier: HotelTier.three,
      rooms: [
        RoomRate(
          type: RoomType.quad,
          basis: BillingBasis.perRoom,
          nightlyPence: 10000,
        ),
        RoomRate(
          type: RoomType.double,
          basis: BillingBasis.perRoom,
          nightlyPence: 0,
        ),
      ],
    ),
    HotelOption(
      slug: 'person-priced',
      name: 'Person priced',
      placeSlug: 'madinah',
      tier: HotelTier.three,
      rooms: [
        RoomRate(
          type: RoomType.quad,
          basis: BillingBasis.perPerson,
          nightlyPence: 2000,
        ),
      ],
    ),
  ],
  flights: [],
  transport: [
    AddOn(
      slug: 'car',
      label: 'Car',
      basis: BillingBasis.perBooking,
      trips: {TripType.umrah},
      pence: 5000,
    ),
  ],
  extras: [
    AddOn(
      slug: 'visa',
      label: 'Visa',
      basis: BillingBasis.perPerson,
      trips: {TripType.umrah},
      pence: 1000,
    ),
    AddOn(
      slug: 'tour',
      label: 'Tour',
      basis: BillingBasis.perPerson,
      trips: {TripType.umrah},
    ),
  ],
);

PackageSelection _umrah({
  int travellers = 4,
  int rooms = 1,
  RoomType makkahRoom = RoomType.quad,
  Set<String> extras = const {},
}) => PackageSelection(
  travellers: travellers,
  stays: {
    'makkah': StayChoice(
      hotelSlug: 'room-priced',
      roomType: makkahRoom,
      rooms: rooms,
    ),
    'madinah': StayChoice(
      hotelSlug: 'person-priced',
      roomType: RoomType.quad,
      rooms: rooms,
    ),
  },
  extraSlugs: extras,
);

QuoteLine _line(PackageQuote quote, String slug) =>
    quote.lines.singleWhere((line) => line.slug == slug);

void main() {
  test('a price per room is not multiplied by travellers', () {
    for (final travellers in [1, 4, 9]) {
      final quote = PackageQuote(_catalogue, _umrah(travellers: travellers));
      // £100 × 1 room × 4 nights.
      expect(_line(quote, 'room-priced').totalPence, 40000);
    }
    final two = PackageQuote(_catalogue, _umrah(travellers: 8, rooms: 2));
    expect(_line(two, 'room-priced').totalPence, 80000);
  });

  test('a price per person is not multiplied by rooms', () {
    // £20 × 4 travellers × 3 nights.
    expect(
      _line(PackageQuote(_catalogue, _umrah()), 'person-priced').totalPence,
      24000,
    );
    expect(
      _line(
        PackageQuote(_catalogue, _umrah(rooms: 2)),
        'person-priced',
      ).totalPence,
      24000,
    );
  });

  test('the total adds every line, and add-ons follow their own basis', () {
    final quote = PackageQuote(
      _catalogue,
      _umrah(extras: {'visa'}).copyWith(transportSlug: () => 'car'),
    );
    expect(_line(quote, 'car').totalPence, 5000);
    expect(_line(quote, 'visa').totalPence, 4000);
    expect(quote.knownPence, 40000 + 24000 + 5000 + 4000);
    expect(quote.totalState, TotalState.complete);
    expect(
      _line(quote, 'room-priced').workings,
      '£100 per room, per night × 1 room × 4 nights',
    );
  });

  test('a missing or zero price makes the total provisional', () {
    final missing = PackageQuote(_catalogue, _umrah(extras: {'tour'}));
    expect(_line(missing, 'tour').totalPence, isNull);
    expect(missing.knownPence, 64000);
    expect(missing.totalState, TotalState.provisional);

    final zero = PackageQuote(
      _catalogue,
      _umrah(travellers: 2, makkahRoom: RoomType.double),
    );
    final line = _line(zero, 'room-priced');
    expect(line.totalPence, isNull);
    expect(line.workings, isNot(contains('£')));
    expect(zero.totalState, TotalState.provisional);
  });

  test('warns when travellers and beds do not match', () {
    final fits = PackageQuote(_catalogue, _umrah());
    expect(fits.stays.map((stay) => stay.warning), everyElement(isNull));

    final tooMany = PackageQuote(_catalogue, _umrah(travellers: 5));
    expect(tooMany.stays.first.occupancy, Occupancy.tooMany);
    expect(tooMany.stays.first.roomsNeeded, 2);
    expect(tooMany.stays.first.warning, contains('sleeps 4'));
    expect(tooMany.totalState, TotalState.provisional);

    // Spare beds change a sharing price, but not the price of a whole room.
    final spare = PackageQuote(_catalogue, _umrah(travellers: 3));
    expect(spare.stays.first.warning, contains('whole room'));
    expect(spare.stays.first.makesTotalProvisional, isFalse);
    expect(spare.stays.last.makesTotalProvisional, isTrue);
  });

  test('Flight only ignores hotels but keeps them for later', () {
    final selection = _umrah().copyWith(tripType: TripType.flightOnly);
    final quote = PackageQuote(_catalogue, selection);
    expect(quote.stays, isEmpty);
    expect(quote.lines, isEmpty);
    expect(quote.missing, ['flight']);

    final back = PackageQuote(
      _catalogue,
      selection.copyWith(tripType: TripType.umrah),
    );
    expect(back.lines, hasLength(2));
  });

  test('an unfinished selection cannot become a draft', () {
    final quote = PackageQuote(_catalogue, const PackageSelection());
    expect(quote.missing, ['Makkah hotel', 'Madinah hotel']);
    expect(quote.totalState, TotalState.empty);
    expect(quote.toDraft, throwsStateError);
  });

  test('the draft carries slugs, billing basis and the state of the total', () {
    final draft = PackageQuote(
      _catalogue,
      _umrah(extras: {'tour'}).copyWith(notes: '  Ground floor '),
    ).toDraft();
    expect(draft.tripType, TripType.umrah);
    expect(draft.stays.map((stay) => stay.hotelSlug), [
      'room-priced',
      'person-priced',
    ]);
    expect(draft.stays.map((stay) => stay.basis), [
      BillingBasis.perRoom,
      BillingBasis.perPerson,
    ]);
    expect(draft.extraSlugs, ['tour']);
    expect(draft.notes, 'Ground floor');
    expect(draft.knownTotalPence, 64000);
    expect(draft.totalState, TotalState.provisional);
  });

  group('sample options', () {
    test('every place has both ways of pricing at every standard', () {
      final places = [
        ...mockPackageCatalogue.umrahPlaces,
        ...mockPackageCatalogue.holidayPlaces,
      ];
      for (final place in places) {
        for (final tier in HotelTier.values) {
          final hotels = mockPackageCatalogue.hotels.where(
            (hotel) => hotel.placeSlug == place.slug && hotel.tier == tier,
          );
          expect(
            {for (final hotel in hotels) hotel.rooms.first.basis},
            {BillingBasis.perRoom, BillingBasis.perPerson},
            reason: '${place.name} ${tier.label}',
          );
        }
        expect(
          mockPackageCatalogue.flights.map((fare) => fare.destination),
          contains(place.arrivalCity),
        );
      }
    });

    test('slugs are unique', () {
      final slugs = [
        for (final hotel in mockPackageCatalogue.hotels) hotel.slug,
        for (final option in mockPackageCatalogue.transport) option.slug,
        for (final option in mockPackageCatalogue.extras) option.slug,
      ];
      expect(slugs.toSet(), hasLength(slugs.length));
    });
  });
}
