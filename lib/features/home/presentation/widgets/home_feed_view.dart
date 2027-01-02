import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/home_link.dart';
import '../../domain/home_models.dart';
import 'deal_row.dart';
import 'destination_card.dart';
import 'flight_row.dart';
import 'home_layout.dart';
import 'umrah_package_card.dart';

/// The featured sections, in the website's order. A section with nothing in it
/// is left out, so there is never a heading over an empty space.
class HomeFeedView extends StatelessWidget {
  const HomeFeedView({
    super.key,
    required this.feed,
    required this.onOpen,
    this.showSeeAll = true,
  });

  final HomeFeed feed;
  final ValueChanged<HomeLink> onOpen;

  /// Off for search results, where "See all" would drop the search.
  final bool showSeeAll;

  VoidCallback? _seeAll(HomeLink link) =>
      showSeeAll ? () => onOpen(link) : null;

  @override
  Widget build(BuildContext context) {
    final sections = [
      if (feed.destinations.isNotEmpty) _destinations(context),
      if (feed.umrahPackages.isNotEmpty) _umrah(),
      if (feed.deals.isNotEmpty) _deals(),
      if (feed.flights.isNotEmpty) _flights(),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xl,
      children: sections,
    );
  }

  Widget _destinations(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(
          title: 'Popular destinations',
          seeAllLabel: 'See all top destinations',
          onSeeAll: _seeAll(const CategoryLink(HomeCategory.topDestinations)),
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: homeGutter(context)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              for (final destination in feed.destinations)
                DestinationCard(
                  key: ValueKey(destination.slug),
                  destination: destination,
                  onTap: () => onOpen(destination.link),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _umrah() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(
          title: 'Umrah packages',
          seeAllLabel: 'See all Hajj and Umrah packages',
          onSeeAll: _seeAll(const CategoryLink(HomeCategory.hajjUmrah)),
        ),
        const SizedBox(height: AppSpacing.sm),
        HomeGutter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              for (final (index, package) in feed.umrahPackages.indexed)
                UmrahPackageCard(
                  key: ValueKey(package.slug),
                  package: package,
                  showArtwork: index == 0,
                  onTap: () => onOpen(package.link),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _deals() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(
          title: 'Latest deals',
          seeAllLabel: 'See all deals',
          onSeeAll: _seeAll(const AllDealsLink()),
        ),
        for (final deal in feed.deals)
          DealRow(
            key: ValueKey(deal.slug),
            deal: deal,
            onTap: () => onOpen(deal.link),
          ),
      ],
    );
  }

  Widget _flights() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(
          title: 'Flights from the UK',
          seeAllLabel: 'See all flights',
          onSeeAll: _seeAll(const CategoryLink(HomeCategory.flights)),
        ),
        for (final (index, fare) in feed.flights.indexed) ...[
          if (index > 0) const HomeGutter(child: HomeDivider()),
          FlightRow(
            key: ValueKey(fare.slug),
            fare: fare,
            onTap: () => onOpen(fare.link),
          ),
        ],
      ],
    );
  }
}
