import 'package:flutter_test/flutter_test.dart';
import 'package:travelshook_app/features/home/data/mock_hero_slides.dart';
import 'package:travelshook_app/features/home/data/mock_home_repository.dart';
import 'package:travelshook_app/features/home/domain/home_link.dart';
import 'package:travelshook_app/features/home/domain/home_models.dart';

Deal _deal({int? price, int? before}) => Deal(
  slug: 'test-deal',
  title: 'Test deal',
  country: 'Testland',
  departureCity: 'Leeds',
  nights: 3,
  scene: TripScene.island,
  pricePence: price,
  previousPricePence: before,
);

void main() {
  const feed = MockHomeRepository.sampleFeed;
  final items = <FeaturedItem>[
    ...feed.destinations,
    ...feed.umrahPackages,
    ...feed.deals,
    ...feed.flights,
  ];

  test('every mock item has a unique slug that is safe in a route', () {
    final slugs = items.map((item) => item.slug).toList();
    expect(slugs.toSet(), hasLength(slugs.length));
    expect(slugs, everyElement(matches(RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$'))));
  });

  test('each kind of item links to its own area, using its slug', () {
    expect(feed.destinations.first.link, isA<DestinationLink>());
    expect(
      feed.umrahPackages.first.link.path,
      '/hajj-umrah/10-nights-4-star-umrah-package',
    );
    expect(feed.deals.first.link.path, '/deals/baku-winter-city-break');
    expect(feed.flights.first.link.path, '/flights/london-heathrow-to-jeddah');
  });

  group('hero slides', () {
    test('Umrah comes first, and every slug is unique', () {
      expect(
        [for (final slide in mockHeroSlides) slide.slug],
        [
          'smart-umrah-journey',
          'summer-holidays',
          'world-travel',
          'city-breaks',
        ],
      );
      expect(mockHeroSlides.first.scene, TripScene.domes);
      expect(
        mockHeroSlides.first.link,
        const CategoryLink(HomeCategory.hajjUmrah),
      );
      final slugs = mockHeroSlides.map((slide) => slide.slug).toSet();
      expect(slugs, hasLength(mockHeroSlides.length));
    });

    test('each price is the lowest one behind its button', () {
      int lowest(Iterable<int?> prices) =>
          prices.nonNulls.reduce((a, b) => a < b ? a : b);
      for (final slide in mockHeroSlides) {
        final expected = switch (slide.link) {
          CategoryLink(category: HomeCategory.hajjUmrah) => lowest(
            feed.umrahPackages.map((item) => item.fromPence),
          ),
          CategoryLink(category: HomeCategory.flights) => lowest(
            feed.flights.map((item) => item.returnPence),
          ),
          DealLink() =>
            feed.deals.singleWhere((d) => d.link == slide.link).pricePence,
          DestinationLink() =>
            feed.destinations
                .singleWhere((d) => d.link == slide.link)
                .fromPence,
          _ => fail('No price rule for ${slide.link}'),
        };
        expect(slide.fromPence, expected, reason: slide.slug);
      }
    });
  });

  test('links with the same slug but a different kind are not equal', () {
    expect(const DealLink('dubai'), const DealLink('dubai'));
    expect(const DealLink('dubai'), isNot(const FlightLink('dubai')));
  });

  test('a saving only exists when the price really dropped', () {
    expect(_deal(price: 30000, before: 35000).savingPence, 5000);
    expect(_deal(price: 35000, before: 35000).savingPence, isNull);
    expect(_deal(price: 40000, before: 35000).savingPence, isNull);
    expect(_deal(price: 30000).savingPence, isNull);
    expect(_deal(before: 35000).savingPence, isNull);
    expect(_deal(price: 0, before: 35000).savingPence, isNull);
  });

  group('search', () {
    test('ignores case, extra spaces and word order', () {
      final result = feed.matching('  dubai   BIRMINGHAM ');
      expect(result.flights.single.slug, 'birmingham-to-dubai');
      expect(result.itemCount, 1);
    });

    test('finds the same place across sections', () {
      final result = feed.matching('turkey');
      expect(result.destinations, hasLength(1));
      expect(result.deals, hasLength(1));
      expect(result.flights, hasLength(1));
    });

    test('an empty query keeps everything and nonsense keeps nothing', () {
      expect(feed.matching('   ').itemCount, feed.itemCount);
      expect(feed.matching('zzzz').isEmpty, isTrue);
    });
  });
}
