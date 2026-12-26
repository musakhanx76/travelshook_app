import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../home/domain/home_link.dart';

/// The tabs in the bottom bar.
enum ShellTab {
  home('Home', LucideIcons.house),
  flights('Flights', LucideIcons.plane),
  hajjUmrah('Hajj & Umrah', LucideIcons.moonStar),
  deals('Deals', LucideIcons.tag);

  const ShellTab(this.label, this.icon);

  final String label;
  final IconData icon;

  /// The tab that [link] belongs to, or null when no tab covers it.
  static ShellTab? forLink(HomeLink link) => switch (link) {
    CategoryLink(category: HomeCategory.flights) => flights,
    CategoryLink(category: HomeCategory.hajjUmrah) => hajjUmrah,
    AllDealsLink() => deals,
    _ => null,
  };
}
