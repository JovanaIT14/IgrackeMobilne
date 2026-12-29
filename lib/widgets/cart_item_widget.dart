import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../constants/product_categories.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../screens/product_details_screen.dart';
import '../utils/price_formatter.dart';
import 'local_asset_visual.dart';
import 'quantity_selector.dart';

class CartItemWidget extends StatelessWidget {
  const CartItemWidget({super.key, required this.item, required this.product});

  final CartItemModel item;
  final ProductModel product;

  void _openDetails(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(productId: product.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    final text = Theme.of(context).textTheme;
    final category = ProductCategory.fromLabel(product.category);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: 84,
              child: Material(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(10),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _openDetails(context),
                  child: Semantics(
                    label: 'Prikaži detalje: ${product.title}',
                    child: LocalAssetVisual(
                      path: product.imagePath,
                      bytes: product.imageBytes,
                      fit: BoxFit.contain,
                      fallback: Icon(category?.icon ?? Icons.toys_outlined),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _openDetails(context),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(product.title, style: text.titleMedium),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Ukloni proizvod',
                        onPressed: () => cart.removeProduct(product.id),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                  Text('${formatPrice(product.price)} po komadu'),
                  if (product.stockQuantity == 0)
                    const Text('Rasprodato. Uklonite proizvod iz korpe.')
                  else if (item.quantity > product.stockQuantity)
                    Text(
                      'Dostupno: ${product.stockQuantity}. Smanjite količinu.',
                    ),
                    //mijenjanje kolicine u korpi
                  QuantitySelector(
                    quantity: item.quantity,
                    maxQuantity: product.stockQuantity,
                    onChanged: (quantity) {
                      final stock = product.stockQuantity;
                      cart.updateQuantity(
                        product.id,
                        quantity > stock ? stock : quantity,
                      );
                    },
                  ),
                  Text(
                    'Iznos: ${formatPrice(product.price * item.quantity)}',
                    style: text.labelLarge,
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
