import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/product_categories.dart';
import '../models/product_model.dart';
import '../screens/product_details_screen.dart';
import '../utils/price_formatter.dart';
import 'local_asset_visual.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final category = ProductCategory.fromLabel(product.category);
    final text = Theme.of(context).textTheme;
    final available = product.stockQuantity > 0;
    final titleStyle = (text.titleMedium ?? const TextStyle()).copyWith(
      fontSize: 16,
      height: 1.25,
    );
    final titleHeight = MediaQuery.textScalerOf(context).scale(16) * 2.5;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => ProductDetailsScreen(productId: product.id),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ColoredBox(
                color: AppColors.cream,
                child: LocalAssetVisual(
                  path: product.imagePath,
                  bytes: product.imageBytes,
                  fit: BoxFit.cover,
                  alignment: switch (product.id) {
                    'plush-bear' || 'counting-abacus' => Alignment.bottomCenter,
                    'plush-rabbit' => const Alignment(0, -0.2),
                    _ => Alignment.center,
                  },
                  fallback: Center(
                    child: Icon(
                      category?.icon ?? Icons.toys_outlined,
                      color: AppColors.mutedText,
                      size: 34,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: titleHeight,
                    child: Text(
                      product.title,
                      style: titleStyle,
                      strutStyle: StrutStyle.fromTextStyle(
                        titleStyle,
                        forceStrutHeight: true,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    formatPrice(product.price),
                    style: text.labelLarge?.copyWith(color: AppColors.purple),
                  ),
                  const SizedBox(height: 7),
                  _ProductTags(
                    ageGroup: product.ageGroup,
                    available: available,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductTags extends StatelessWidget {
  const _ProductTags({required this.ageGroup, required this.available});

  static const _spacing = 5.0;

  final String ageGroup;
  final bool available;

  @override
  Widget build(BuildContext context) {
    final age = 'Uzrast $ageGroup';
    final status = available ? 'Na stanju' : 'Rasprodato';
    final text = Theme.of(context).textTheme.labelSmall;
    final measure = TextPainter(
      text: TextSpan(text: 'Uzrast 00+Rasprodato', style: text),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final rowWidth =
        measure.width + 4 * _ProductTag.horizontalPadding + _spacing;
    measure.dispose();

    return LayoutBuilder(
      builder: (context, constraints) {
        return Flex(
          direction: constraints.maxWidth >= rowWidth
              ? Axis.horizontal
              : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _spacing,
          children: [
            _ProductTag(label: age, color: AppColors.cream),
            _ProductTag(
              label: status,
              color: available ? AppColors.lightMint : AppColors.lightPink,
            ),
          ],
        );
      },
    );
  }
}

class _ProductTag extends StatelessWidget {
  const _ProductTag({required this.label, required this.color});

  static const horizontalPadding = 5.0;

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 3,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AppColors.text),
        ),
      ),
    );
  }
}
