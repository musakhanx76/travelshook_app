import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/format/money.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/home_models.dart';
import 'home_layout.dart';
import 'home_tappable.dart';
import 'price_text.dart';
import 'trip_picture.dart';

/// One line in "Latest deals": a small picture, the trip and what it saves.
class DealRow extends StatelessWidget {
  const DealRow({super.key, required this.deal, required this.onTap});

  final Deal deal;
  final VoidCallback onTap;

  static const double _thumbnail = 88;

  @override
  Widget build(BuildContext context) {
    final text = ShadTheme.of(context).textTheme;
    return HomeTappable(
      onTap: onTap,
      shape: const RoundedRectangleBorder(),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: homeGutter(context),
          vertical: AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: AppRadius.control,
              child: SizedBox.square(
                dimension: _thumbnail,
                child: PressTint(
                  child: TripPicture(
                    scene: deal.scene,
                    imageAsset: deal.imageAsset,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(deal.title, style: text.h4),
                  Text(
                    '${deal.nights} nights from ${deal.departureCity}',
                    style: text.muted,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _DealPrice(deal: deal),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DealPrice extends StatelessWidget {
  const _DealPrice({required this.deal});

  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final saving = deal.savingPence;
    return Wrap(
      spacing: AppSpacing.md,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        PriceText(pence: deal.pricePence, prefix: ''),
        if (saving != null) ...[
          Text(
            formatGbp(deal.previousPricePence!),
            semanticsLabel: 'was ${formatGbp(deal.previousPricePence!)}',
            style: theme.textTheme.muted.copyWith(
              decoration: TextDecoration.lineThrough,
            ),
          ),
          Text(
            'Save ${formatGbp(saving)}',
            style: theme.textTheme.small.copyWith(
              color: theme.colorScheme.success,
            ),
          ),
        ],
      ],
    );
  }
}
