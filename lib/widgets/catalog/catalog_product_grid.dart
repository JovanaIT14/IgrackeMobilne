import 'package:flutter/material.dart';

import '../../models/product_model.dart';
import '../product_card.dart';

class CatalogProductGrid extends StatelessWidget {
  const CatalogProductGrid({super.key, required this.products});

  final List<ProductModel> products;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final width = constraints.maxWidth;
        final columns = width >= 900 ? 4 : (width >= 600 ? 3 : 2);//prilagodjavanje sirine
        final columnWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final product in products)
              SizedBox(
                width: columnWidth,
                child: ProductCard(key: ValueKey(product.id), product: product),
              ),
          ],
        );
      },
    );
  }
}
