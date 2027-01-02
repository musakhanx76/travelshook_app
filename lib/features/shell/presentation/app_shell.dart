import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../home/domain/home_link.dart';
import '../../home/domain/package_builder.dart';
import '../../home/presentation/home_providers.dart';
import '../../home/presentation/home_screen.dart';
import '../../home/presentation/widgets/package_builder_sheet.dart';
import 'shell_tab.dart';
import 'widgets/app_menu.dart';
import 'widgets/coming_soon_tab.dart';

/// The frame around the app: the current tab, with the bottom bar below it.
///
/// Links that match a tab switch to it, and the package builder opens here.
/// Every other link goes to [onOpen].
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.onOpen, required this.onInquiry});

  final ValueChanged<HomeLink> onOpen;

  /// Receives a finished package selection. The shell does not send or save it.
  final ValueChanged<PackageInquiryDraft> onInquiry;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _scaffold = GlobalKey<ScaffoldState>();
  ShellTab _tab = ShellTab.home;
  bool _menuOpen = false;

  void _select(ShellTab tab) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (tab == _tab) {
      // Tapping the current tab goes back to its start, as on most phones.
      if (tab == ShellTab.home) ref.read(homeResetProvider.notifier).request();
      return;
    }
    setState(() => _tab = tab);
  }

  void _openMenu() {
    FocusManager.instance.primaryFocus?.unfocus();
    _scaffold.currentState?.openDrawer();
  }

  void _open(HomeLink link) {
    if (link is CustomisePackageLink) {
      showPackageBuilder(context, onInquiry: widget.onInquiry);
      return;
    }
    final tab = ShellTab.forLink(link);
    tab == null ? widget.onOpen(link) : _select(tab);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return PopScope(
      // The back button returns to Home before it leaves the app.
      canPop: _tab == ShellTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _tab == ShellTab.home) return;
        final scaffold = _scaffold.currentState;
        if (scaffold != null && scaffold.isDrawerOpen) {
          scaffold.closeDrawer();
        } else {
          _select(ShellTab.home);
        }
      },
      child: Scaffold(
        key: _scaffold,
        drawer: AppMenu(onOpen: _open),
        onDrawerChanged: (isOpen) => setState(() => _menuOpen = isOpen),
        // An edge swipe would clash with Android's back gesture and with
        // dragging the carousel.
        drawerEnableOpenDragGesture: false,
        backgroundColor: colors.background,
        // Keeps every tab alive, so Home is where you left it.
        body: IndexedStack(
          index: _tab.index,
          sizing: StackFit.expand,
          children: [
            for (final tab in ShellTab.values)
              // Tells a hidden or covered tab to stop its animations.
              TickerMode(
                enabled: tab == _tab && !_menuOpen,
                child: switch (tab) {
                  ShellTab.home => HomeScreen(onOpen: _open, onMenu: _openMenu),
                  ShellTab.bookings => BookingsTab(
                    onMenu: _openMenu,
                    onSignIn: () => _open(const SignInLink()),
                    onGoHome: () => _select(ShellTab.home),
                  ),
                  ShellTab.flights || ShellTab.hajjUmrah => ComingSoonTab(
                    tab: tab,
                    onMenu: _openMenu,
                    onGoHome: () => _select(ShellTab.home),
                  ),
                },
              ),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colors.hairline)),
          ),
          // The bar already stops its labels growing at 1.3x. Four tabs on a
          // very narrow phone need 1.2x, or "Bookings" breaks in the middle.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: MediaQuery.sizeOf(context).width < 340 ? 1.2 : 1.3,
            child: NavigationBar(
              selectedIndex: _tab.index,
              onDestinationSelected: (index) => _select(ShellTab.values[index]),
              backgroundColor: colors.background,
              surfaceTintColor: Colors.transparent,
              indicatorColor: colors.secondary,
              elevation: 0,
              labelTextStyle: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? theme.textTheme.small
                    : theme.textTheme.muted,
              ),
              destinations: [
                for (final tab in ShellTab.values)
                  NavigationDestination(
                    icon: Icon(tab.icon, color: colors.mutedForeground),
                    selectedIcon: Icon(tab.icon, color: colors.link),
                    label: tab.label,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
