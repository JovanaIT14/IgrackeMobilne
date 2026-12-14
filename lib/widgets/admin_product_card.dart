import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/product_categories.dart';
import '../models/product_model.dart';
import '../utils/price_formatter.dart';
import 'local_asset_visual.dart';
import 'product_tag.dart';

class AdminProductCard extends StatelessWidget {
  const AdminProductCard({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  final ProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final soldOut = product.stockQuantity == 0;
    final category = ProductCategory.fromLabel(product.category);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: 84,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ColoredBox(
                  color: AppColors.cream,
                  child: LocalAssetVisual(
                    path: product.imagePath,
                    bytes: product.imageBytes,
                    fit: BoxFit.contain,
                    fallback: Icon(
                      category?.icon ?? Icons.image_outlined,
                      color: AppColors.purple,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(product.title, style: text.titleMedium),
                  Text(product.category),
                  Text(
                    formatPrice(product.price),
                    style: text.labelLarge?.copyWith(color: AppColors.purple),
                  ),
                  ProductTag(
                    label: soldOut
                        ? 'Rasprodato'
                        : 'Na stanju: ${product.stockQuantity}',
                    color: soldOut ? AppColors.lightPink : AppColors.lightMint,
                  ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Izmijeni',
                  onPressed: onEdit,
                  color: AppColors.purple,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Obriši',
                  onPressed: onDelete,
                  color: Theme.of(context).colorScheme.error,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
