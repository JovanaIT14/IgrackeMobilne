import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order_model.dart';
import '../../models/user_model.dart';
import '../../providers/orders_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/order_date_formatter.dart';
import '../../utils/price_formatter.dart';
import '../../widgets/orders/order_status_badge.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  OrderModel? _findOrder(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    if (user == null || user.role != UserRole.customer) return null;

    final orders = context.watch<OrdersProvider>().ordersForUser(user.id);
    for (final order in orders) {
      if (order.id == orderId) return order;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final order = _findOrder(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalji narudžbine')),
      body: order == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Narudžbina nije dostupna.'),
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        _section(text, 'Narudžbina ${order.displayNumber}', [
                          Text(
                            formatOrderDate(order.createdAt, includeTime: true),
                          ),
                          OrderStatusBadge(status: order.status),
                        ]),
                        _section(text, 'Naručeni proizvodi', [
                          for (final item in order.items) ...[
                            Text(item.productName, style: text.titleMedium),
                            Text('${formatPrice(item.unitPrice)} po komadu'),
                            Text('Količina: ${item.quantity}'),
                            Text(
                              'Iznos stavke: ${formatPrice(item.totalPrice)}',
                            ),
                            const Divider(),
                          ],
                          Text(
                            'Ukupno: ${formatPrice(order.totalPrice)}',
                            style: text.titleMedium,
                          ),
                        ]),
                        _section(text, 'Podaci za isporuku', [
                          Text('${order.firstName} ${order.lastName}'),
                          Text(order.phone),
                          Text(order.address),
                          Text('${order.postalCode} ${order.city}'),
                        ]),
                        _section(text, 'Plaćanje', [
                          Text(order.paymentMethod.label),
                          Text(order.isPaid ? 'Plaćeno' : 'Nije plaćeno'),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _section(TextTheme text, String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(title, style: text.titleLarge),
            const SizedBox(height: 4),
            ...children,
          ],
        ),
      ),
    );
  }
}
