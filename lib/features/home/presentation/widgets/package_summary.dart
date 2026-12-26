import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/package_builder.dart';
import 'home_layout.dart';
import 'price_text.dart';

/// Every selected item with its price and how it was worked out.
class PackageSummary extends StatelessWidget {
  const PackageSummary({super.key, required this.quote});

  final PackageQuote quote;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('Your summary', style: theme.textTheme.h3),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (quote.lines.isEmpty)
          Text(
            'Nothing selected yet. Your choices and their prices appear here.',
            style: theme.textTheme.muted,
          ),
        for (final line in quote.lines) ...[_Line(line), const HomeDivider()],
        for (final stay in quote.stays)
          if (stay.warning != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: OccupancyNotice(stay: stay, showPlace: true),
            ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.line);

  final QuoteLine line;

  @override
  Widget build(BuildContext context) {
    final text = ShadTheme.of(context).textTheme;
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(line.label, style: text.small),
        Text(line.workings, style: text.muted),
      ],
    );
    final amount = PriceText(pence: line.totalPence, prefix: '', suffix: '');
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: usesLargeText(context) || line.totalPence == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [details, amount],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: details),
                  const SizedBox(width: AppSpacing.lg),
                  amount,
                ],
              ),
      ),
    );
  }
}

/// Says when the travellers and the beds do not match.
class OccupancyNotice extends StatelessWidget {
  const OccupancyNotice({
    super.key,
    required this.stay,
    this.showPlace = false,
    this.onUseRooms,
  });

  final StayQuote stay;

  /// Names the place, for use away from that place's own section.
  final bool showPlace;

  /// Offers to switch to the number of rooms that fits.
  final ValueChanged<int>? onUseRooms;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final tooMany = stay.occupancy == Occupancy.tooMany;
    final color = tooMany
        ? theme.colorScheme.destructive
        : theme.colorScheme.mutedForeground;
    final needed = stay.roomsNeeded;
    final onUseRooms = this.onUseRooms;
    final canFix =
        onUseRooms != null &&
        needed != stay.rooms &&
        needed <= PackageSelection.maxRooms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          liveRegion: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Icon(
                tooMany ? LucideIcons.triangleAlert : LucideIcons.info,
                size: 20,
                color: color,
              ),
              Expanded(
                child: Text(
                  showPlace
                      ? '${stay.place.name}: ${stay.warning}'
                      : stay.warning!,
                  style: theme.textTheme.muted.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
        if (canFix)
          ShadButton.link(
            padding: EdgeInsets.zero,
            foregroundColor: theme.colorScheme.link,
            onPressed: () => onUseRooms(needed),
            child: Text(needed == 1 ? 'Use 1 room' : 'Use $needed rooms'),
          ),
      ],
    );
  }
}

/// The running total and the send button.
class PackageTotalBar extends StatelessWidget {
  const PackageTotalBar({super.key, required this.quote, required this.onSend});

  final PackageQuote quote;
  final VoidCallback onSend;

  String get _explanation {
    if (quote.missing.isNotEmpty) {
      return 'Still to choose: ${quote.missing.join(', ')}.';
    }
    final unpriced = quote.unpricedCount;
    if (unpriced > 0) {
      return unpriced == 1
          ? '1 item has no price yet, so this will change.'
          : '$unpriced items have no price yet, so this will change.';
    }
    return switch (quote.totalState) {
      TotalState.provisional => 'Check the rooms. This price may change.',
      _ => 'Example prices. Our team confirms the final price.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final provisional = quote.totalState == TotalState.provisional;
    final total = Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            provisional ? 'Provisional total' : 'Estimated total',
            style: theme.textTheme.small,
          ),
          if (quote.totalState != TotalState.empty)
            PriceText(pence: quote.knownPence, prefix: '', suffix: ''),
          Text(_explanation, style: theme.textTheme.muted),
        ],
      ),
    );
    final send = ShadButton(
      enabled: quote.canSend,
      onPressed: onSend,
      child: const Text('Send inquiry'),
    );
    return usesLargeText(context)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [total, send],
          )
        : Row(
            spacing: AppSpacing.lg,
            children: [
              Expanded(child: total),
              send,
            ],
          );
  }
}
