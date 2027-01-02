/// The areas in the website's main menu, in the same order.
enum HomeCategory {
  flights('Flights', 'flights'),
  holidays('Holidays', 'holidays'),
  hajjUmrah('Hajj & Umrah', 'hajj-umrah'),
  cityBreaks('City breaks', 'city-breaks'),
  topDestinations('Top destinations', 'top-destinations');

  const HomeCategory(this.label, this.slug);

  final String label;
  final String slug;
}

/// Everywhere the home page can send someone.
///
/// The home page only reports where the customer wants to go. Whoever shows the
/// page decides how to get there, so adding a router later does not change the
/// home page. The class is sealed, so a `switch` over it must cover every kind
/// of link or the code does not compile.
sealed class HomeLink {
  const HomeLink();

  /// Suggested route inside the app. Not a web address.
  String get path;

  @override
  bool operator ==(Object other) =>
      other is HomeLink &&
      other.runtimeType == runtimeType &&
      other.path == path;

  @override
  int get hashCode => Object.hash(runtimeType, path);

  @override
  String toString() => '$runtimeType($path)';
}

final class CategoryLink extends HomeLink {
  const CategoryLink(this.category);

  final HomeCategory category;

  @override
  String get path => '/${category.slug}';
}

final class DestinationLink extends HomeLink {
  const DestinationLink(this.slug);

  final String slug;

  @override
  String get path => '/top-destinations/$slug';
}

final class UmrahPackageLink extends HomeLink {
  const UmrahPackageLink(this.slug);

  final String slug;

  @override
  String get path => '/hajj-umrah/$slug';
}

final class DealLink extends HomeLink {
  const DealLink(this.slug);

  final String slug;

  @override
  String get path => '/deals/$slug';
}

/// The full list of deals. Not a [HomeCategory], because the website's menu has
/// no entry for it.
final class AllDealsLink extends HomeLink {
  const AllDealsLink();

  @override
  String get path => '/deals';
}

final class FlightLink extends HomeLink {
  const FlightLink(this.slug);

  final String slug;

  @override
  String get path => '/flights/$slug';
}

/// Opens the package builder.
final class CustomisePackageLink extends HomeLink {
  const CustomisePackageLink();

  @override
  String get path => '/customise-package';
}

final class SignInLink extends HomeLink {
  const SignInLink();

  @override
  String get path => '/sign-in';
}

final class DashboardLink extends HomeLink {
  const DashboardLink();

  @override
  String get path => '/dashboard';
}

final class ContactLink extends HomeLink {
  const ContactLink();

  @override
  String get path => '/contact';
}
