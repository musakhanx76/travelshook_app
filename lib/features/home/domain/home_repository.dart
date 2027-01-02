import 'home_models.dart';

/// Where the home page gets its content. The page does not know or care whether
/// the answer comes from the mock or, later, from the live API.
abstract interface class HomeRepository {
  /// Throws [HomeOfflineException] when there is no connection.
  Future<HomeFeed> fetchHome();
}

class HomeOfflineException implements Exception {
  const HomeOfflineException();
}
