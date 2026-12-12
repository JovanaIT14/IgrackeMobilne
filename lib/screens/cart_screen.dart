import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../providers/cart_provider.dart';
import '../providers/products_provider.dart';
import '../providers/user_provider.dart';
import '../utils/price_formatter.dart';
import '../widgets/cart_item_widget.dart';
import 'auth/login_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.onOpenCatalog});

  final VoidCallback onOpenCatalog;

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Isprazniti korpu?'),
        content: const Text('Sve stavke će biti uklonjene iz korpe.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Odustani'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Isprazni'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<CartProvider>().clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    if (!user.isLoggedIn || user.isAdmin) {
      return _emptyView(
        context,
        message: 'Za korištenje korpe potrebno je da se prijavite.',
        buttonLabel: 'Prijavi se',
        onPressed: () => Navigator.of(context)
            .push<void>(MaterialPageRoute(builder: (_) => const LoginScreen())),
      );
    }

    final cart = context.watch<CartProvider>();
    final items = cart.items;
    if (items.isEmpty) {
      return _emptyView(
        context,
        icon: Icons.shopping_cart_outlined,
        message: 'Vaša korpa je prazna.',
        buttonLabel: 'Pregledaj proizvode',
        onPressed: onOpenCatalog,
      );
    }

    final products = context.watch<ProductsProvider>();
    final itemWidgets = <Widget>[];
    for (final item in items) {
      final product = products.findById(item.productId);
      if (product == null) continue;
      itemWidgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: CartItemWidget(
            key: ValueKey(item.productId),
            item: item,
            product: product,
          ),
        ),
      );
    }
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Korpa', style: text.headlineMedium),
                  TextButton(
                    onPressed: () => _confirmClear(context),
                    child: const Text('Isprazni korpu'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...itemWidgets,
              const SizedBox(height: 8),
              Text(
                'Ukupno: ${formatPrice(cart.totalPrice)}',
                style: text.titleLarge,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Naručivanje će biti dostupno kasnije.'),
                  ),
                ),
                child: const Text('Nastavi na naručivanje'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyView(
    BuildContext context, {
    IconData? icon,
    required String message,
    required String buttonLabel,
    required VoidCallback onPressed,
  }) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 54, color: AppColors.purple),
              const SizedBox(height: 12),
            ],
            Text('Korpa', style: text.headlineMedium),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(onPressed: onPressed, child: Text(buttonLabel)),
          ],
        ),
      ),
    );
  }
}
