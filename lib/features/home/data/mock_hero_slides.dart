import '../domain/hero_slide.dart';
import '../domain/home_link.dart';
import '../domain/home_models.dart';

/// Made-up carousel content, Umrah first. Each price matches the mock item it
/// advertises, and a test checks that it stays that way.
const List<HeroSlide> mockHeroSlides = [
  HeroSlide(
    slug: 'smart-umrah-journey',
    title: 'Plan your smart Umrah journey',
    subtitle: 'Hajj & Umrah package',
    points: ['Flights', 'Visa processing', 'Star hotel', 'Transportation'],
    callToAction: 'View packages',
    link: CategoryLink(HomeCategory.hajjUmrah),
    scene: TripScene.domes,
    fromPence: 74500,
  ),
  HeroSlide(
    slug: 'world-travel',
    title: 'World travel',
    subtitle: 'Return flights from the UK',
    points: ['Heathrow', 'Gatwick', 'Manchester', 'Birmingham'],
    callToAction: 'Explore now',
    link: CategoryLink(HomeCategory.flights),
    scene: TripScene.flight,
    fromPence: 15900,
  ),
  HeroSlide(
    slug: 'summer-vacations',
    title: 'Summer vacations',
    subtitle: '7 nights in Antalya from Manchester',
    callToAction: 'View Antalya',
    link: DealLink('antalya-summer-beach-holiday'),
    scene: TripScene.island,
    fromPence: 47900,
  ),
  HeroSlide(
    slug: 'city-breaks',
    title: 'City breaks',
    subtitle: '3 or 4 nights from the UK',
    points: ['Istanbul', 'Baku', 'Dubai'],
    callToAction: 'View Istanbul',
    link: DestinationLink('istanbul-turkey'),
    scene: TripScene.skyline,
    fromPence: 28900,
  ),
];
