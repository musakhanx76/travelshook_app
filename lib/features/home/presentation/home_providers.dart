import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_hero_slides.dart';
import '../data/mock_home_repository.dart';
import '../domain/hero_slide.dart';
import '../domain/home_models.dart';
import '../domain/home_repository.dart';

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
