import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../providers/orders_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/orders/order_card.dart';
import 'order_details_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    const title = Text('Moje narudžbine');

    if (user == null || user.role != UserRole.customer) {
      return Scaffold(
        appBar: AppBar(title: title),
        body: const Center(child: Text('Prijavite se kao kupac.')),
      );
    }

    final orders = context.watch<OrdersProvider>().ordersForUser(user.id);
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    if (orders.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: title),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    size: 54,
                    color: AppColors.purple,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Još uvijek nemate narudžbina',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Pregledaj proizvode'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: title),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = orders[index];
                return OrderCard(
                  order: order,
                  onOpen: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => OrderDetailsScreen(orderId: order.id),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
