import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../constants/product_categories.dart';
import '../providers/cart_provider.dart';
import '../providers/products_provider.dart';
import '../providers/user_provider.dart';
import '../utils/price_formatter.dart';
import '../widgets/local_asset_visual.dart';
import '../widgets/product_tag.dart';
import '../widgets/quantity_selector.dart';
import 'auth/login_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;

  Future<void> _addToCart(int quantity) async {
    final user = context.read<UserProvider>();
    if (user.isAdmin) return;
    if (!user.isLoggedIn) {
      final openLogin = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Potrebna je prijava'),
          content: const Text('Prijavite se da biste koristili korpu.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Nazad'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Prijavi se'),
            ),
          ],
        ),
      );
      if (openLogin == true && mounted) {
        await Navigator.of(context)
            .push<void>(MaterialPageRoute(builder: (_) => const LoginScreen()));
      }
      return;
    }
    final added = context.read<CartProvider>().addProduct(
      widget.productId,
      quantity,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? 'Proizvod je dodat u korpu.'
                : 'Nema dovoljno proizvoda na stanju za tu količinu.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final product = context.watch<ProductsProvider>().findById(
      widget.productId,
    );
    final text = Theme.of(context).textTheme;
    final isAdmin = context.watch<UserProvider>().isAdmin;

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalji proizvoda')),
        body: const Center(child: Text('Proizvod nije pronađen.')),
      );
    }

    final available = product.stockQuantity > 0;
    final quantity = available
        ? _quantity.clamp(1, product.stockQuantity).toInt()
        : 0;
    final category = ProductCategory.fromLabel(product.category);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalji proizvoda')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    color: AppColors.productImageBackground,
                    clipBehavior: Clip.antiAlias,
                    child: AspectRatio(
                      aspectRatio: 1.25,
                      child: LocalAssetVisual(
                        path: product.imagePath,
                        bytes: product.imageBytes,
                        fit: BoxFit.contain,
                        fallback: Center(
                          child: Icon(
                            category?.icon ?? Icons.toys_outlined,
                            color: AppColors.mutedText,
                            size: 56,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    product.category,
                    style: text.labelLarge?.copyWith(color: AppColors.purple),
                  ),
                  const SizedBox(height: 4),
                  Text(product.title, style: text.headlineMedium),
                  const SizedBox(height: 8),
                  Text(
                    formatPrice(product.price),
                    style: text.titleLarge?.copyWith(color: AppColors.purple),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      ProductTag(
                        label: 'Uzrast: ${product.ageGroup}',
                        color: AppColors.cream,
                      ),
                      ProductTag(
                        label: available ? 'Na stanju' : 'Rasprodato',
                        color: available
                            ? AppColors.lightMint
                            : AppColors.lightPink,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Opis proizvoda', style: text.titleMedium),
                  const SizedBox(height: 4),
                  Text(product.description, style: text.bodyLarge),
                  if (!isAdmin) ...[
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('Količina', style: text.titleMedium),
                        QuantitySelector(
                          quantity: quantity,
                          maxQuantity: product.stockQuantity,
                          onChanged: (quantity) =>
                              setState(() => _quantity = quantity),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: available ? () => _addToCart(quantity) : null,
                      child: const Text('Dodaj u korpu'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
