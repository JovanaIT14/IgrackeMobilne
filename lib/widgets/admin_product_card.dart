import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/product_categories.dart';
import '../models/product_model.dart';
import '../utils/price_formatter.dart';
import 'local_asset_visual.dart';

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
    final category = ProductCategory.fromLabel(product.category);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: 64,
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
                  Text(formatPrice(product.price), style: text.labelLarge),
                  Text(
                    product.stockQuantity == 0
                        ? 'Rasprodato'
                        : 'Na stanju: ${product.stockQuantity}',
                  ),
                  Wrap(
                    children: [
                      IconButton(
                        tooltip: 'Izmijeni',
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Obriši',
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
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
