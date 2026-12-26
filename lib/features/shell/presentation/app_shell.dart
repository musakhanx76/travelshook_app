import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../home/domain/home_link.dart';
import '../../home/presentation/home_providers.dart';
import '../../home/presentation/home_screen.dart';
import 'shell_tab.dart';
import 'widgets/coming_soon_tab.dart';

/// The frame around the app: the current tab, with the bottom bar below it.
///
/// Links that match a tab switch to it. Every other link goes to [onOpen].
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.onOpen});

  final ValueChanged<HomeLink> onOpen;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  ShellTab _tab = ShellTab.home;

  void _select(ShellTab tab) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (tab == _tab) {
      // Tapping the current tab goes back to its start, as on most phones.
      if (tab == ShellTab.home) ref.read(homeResetProvider.notifier).request();
      return;
    }
    setState(() => _tab = tab);
  }

  void _open(HomeLink link) {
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
        if (!didPop && _tab != ShellTab.home) _select(ShellTab.home);
      },
      child: Scaffold(
        backgroundColor: colors.background,
        // Keeps every tab alive, so Home is where you left it.
        body: IndexedStack(
          index: _tab.index,
          sizing: StackFit.expand,
          children: [
            for (final tab in ShellTab.values)
              // Tells a hidden tab to stop its animations.
              TickerMode(
                enabled: tab == _tab,
                child: tab == ShellTab.home
                    ? HomeScreen(onOpen: _open)
                    : ComingSoonTab(
                        tab: tab,
                        onGoHome: () => _select(ShellTab.home),
                      ),
              ),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colors.hairline)),
          ),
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
    );
  }
}
