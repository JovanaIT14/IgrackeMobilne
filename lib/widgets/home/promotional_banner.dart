import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../local_asset_visual.dart';

enum HomePromotion {
  imagination(
    'Mali svijet velike mašte',
    'Saputnici za priče koje djeca sama smisle.',
    'Otkrij ponudu',
    'imagination',
    Icons.auto_awesome_outlined,
    AppColors.lightLavender,
  ),
  learning(
    'Učenje kroz igru',
    'Složite, prebrojte i otkrijte nešto novo.',
    'Istraži igračke',
    'learning',
    Icons.extension_outlined,
    AppColors.lightMint,
  ),
  gifts(
    'Pronađi savršen poklon',
    'Ideje za rođendane i mala iznenađenja.',
    'Pogledaj poklone',
    'gifts',
    Icons.card_giftcard_outlined,
    AppColors.lightPink,
  );

  const HomePromotion(
    this.title,
    this.description,
    this.action,
    this.imageName,
    this.icon,
    this.background,
  );

  final String title;
  final String description;
  final String action;
  final String imageName;
  final IconData icon;
  final Color background;

  String get imagePath => 'assets/images/banners/$imageName.webp';
}

class PromotionalBanner extends StatelessWidget {
  const PromotionalBanner({
    super.key,
    required this.promotion,
    required this.onTap,
  });

  static const titleGap = 6.0;
  static const actionGap = 9.0;
  static const actionPadding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 8,
  );
  static const actionMinSize = Size(48, 48);
  static const _visualGap = 10.0;

  final HomePromotion promotion;
  final VoidCallback onTap;

  static ({bool compact, bool showVisual, double padding, double textWidth})
  layoutFor(BuildContext context, double width) {
    final compact = width < 480;
    final padding = compact ? 14.0 : 28.0;
    final showVisual =
        width >= 250 && MediaQuery.textScalerOf(context).scale(14) <= 24;
    final innerWidth = width - 2 * padding;

    return (
      compact: compact,
      showVisual: showVisual,
      padding: padding,
      textWidth: showVisual
          ? (innerWidth - _visualGap) * (compact ? 0.56 : 0.5)
          : innerWidth,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = layoutFor(context, constraints.maxWidth);

        return DecoratedBox(
          decoration: BoxDecoration(
            color: promotion.background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: EdgeInsets.all(layout.padding),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: layout.textWidth,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        promotion.title,
                        style: layout.compact
                            ? text.titleLarge
                            : text.headlineMedium,
                      ),
                      const SizedBox(height: titleGap),
                      Text(promotion.description, style: text.bodyMedium),
                      const SizedBox(height: actionGap),
                      FilledButton(
                        onPressed: onTap,
                        style: FilledButton.styleFrom(
                          padding: actionPadding,
                          minimumSize: actionMinSize,
                        ),
                        child: Text(
                          promotion.action,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
                if (layout.showVisual) ...[
                  const SizedBox(width: _visualGap),
                  Expanded(
                    child: LocalAssetVisual(
                      path: promotion.imagePath,
                      fit: BoxFit.contain,
                      borderRadius: BorderRadius.circular(10),
                      fallback: Center(
                        child: Icon(
                          promotion.icon,
                          color: AppColors.purple,
                          size: layout.compact ? 48 : 72,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
