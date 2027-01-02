import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/format/money.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/package_builder.dart';
import '../home_providers.dart';
import 'home_layout.dart';
import 'package_summary.dart';
import 'price_text.dart';

/// From this width the builder opens at the side instead of from the bottom.
const double _sideSheetFrom = 720;

/// Opens the package builder. [onInquiry] receives the finished selection after
/// the sheet closes. Nothing is sent or saved here.
Future<void> showPackageBuilder(
  BuildContext context, {
  required ValueChanged<PackageInquiryDraft> onInquiry,
}) async {
  final colors = ShadTheme.of(context).colorScheme;
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  final PackageInquiryDraft? draft;
  if (MediaQuery.sizeOf(context).width >= _sideSheetFrom) {
    draft = await showGeneralDialog<PackageInquiryDraft>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close package builder',
      transitionDuration: homeMotion(context),
      pageBuilder: (context, _, _) => Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: 480,
          height: double.infinity,
          child: Material(
            color: colors.background,
            child: const SafeArea(left: false, child: PackageBuilderSheet()),
          ),
        ),
      ),
      transitionBuilder: (context, animation, _, child) => SlideTransition(
        position: animation
            .drive(CurveTween(curve: Curves.easeOutCubic))
            .drive(Tween(begin: const Offset(1, 0), end: Offset.zero)),
        child: child,
      ),
    );
  } else {
    draft = await showModalBottomSheet<PackageInquiryDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: colors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: AppRadius.card.topLeft),
      ),
      sheetAnimationStyle: reduceMotion ? AnimationStyle.noAnimation : null,
      builder: (context) => const FractionallySizedBox(
        heightFactor: 0.94,
        child: SafeArea(top: false, child: PackageBuilderSheet()),
      ),
    );
  }
  if (draft != null) onInquiry(draft);
}

/// The builder. One section is open at a time, so it stays short to scroll.
class PackageBuilderSheet extends ConsumerStatefulWidget {
  const PackageBuilderSheet({super.key});

  @override
  ConsumerState<PackageBuilderSheet> createState() =>
      _PackageBuilderSheetState();
}

class _PackageBuilderSheetState extends ConsumerState<PackageBuilderSheet> {
  static const _padding = EdgeInsets.symmetric(horizontal: AppSpacing.lg);

  late final _notes = TextEditingController(
    text: ref.read(packageBuilderProvider).notes,
  );
  String? _open = 'trip';

  PackageBuilder get _builder => ref.read(packageBuilderProvider.notifier);

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _startAgain() {
    _notes.clear();
    _builder.startAgain();
    setState(() => _open = 'trip');
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final quote = ref.watch(packageQuoteProvider);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    // Pinned only where it leaves enough room for the choices.
    final pinTotal =
        !usesLargeText(context) &&
        MediaQuery.sizeOf(context).height - keyboard >=
            MediaQuery.textScalerOf(context).scale(560);
    final total = Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: PackageTotalBar(
        quote: quote,
        onSend: () => Navigator.of(context).pop(quote.toDraft()),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.xs,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Customise your package',
                      style: usesLargeText(context)
                          ? theme.textTheme.h4
                          : theme.textTheme.h3,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close',
                  color: theme.colorScheme.foreground,
                  constraints: const BoxConstraints.tightFor(
                    width: AppSpacing.tapTarget,
                    height: AppSpacing.tapTarget,
                  ),
                  icon: const Icon(LucideIcons.x, size: 24),
                ),
              ],
            ),
          ),
          const HomeDivider(),
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final section in _sections(quote)) ...[
                    _Section(
                      title: section.title,
                      value: section.value,
                      needsAttention: section.needsAttention,
                      isOpen: _open == section.id,
                      onToggle: () => setState(
                        () => _open = _open == section.id ? null : section.id,
                      ),
                      child: section.child,
                    ),
                    const HomeDivider(),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  Padding(
                    padding: _padding,
                    child: PackageSummary(quote: quote),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ShadButton.outline(
                        onPressed: _startAgain,
                        child: const Text('Start again'),
                      ),
                    ),
                  ),
                  if (!pinTotal) ...[const HomeDivider(), total],
                ],
              ),
            ),
          ),
          if (pinTotal) ...[const HomeDivider(), total],
        ],
      ),
    );
  }

  List<_SectionData> _sections(PackageQuote quote) {
    final selection = quote.selection;
    final flight = quote.flight;
    return [
      _SectionData(
        id: 'trip',
        title: 'Trip',
        value: [
          selection.tripType.label,
          ?quote.holiday?.name,
          if (selection.tripType.needsHotel) '${selection.tier.label} hotels',
          _count(selection.travellers, 'traveller'),
        ].join(', '),
        child: _tripSection(quote),
      ),
      for (final stay in quote.stays)
        _SectionData(
          id: stay.place.slug,
          title: '${stay.place.name} hotel',
          value: stay.hotel == null
              ? 'Choose a hotel'
              : [
                  stay.hotel!.name,
                  stay.rate?.type.label ?? 'choose a room',
                  if (stay.rate != null) _count(stay.rooms, 'room'),
                  _count(stay.nights, 'night'),
                ].join(', '),
          needsAttention:
              stay.rate == null || stay.occupancy == Occupancy.tooMany,
          child: _staySection(stay),
        ),
      _SectionData(
        id: 'flight',
        title: 'Flights',
        value: flight != null
            ? '${flight.origin} to ${flight.destination}'
            : selection.tripType == TripType.flightOnly
            ? 'Choose a flight'
            : 'No flights',
        needsAttention:
            flight == null && selection.tripType == TripType.flightOnly,
        child: Column(
          children: [
            if (selection.tripType.needsHotel)
              _Option(
                label: 'No flights',
                selected: flight == null,
                onTap: () => _builder.setFlight(null),
              ),
            for (final fare in quote.flightOptions)
              _Option(
                label: '${fare.origin} to ${fare.destination}',
                pence: fare.returnPence,
                basis: 'per person, return',
                selected: fare.slug == flight?.slug,
                onTap: () => _builder.setFlight(fare.slug),
              ),
          ],
        ),
      ),
      if (quote.transportOptions.isNotEmpty)
        _SectionData(
          id: 'transport',
          title: 'Transport',
          value: quote.transport?.label ?? 'No transport',
          child: Column(
            children: [
              _Option(
                label: 'No transport',
                selected: quote.transport == null,
                onTap: () => _builder.setTransport(null),
              ),
              for (final option in quote.transportOptions)
                _Option(
                  label: option.label,
                  pence: option.pence,
                  basis: option.basis.label,
                  selected: option.slug == quote.transport?.slug,
                  onTap: () => _builder.setTransport(option.slug),
                ),
            ],
          ),
        ),
      _SectionData(
        id: 'extras',
        title: 'Extras and notes',
        value: [
          if (quote.extras.isEmpty)
            'No extras'
          else
            for (final extra in quote.extras) extra.label,
          if (selection.notes.trim().isNotEmpty) 'notes added',
        ].join(', '),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final option in quote.extraOptions)
              _Option(
                label: option.label,
                pence: option.pence,
                basis: option.basis.label,
                selected: quote.extras.contains(option),
                isMultiple: true,
                onTap: () => _builder.toggleExtra(option.slug),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: [
                  const _Label('Special notes'),
                  Semantics(
                    label: 'Special notes',
                    child: ShadTextarea(
                      controller: _notes,
                      maxLength: PackageSelection.maxNotesLength,
                      placeholder: const ExcludeSemantics(
                        child: Text('For example, a ground floor room'),
                      ),
                      onChanged: _builder.setNotes,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _tripSection(PackageQuote quote) {
    final selection = quote.selection;
    return Padding(
      padding: _padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          _Chips(
            options: [for (final type in TripType.values) (type, type.label)],
            selected: selection.tripType,
            onSelected: _builder.setTripType,
          ),
          if (quote.holiday != null) ...[
            const _Label('Destination'),
            _Chips(
              options: [
                for (final place
                    in ref.watch(packageCatalogueProvider).holidayPlaces)
                  (place.slug, place.name),
              ],
              selected: quote.holiday!.slug,
              onSelected: _builder.setHoliday,
            ),
          ],
          if (selection.tripType.needsHotel) ...[
            const _Label('Hotel standard'),
            _Chips(
              options: [
                for (final tier in HotelTier.values) (tier, tier.label),
              ],
              selected: selection.tier,
              onSelected: _builder.setTier,
            ),
          ],
          _Stepper(
            label: 'Travellers',
            value: selection.travellers,
            max: PackageSelection.maxTravellers,
            onChanged: _builder.setTravellers,
          ),
        ],
      ),
    );
  }

  Widget _staySection(StayQuote stay) {
    final place = stay.place.slug;
    final hotel = stay.hotel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in stay.hotels)
          _Option(
            label: option.name,
            detail:
                '${option.tier.label}, priced '
                '${option.rooms.first.basis.label}',
            selected: option.slug == hotel?.slug,
            onTap: () => _builder.setHotel(place, option.slug),
          ),
        if (hotel != null) ...[
          const SizedBox(height: AppSpacing.md),
          const Padding(padding: _padding, child: _Label('Room')),
          for (final rate in hotel.rooms)
            _Option(
              label: rate.type.label,
              pence: rate.nightlyPence,
              basis: '${rate.basis.label}, per night',
              selected: rate.type == stay.rate?.type,
              onTap: () => _builder.setRoom(place, rate.type),
            ),
        ],
        Padding(
          padding: _padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (stay.rate != null) ...[
                const SizedBox(height: AppSpacing.md),
                _Stepper(
                  label: 'Rooms',
                  value: stay.rooms,
                  max: PackageSelection.maxRooms,
                  onChanged: (value) => _builder.setRooms(place, value),
                ),
              ],
              if (stay.warning != null) ...[
                const SizedBox(height: AppSpacing.sm),
                OccupancyNotice(
                  stay: stay,
                  onUseRooms: (value) => _builder.setRooms(place, value),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              _Stepper(
                label: 'Nights',
                value: stay.nights,
                max: PackageSelection.maxNights,
                onChanged: (value) => _builder.setNights(place, value),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _count(int count, String noun) =>
      count == 1 ? '1 $noun' : '$count ${noun}s';
}

class _SectionData {
  const _SectionData({
    required this.id,
    required this.title,
    required this.value,
    required this.child,
    this.needsAttention = false,
  });

  final String id;
  final String title;

  /// The current choice, shown while the section is closed.
  final String value;
  final bool needsAttention;
  final Widget child;
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.value,
    required this.needsAttention,
    required this.isOpen,
    required this.onToggle,
    required this.child,
  });

  final String title;
  final String value;
  final bool needsAttention;
  final bool isOpen;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Semantics(
            button: true,
            expanded: isOpen,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  spacing: AppSpacing.md,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: theme.textTheme.h4),
                          Text(value, style: theme.textTheme.muted),
                        ],
                      ),
                    ),
                    if (needsAttention)
                      Icon(
                        LucideIcons.circleAlert,
                        size: 20,
                        color: theme.colorScheme.link,
                        semanticLabel: 'Needs a choice',
                      ),
                    Icon(
                      isOpen ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                      size: 24,
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: homeMotion(context),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: isOpen
              ? Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: child,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: ShadTheme.of(context).textTheme.small);
}

/// A row to pick one option, or several when [isMultiple] is true.
class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
    this.basis,
    this.pence,
    this.isMultiple = false,
  });

  final String label;
  final String? detail;

  /// What the price is for, such as "per room, per night". When set, a price or
  /// "Price to be confirmed" is always shown.
  final String? basis;
  final int? pence;
  final bool selected;
  final bool isMultiple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final basis = this.basis;
    final detail = this.detail;
    return MergeSemantics(
      child: Semantics(
        checked: selected,
        inMutuallyExclusiveGroup: !isMultiple,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.tapTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                spacing: AppSpacing.md,
                children: [
                  Icon(
                    switch ((isMultiple, selected)) {
                      (true, true) => LucideIcons.squareCheck,
                      (true, false) => LucideIcons.square,
                      (false, true) => LucideIcons.circleDot,
                      (false, false) => LucideIcons.circle,
                    },
                    size: 24,
                    color: selected
                        ? theme.colorScheme.link
                        : theme.colorScheme.border,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: theme.textTheme.small),
                        if (detail != null)
                          Text(detail, style: theme.textTheme.muted),
                        if (basis != null)
                          PriceText(pence: pence, prefix: '', suffix: basis),
                        // PriceText drops the basis when there is no price.
                        if (basis != null && !_isPriced)
                          Text('Charged $basis', style: theme.textTheme.muted),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool get _isPriced => isKnownPrice(pence);
}

/// A few short options side by side. They wrap instead of being cut off.
class _Chips<T> extends StatelessWidget {
  const _Chips({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (value, label) in options)
          MergeSemantics(
            child: Semantics(
              checked: value == selected,
              inMutuallyExclusiveGroup: true,
              child: Material(
                color: value == selected
                    ? theme.colorScheme.secondary
                    : Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.control,
                  side: BorderSide(
                    color: value == selected
                        ? theme.colorScheme.link
                        : theme.colorScheme.border,
                    width: value == selected ? 2 : 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelected(value),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSpacing.tapTarget,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: Align(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Text(label, style: theme.textTheme.small),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A number with buttons to lower and raise it.
class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    Widget button(IconData icon, String tooltip, int next) => IconButton(
      onPressed: next < 1 || next > max ? null : () => onChanged(next),
      tooltip: tooltip,
      color: theme.colorScheme.link,
      constraints: const BoxConstraints.tightFor(
        width: AppSpacing.tapTarget,
        height: AppSpacing.tapTarget,
      ),
      icon: Icon(icon, size: 24),
    );
    return Row(
      children: [
        Expanded(child: _Label(label)),
        button(
          LucideIcons.circleMinus,
          'Fewer ${label.toLowerCase()}',
          value - 1,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: AppSpacing.xxl),
          child: Semantics(
            label: '$label: $value',
            liveRegion: true,
            excludeSemantics: true,
            child: Text(
              '$value',
              style: theme.textTheme.h4,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        button(
          LucideIcons.circlePlus,
          'More ${label.toLowerCase()}',
          value + 1,
        ),
      ],
    );
  }
}
