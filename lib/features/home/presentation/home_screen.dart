import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/home_link.dart';
import '../domain/home_models.dart';
import '../domain/home_repository.dart';
import 'home_providers.dart';
import 'widgets/customise_package_card.dart';
import 'widgets/home_category_nav.dart';
import 'widgets/home_feed_view.dart';
import 'widgets/home_footer.dart';
import 'widgets/home_hero.dart';
import 'widgets/home_layout.dart';
import 'widgets/home_search_bar.dart';
import 'widgets/home_states.dart';

/// The landing page.
///
/// It never navigates by itself. Every tap goes to [onOpen] as a [HomeLink].
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, required this.onOpen, this.onMenu});

  final ValueChanged<HomeLink> onOpen;
  final VoidCallback? onMenu;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _scroll = ScrollController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(_onSearchFocusChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onSearchFocusChanged() {
    if (_searchFocus.hasFocus) {
      if (_isSearching) return;
      setState(() => _isSearching = true);
      if (_scroll.hasClients) _scroll.jumpTo(0);
    } else if (_searchController.text.trim().isEmpty) {
      _closeSearch();
    }
  }

  void _onSearchChanged(String query) {
    ref.read(homeSearchProvider.notifier).update(query);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _closeSearch() {
    if (!_isSearching) return;
    _searchController.clear();
    _searchFocus.unfocus();
    ref.read(homeSearchProvider.notifier).clear();
    setState(() => _isSearching = false);
  }

  void _reset() {
    _closeSearch();
    if (!_scroll.hasClients || _scroll.offset == 0) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _contact() => widget.onOpen(const ContactLink());

  /// Pull to refresh. If it fails, the old content stays and a toast says so.
  Future<void> _refresh() async {
    try {
      ref.invalidate(homeFeedProvider);
      await ref.read(homeFeedProvider.future);
    } on Object {
      if (!mounted || !ref.read(homeFeedProvider).hasValue) return;
      ShadToaster.of(context).show(
        const ShadToast(
          title: Text("Couldn't refresh"),
          description: Text('You are seeing the trips from last time.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final query = ref.watch(homeSearchProvider).trim();
    final motion = homeMotion(context);
    ref.listen(homeResetProvider, (_, _) => _reset());
    final viewPadding = MediaQuery.paddingOf(context);

    return PopScope(
      // The back button closes the search first, then leaves the page.
      canPop: !_isSearching,
      onPopInvokedWithResult: (didPop, _) {
        // Another tab may be on top, with its own use for the back button.
        final isVisible = TickerMode.valuesOf(context).enabled;
        if (!didPop && isVisible) _closeSearch();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: colors.background,
          body: Column(
            children: [
              // Keeps the clock and battery readable over the scrolling page.
              ColoredBox(
                color: colors.hero,
                child: SizedBox(
                  height: viewPadding.top,
                  width: double.infinity,
                ),
              ),
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    color: colors.link,
                    backgroundColor: colors.background,
                    child: CustomScrollView(
                      controller: _scroll,
                      physics: const AlwaysScrollableScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        SliverToBoxAdapter(
                          child: AnimatedSize(
                            duration: motion,
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.bottomCenter,
                            child: _isSearching
                                ? const SizedBox(width: double.infinity)
                                : HomeHero(
                                    onOpen: widget.onOpen,
                                    onMenu: widget.onMenu,
                                  ),
                          ),
                        ),
                        PinnedHeaderSliver(
                          child: HomeSearchBar(
                            controller: _searchController,
                            focusNode: _searchFocus,
                            isSearching: _isSearching,
                            onChanged: _onSearchChanged,
                            onClose: _closeSearch,
                          ),
                        ),
                        if (query.isEmpty)
                          SliverToBoxAdapter(
                            child: HomeCategoryNav(
                              onSelected: (category) =>
                                  widget.onOpen(CategoryLink(category)),
                            ),
                          ),
                        if (query.isEmpty)
                          SliverToBoxAdapter(
                            child: CustomisePackageCard(
                              onTap: () =>
                                  widget.onOpen(const CustomisePackageLink()),
                            ),
                          ),
                        SliverToBoxAdapter(
                          child: AnimatedSwitcher(
                            duration: motion,
                            switchInCurve: Curves.easeOutCubic,
                            layoutBuilder: _topAligned,
                            child: _content(query),
                          ),
                        ),
                        if (query.isEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.xxl,
                              ),
                              child: HomeFooter(onContact: _contact),
                            ),
                          )
                        else
                          SliverToBoxAdapter(
                            child: SizedBox(
                              height: AppSpacing.xl + viewPadding.bottom,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Chooses between content, loading and error. Content wins, so a refresh
  /// never replaces trips the customer is already reading.
  Widget _content(String query) {
    final state = ref.watch(homeFeedProvider);
    final feed = state.value;
    if (feed != null) return _loaded(feed, query);
    if (state.isLoading) return const HomeSkeleton(key: ValueKey('loading'));

    final offline = state.error is HomeOfflineException;
    return HomeMessage(
      key: const ValueKey('error'),
      icon: offline ? LucideIcons.wifiOff : LucideIcons.circleAlert,
      title: offline ? "You're offline" : "We couldn't load our trips",
      body: offline
          ? 'Check your connection, then try again.'
          : 'This is a problem on our side. Please try again in a moment.',
      actionLabel: 'Try again',
      onAction: () => ref.invalidate(homeFeedProvider),
    );
  }

  Widget _loaded(HomeFeed feed, String query) {
    if (feed.isEmpty) {
      return HomeMessage(
        key: const ValueKey('empty'),
        icon: LucideIcons.luggage,
        title: 'No trips to show right now',
        body: 'Tell our team where you want to go and they can help you plan.',
        actionLabel: 'Contact us',
        onAction: _contact,
      );
    }
    if (query.isEmpty) {
      return HomeFeedView(
        key: const ValueKey('feed'),
        feed: feed,
        onOpen: widget.onOpen,
      );
    }

    final results = feed.matching(query);
    if (results.isEmpty) {
      return HomeMessage(
        key: const ValueKey('no-results'),
        icon: LucideIcons.searchX,
        title: 'No trips match “$query”',
        body: 'Check the spelling, or try a country or departure city.',
        actionLabel: 'Clear search',
        onAction: _closeSearch,
      );
    }
    final count = results.itemCount;
    return Column(
      key: const ValueKey('results'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeGutter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Semantics(
              liveRegion: true,
              child: Text(
                count == 1 ? '1 result' : '$count results',
                style: ShadTheme.of(context).textTheme.muted,
              ),
            ),
          ),
        ),
        HomeFeedView(feed: results, onOpen: widget.onOpen, showSeeAll: false),
      ],
    );
  }

  /// `AnimatedSwitcher` centres its children by default, which would make the
  /// page jump when the old and new content have different heights.
  static Widget _topAligned(Widget? current, List<Widget> previous) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [...previous, ?current],
    );
  }
}
