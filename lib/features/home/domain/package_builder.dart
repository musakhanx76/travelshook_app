import '../../../core/format/money.dart';
import 'home_models.dart';

enum TripType {
  umrah('Umrah package', 'umrah-package'),
  holiday('Holidays tour', 'holidays-tour'),
  flightOnly('Flight only', 'flight-only');

  const TripType(this.label, this.slug);

  final String label;
  final String slug;

  bool get needsHotel => this != flightOnly;
}

enum HotelTier {
  three(3),
  four(4),
  five(5);

  const HotelTier(this.stars);

  final int stars;

  String get label => '$stars star';
}

/// What one price pays for. Every price in the builder carries one of these, so
/// a price can never be multiplied by the wrong number.
enum BillingBasis {
  perPerson('per person'),
  perRoom('per room'),
  perBooking('per booking');

  const BillingBasis(this.label);

  final String label;
}

/// The spaces inside the brackets do not break, so "(3 sharing)" stays on one
/// line.
enum RoomType {
  single('Single room (1\u00A0person)', 'single-room', 1),
  double('Double or twin room (2\u00A0sharing)', 'double-twin-room', 2),
  triple('Triple room (3\u00A0sharing)', 'triple-room', 3),
  quad('Quad room (4\u00A0sharing)', 'quad-room', 4),
  family('Family room or suite (up\u00A0to\u00A05)', 'family-suite', 5);

  const RoomType(this.label, this.slug, this.sleeps);

  final String label;
  final String slug;

  /// How many people one room holds.
  final int sleeps;
}

/// The price of one room type in one hotel.
class RoomRate {
  const RoomRate({required this.type, required this.basis, this.nightlyPence});

  final RoomType type;
  final BillingBasis basis;

  /// Price for one night, or null when it is not known.
  final int? nightlyPence;
}

class HotelOption {
  const HotelOption({
    required this.slug,
    required this.name,
    required this.placeSlug,
    required this.tier,
    required this.rooms,
  });

  final String slug;
  final String name;
  final String placeSlug;
  final HotelTier tier;
  final List<RoomRate> rooms;
}

/// Somewhere to stay. Umrah has two of these and a holiday has one.
class StayPlace {
  const StayPlace({
    required this.slug,
    required this.name,
    required this.arrivalCity,
    required this.defaultNights,
  });

  final String slug;
  final String name;

  /// Where flights for this place land. Makkah has no airport, for example.
  final String arrivalCity;
  final int defaultNights;
}

/// A transport choice or an extra.
class AddOn {
  const AddOn({
    required this.slug,
    required this.label,
    required this.basis,
    required this.trips,
    this.pence,
    this.needsFlight = false,
  });

  final String slug;
  final String label;
  final BillingBasis basis;

  /// The trip types that offer it.
  final Set<TripType> trips;
  final int? pence;

  /// Only offered with a flight, such as extra luggage.
  final bool needsFlight;
}

/// Everything the builder can offer.
class PackageCatalogue {
  const PackageCatalogue({
    required this.umrahPlaces,
    required this.holidayPlaces,
    required this.hotels,
    required this.flights,
    required this.transport,
    required this.extras,
  });

  final List<StayPlace> umrahPlaces;
  final List<StayPlace> holidayPlaces;
  final List<HotelOption> hotels;
  final List<FlightFare> flights;
  final List<AddOn> transport;
  final List<AddOn> extras;
}

/// What has been picked for one place.
class StayChoice {
  const StayChoice({
    this.hotelSlug,
    this.roomType,
    this.nights,
    this.rooms = 1,
  });

  final String? hotelSlug;
  final RoomType? roomType;

  /// Null until changed, which means the place's default.
  final int? nights;
  final int rooms;

  StayChoice copyWith({
    String? hotelSlug,
    RoomType? roomType,
    int? nights,
    int? rooms,
  }) => StayChoice(
    hotelSlug: hotelSlug ?? this.hotelSlug,
    roomType: roomType ?? this.roomType,
    nights: nights ?? this.nights,
    rooms: rooms ?? this.rooms,
  );
}

/// Everything picked so far.
///
/// Choices that do not fit the current trip type stay here but are ignored, so
/// switching to "Flight only" and back does not lose the hotels.
class PackageSelection {
  const PackageSelection({
    this.tripType = TripType.umrah,
    this.holidaySlug,
    this.travellers = 2,
    this.tier = HotelTier.three,
    this.stays = const {},
    this.flightSlug,
    this.transportSlug,
    this.extraSlugs = const {},
    this.notes = '',
  });

  static const int maxTravellers = 9;
  static const int maxRooms = 9;
  static const int maxNights = 30;
  static const int maxNotesLength = 500;

  final TripType tripType;

  /// The chosen holiday place. Null means the first one.
  final String? holidaySlug;
  final int travellers;
  final HotelTier tier;

  /// Choices by [StayPlace.slug].
  final Map<String, StayChoice> stays;
  final String? flightSlug;
  final String? transportSlug;
  final Set<String> extraSlugs;
  final String notes;

  /// [flightSlug] and [transportSlug] are functions so that "none" can be told
  /// apart from "not changed": `flightSlug: () => null` clears the flight.
  PackageSelection copyWith({
    TripType? tripType,
    String? holidaySlug,
    int? travellers,
    HotelTier? tier,
    Map<String, StayChoice>? stays,
    String? Function()? flightSlug,
    String? Function()? transportSlug,
    Set<String>? extraSlugs,
    String? notes,
  }) => PackageSelection(
    tripType: tripType ?? this.tripType,
    holidaySlug: holidaySlug ?? this.holidaySlug,
    travellers: travellers ?? this.travellers,
    tier: tier ?? this.tier,
    stays: stays ?? this.stays,
    flightSlug: flightSlug == null ? this.flightSlug : flightSlug(),
    transportSlug: transportSlug == null ? this.transportSlug : transportSlug(),
    extraSlugs: extraSlugs ?? this.extraSlugs,
    notes: notes ?? this.notes,
  );
}

/// How the number of travellers compares with the beds in the chosen rooms.
enum Occupancy { exact, spareBeds, tooMany }

/// One place, with the options that fit the current selection.
class StayQuote {
  const StayQuote({
    required this.place,
    required this.hotels,
    required this.hotel,
    required this.rate,
    required this.rooms,
    required this.nights,
    required this.travellers,
  });

  final StayPlace place;

  /// Hotels to choose from, already filtered by tier.
  final List<HotelOption> hotels;
  final HotelOption? hotel;
  final RoomRate? rate;
  final int rooms;
  final int nights;
  final int travellers;

  int get capacity => (rate?.type.sleeps ?? 0) * rooms;

  /// The fewest rooms of the chosen type that hold everyone.
  int get roomsNeeded =>
      rate == null ? 1 : (travellers / rate!.type.sleeps).ceil();

  Occupancy get occupancy {
    if (rate == null || travellers == capacity) return Occupancy.exact;
    return travellers > capacity ? Occupancy.tooMany : Occupancy.spareBeds;
  }

  /// A price for sharing only holds when the room is full, and no price holds
  /// when people do not fit.
  bool get makesTotalProvisional => switch (occupancy) {
    Occupancy.exact => false,
    Occupancy.tooMany => true,
    Occupancy.spareBeds => rate!.basis == BillingBasis.perPerson,
  };

  /// What to tell the customer, or null when everyone fits exactly.
  String? get warning {
    final rate = this.rate;
    if (rate == null) return null;
    final who = travellers == 1 ? '1 traveller' : '$travellers travellers';
    final what = rooms == 1 ? 'This room sleeps' : 'These $rooms rooms sleep';
    return switch (occupancy) {
      Occupancy.exact => null,
      Occupancy.tooMany =>
        '$what $capacity, but you have $who. Add a room or choose a bigger one.',
      Occupancy.spareBeds =>
        rate.basis == BillingBasis.perPerson
            ? '$what $capacity and you have $who. The price is for sharing a '
                  'full room, so it may change.'
            : '$what $capacity and you have $who. You pay for the whole room.',
    };
  }
}

/// One line of the itemised summary.
class QuoteLine {
  const QuoteLine({
    required this.slug,
    required this.label,
    required this.basis,
    required this.units,
    this.unitPence,
    this.nights,
  });

  final String slug;
  final String label;
  final BillingBasis basis;

  /// How many people, rooms or bookings the price is multiplied by. Which one
  /// it is depends on [basis] and nothing else.
  final int units;
  final int? unitPence;

  /// Only for prices charged by the night.
  final int? nights;

  /// Null when the price is missing or zero.
  int? get totalPence =>
      isKnownPrice(unitPence) ? unitPence! * units * (nights ?? 1) : null;

  /// How the amount was worked out, such as
  /// "£85 per room, per night × 2 rooms × 4 nights".
  String get workings {
    final unit = switch (basis) {
      BillingBasis.perPerson =>
        units == 1 ? '1 traveller' : '$units travellers',
      BillingBasis.perRoom => units == 1 ? '1 room' : '$units rooms',
      BillingBasis.perBooking => null,
    };
    final nights = this.nights;
    final rate = nights == null ? basis.label : '${basis.label}, per night';
    return [
      isKnownPrice(unitPence)
          ? '${formatGbp(unitPence!)} $rate'
          : _capital(rate),
      ?unit,
      if (nights != null) nights == 1 ? '1 night' : '$nights nights',
    ].join(' × ');
  }

  static String _capital(String text) =>
      text[0].toUpperCase() + text.substring(1);
}

enum TotalState {
  /// Nothing with a price has been picked.
  empty,

  /// Something is missing, has no price, or does not fit.
  provisional,

  /// Everything needed is picked and priced. Still an estimate, not an offer.
  complete,
}

/// The selection, checked against the catalogue and priced.
///
/// A plain calculation with no network or storage, so it is easy to test.
class PackageQuote {
  factory PackageQuote(PackageCatalogue catalogue, PackageSelection selection) {
    final trip = selection.tripType;
    final holiday =
        catalogue.holidayPlaces
            .where((place) => place.slug == selection.holidaySlug)
            .firstOrNull ??
        catalogue.holidayPlaces.first;
    final places = switch (trip) {
      TripType.umrah => catalogue.umrahPlaces,
      TripType.holiday => [holiday],
      TripType.flightOnly => const <StayPlace>[],
    };

    final arrivals = {for (final place in places) place.arrivalCity};
    final flights = [
      for (final fare in catalogue.flights)
        if (places.isEmpty || arrivals.contains(fare.destination)) fare,
    ];
    final flight = flights
        .where((fare) => fare.slug == selection.flightSlug)
        .firstOrNull;

    final stays = [
      for (final place in places) _stay(catalogue, selection, place),
    ];
    final transportOptions = [
      for (final option in catalogue.transport)
        if (option.trips.contains(trip)) option,
    ];
    final transport = transportOptions
        .where((option) => option.slug == selection.transportSlug)
        .firstOrNull;
    final extraOptions = [
      for (final option in catalogue.extras)
        if (option.trips.contains(trip) &&
            (!option.needsFlight || flight != null))
          option,
    ];
    final extras = [
      for (final option in extraOptions)
        if (selection.extraSlugs.contains(option.slug)) option,
    ];

    QuoteLine addOn(AddOn option) => QuoteLine(
      slug: option.slug,
      label: option.label,
      basis: option.basis,
      unitPence: option.pence,
      units: _units(option.basis, travellers: selection.travellers, rooms: 1),
    );

    return PackageQuote._(
      selection: selection,
      holiday: trip == TripType.holiday ? holiday : null,
      flightOptions: flights,
      flight: flight,
      stays: stays,
      transportOptions: transportOptions,
      transport: transport,
      extraOptions: extraOptions,
      extras: extras,
      lines: [
        if (flight != null)
          QuoteLine(
            slug: flight.slug,
            label: 'Return flight, ${flight.origin} to ${flight.destination}',
            basis: BillingBasis.perPerson,
            unitPence: flight.returnPence,
            units: selection.travellers,
          ),
        for (final stay in stays)
          if ((stay.hotel, stay.rate) case (final hotel?, final rate?))
            QuoteLine(
              slug: hotel.slug,
              label: '${hotel.name}, ${rate.type.label}',
              basis: rate.basis,
              unitPence: rate.nightlyPence,
              units: _units(
                rate.basis,
                travellers: selection.travellers,
                rooms: stay.rooms,
              ),
              nights: stay.nights,
            ),
        if (transport != null) addOn(transport),
        for (final extra in extras) addOn(extra),
      ],
      missing: [
        if (trip == TripType.flightOnly && flight == null) 'flight',
        for (final stay in stays)
          if (stay.hotel == null)
            '${stay.place.name} hotel'
          else if (stay.rate == null)
            '${stay.place.name} room',
      ],
    );
  }

  const PackageQuote._({
    required this.selection,
    required this.holiday,
    required this.flightOptions,
    required this.flight,
    required this.stays,
    required this.transportOptions,
    required this.transport,
    required this.extraOptions,
    required this.extras,
    required this.lines,
    required this.missing,
  });

  final PackageSelection selection;
  final StayPlace? holiday;
  final List<FlightFare> flightOptions;
  final FlightFare? flight;
  final List<StayQuote> stays;
  final List<AddOn> transportOptions;
  final AddOn? transport;
  final List<AddOn> extraOptions;
  final List<AddOn> extras;
  final List<QuoteLine> lines;

  /// Required choices that have not been made, such as "Makkah hotel".
  final List<String> missing;

  /// The one place that decides what a price is multiplied by. A price per room
  /// is never multiplied by people, and a price per person never by rooms.
  static int _units(
    BillingBasis basis, {
    required int travellers,
    required int rooms,
  }) => switch (basis) {
    BillingBasis.perPerson => travellers,
    BillingBasis.perRoom => rooms,
    BillingBasis.perBooking => 1,
  };

  static StayQuote _stay(
    PackageCatalogue catalogue,
    PackageSelection selection,
    StayPlace place,
  ) {
    final choice = selection.stays[place.slug] ?? const StayChoice();
    final hotels = [
      for (final hotel in catalogue.hotels)
        if (hotel.placeSlug == place.slug && hotel.tier == selection.tier)
          hotel,
    ];
    final hotel = hotels
        .where((hotel) => hotel.slug == choice.hotelSlug)
        .firstOrNull;
    return StayQuote(
      place: place,
      hotels: hotels,
      hotel: hotel,
      rate: hotel?.rooms
          .where((rate) => rate.type == choice.roomType)
          .firstOrNull,
      rooms: choice.rooms,
      nights: choice.nights ?? place.defaultNights,
      travellers: selection.travellers,
    );
  }

  /// The sum of every line that has a price.
  int get knownPence =>
      lines.fold(0, (sum, line) => sum + (line.totalPence ?? 0));

  int get unpricedCount =>
      lines.where((line) => line.totalPence == null).length;

  TotalState get totalState {
    if (lines.isEmpty) return TotalState.empty;
    final provisional =
        missing.isNotEmpty ||
        unpricedCount > 0 ||
        stays.any((stay) => stay.makesTotalProvisional);
    return provisional ? TotalState.provisional : TotalState.complete;
  }

  bool get canSend => missing.isEmpty;

  /// What "Send inquiry" hands over. Call it only when [canSend] is true.
  PackageInquiryDraft toDraft() {
    if (!canSend) throw StateError('Still to choose: ${missing.join(', ')}');
    return PackageInquiryDraft(
      tripType: selection.tripType,
      destinationSlug: holiday?.slug,
      travellers: selection.travellers,
      flightSlug: flight?.slug,
      stays: [
        for (final stay in stays)
          InquiryStay(
            placeSlug: stay.place.slug,
            hotelSlug: stay.hotel!.slug,
            tier: stay.hotel!.tier,
            roomType: stay.rate!.type,
            basis: stay.rate!.basis,
            rooms: stay.rooms,
            nights: stay.nights,
            occupancy: stay.occupancy,
          ),
      ],
      transportSlug: transport?.slug,
      extraSlugs: [for (final extra in extras) extra.slug],
      notes: selection.notes.trim(),
      lines: lines,
      knownTotalPence: knownPence > 0 ? knownPence : null,
      totalState: totalState,
    );
  }
}

/// One hotel stay in an inquiry.
class InquiryStay {
  const InquiryStay({
    required this.placeSlug,
    required this.hotelSlug,
    required this.tier,
    required this.roomType,
    required this.basis,
    required this.rooms,
    required this.nights,
    required this.occupancy,
  });

  final String placeSlug;
  final String hotelSlug;
  final HotelTier tier;
  final RoomType roomType;
  final BillingBasis basis;
  final int rooms;
  final int nights;
  final Occupancy occupancy;
}

/// A finished selection, ready for whoever sends it. Creating one sends and
/// saves nothing.
class PackageInquiryDraft {
  const PackageInquiryDraft({
    required this.tripType,
    required this.destinationSlug,
    required this.travellers,
    required this.flightSlug,
    required this.stays,
    required this.transportSlug,
    required this.extraSlugs,
    required this.notes,
    required this.lines,
    required this.knownTotalPence,
    required this.totalState,
  });

  final TripType tripType;

  /// Only for a holiday.
  final String? destinationSlug;
  final int travellers;
  final String? flightSlug;
  final List<InquiryStay> stays;
  final String? transportSlug;
  final List<String> extraSlugs;
  final String notes;

  /// The itemised prices exactly as the customer saw them.
  final List<QuoteLine> lines;

  /// The sum of the priced lines, or null when none has a price. Read it
  /// together with [totalState].
  final int? knownTotalPence;
  final TotalState totalState;
}
