import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_home_repository.dart';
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

/// What is typed in the search box.
final homeSearchProvider = NotifierProvider<HomeSearch, String>(HomeSearch.new);

class HomeSearch extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;

  void clear() => state = '';
}
