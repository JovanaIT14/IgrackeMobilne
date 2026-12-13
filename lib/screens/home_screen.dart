import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/product_categories.dart';
import '../providers/products_provider.dart';
import '../widgets/home/category_card.dart';
import '../widgets/home/home_header.dart';
import '../widgets/home/promotional_banner.dart';
import '../widgets/home/promotional_carousel.dart';
import '../widgets/product_card.dart';
import '../widgets/section_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenCatalog,
    required this.onPromotion,
    required this.onSelectCategory,
  });

  final VoidCallback onOpenCatalog;
  final ValueChanged<HomePromotion> onPromotion;
  final ValueChanged<String> onSelectCategory;

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductsProvider>().products.where(
      (product) => product.isFeatured,
    );

    return LayoutBuilder(
      builder: (context, viewport) {
        final gutter = viewport.maxWidth < 400 ? 16.0 : 24.0;
        return SingleChildScrollView(
          key: const PageStorageKey('home-scroll'),
          padding: EdgeInsets.fromLTRB(gutter, 20, gutter, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const HomeHeader(),
                  const SizedBox(height: 20),
                  PromotionalCarousel(onPromotion: onPromotion),
                  const SectionHeader(title: 'Kategorije'),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 760 ? 6 : 3;
                      final categories = ProductCategory.values;
                      return Column(
                        children: [
                          for (
                            var start = 0;
                            start < categories.length;
                            start += columns
                          ) ...[
                            if (start > 0) const SizedBox(height: 10),
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final category
                                      in categories
                                          .skip(start)
                                          .take(columns)) ...[
                                    if (category.index > start)
                                      const SizedBox(width: 10),
                                    Expanded(
                                      child: CategoryCard(
                                        category: category,
                                        onTap: () =>
                                            onSelectCategory(category.label),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(
                    title: 'Izdvajamo iz ponude',
                    actionLabel: 'Vidi sve',
                    onAction: onOpenCatalog,
                  ),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const spacing = 12.0;
                      final columns = constraints.maxWidth >= 720 ? 4 : 2;
                      final width =
                          (constraints.maxWidth - spacing * (columns - 1)) /
                          columns;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          for (final product in products)
                            SizedBox(
                              width: width,
                              child: ProductCard(product: product),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
