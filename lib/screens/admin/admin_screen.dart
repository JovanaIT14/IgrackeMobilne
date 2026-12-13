import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../providers/orders_provider.dart';
import '../../providers/products_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/toyland_brand.dart';
import '../root_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_products_screen.dart';
import 'admin_section_scaffold.dart';
import 'admin_users_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    if (!user.isAdmin) {
      return const AdminSectionScaffold(title: 'Administratorski panel');
    }

    final products = context.watch<ProductsProvider>().products;
    final orderCount = context.watch<OrdersProvider>().orders.length;
    var soldOutCount = 0;
    for (final product in products) {
      if (product.stockQuantity == 0) soldOutCount++;
    }

    final text = Theme.of(context).textTheme;
    final stats = [
      _StatCard(
        label: 'Proizvodi',
        value: products.length,
        icon: Icons.inventory_2_outlined,
        color: AppColors.lightLavender,
      ),
      _StatCard(
        label: 'Narudžbine',
        value: orderCount,
        icon: Icons.receipt_long_outlined,
        color: AppColors.lightMint,
      ),
      _StatCard(
        label: 'Kupci',
        value: user.customerCount,
        icon: Icons.people_outline,
        color: AppColors.lightPink,
      ),
      _StatCard(
        label: 'Rasprodato',
        value: soldOutCount,
        icon: Icons.remove_shopping_cart_outlined,
        color: const Color(0xFFF8EEDC),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const ToylandBrand(),
                  const SizedBox(height: 20),
                  Text('Administratorski panel', style: text.headlineMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Dobro došli, ${user.currentUser!.fullName}.',
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  Text('Statistika prodavnice', style: text.titleLarge),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 12.0;
                      final columns = constraints.maxWidth >= 640 ? 4 : 2;
                      final cardWidth =
                          (constraints.maxWidth - gap * (columns - 1)) /
                          columns;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final stat in stats)
                            SizedBox(width: cardWidth, child: stat),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text('Upravljanje prodavnicom', style: text.titleLarge),
                  const SizedBox(height: 12),
                  const _ManagementCard(
                    title: 'Proizvodi',
                    description: 'Dodavanje, izmjena i brisanje proizvoda',
                    icon: Icons.inventory_2_outlined,
                    screen: AdminProductsScreen(),
                  ),
                  const SizedBox(height: 10),
                  const _ManagementCard(
                    title: 'Narudžbine',
                    description: 'Pregled i upravljanje narudžbinama',
                    icon: Icons.receipt_long_outlined,
                    screen: AdminOrdersScreen(),
                  ),
                  const SizedBox(height: 10),
                  const _ManagementCard(
                    title: 'Korisnici',
                    description: 'Pregled registrovanih kupaca',
                    icon: Icons.people_outline,
                    screen: AdminUsersScreen(),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => const RootScreen(adminPreview: true),
                        ),
                      ),
                      icon: const Icon(Icons.storefront_outlined),
                      label: const Text('Pregled prodavnice'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: user.logout,
                      icon: const Icon(Icons.logout),
                      label: const Text('Odjavi se'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.purple),
            const SizedBox(height: 8),
            Text('$value', style: text.titleLarge),
            Text(label, style: text.labelLarge),
          ],
        ),
      ),
    );
  }
}

class _ManagementCard extends StatelessWidget {
  const _ManagementCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.screen,
  });

  final String title;
  final String description;
  final IconData icon;
  final Widget screen;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(icon, color: AppColors.purple),
        title: Text(title),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: () =>
            Navigator.of(context)
                .push<void>(MaterialPageRoute(builder: (_) => screen)),
      ),
    );
  }
}
