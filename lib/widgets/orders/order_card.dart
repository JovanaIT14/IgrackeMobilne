import 'package:flutter/material.dart';

import '../../models/order_model.dart';
import '../../utils/order_date_formatter.dart';
import '../../utils/price_formatter.dart';
import 'order_status_badge.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.onOpen,
    this.customerName,
  });

  final String? customerName;

  final OrderModel order;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    var itemCount = 0;
    for (final item in order.items) {
      itemCount += item.quantity;
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Narudžbina ${order.displayNumber}',
                    style: text.titleMedium,
                  ),
                  OrderStatusBadge(status: order.status),
                ],
              ),
              const SizedBox(height: 8),
              if (customerName != null) Text(customerName!),
              Text(formatOrderDate(order.createdAt)),
              Text('Broj artikala: $itemCount'),
              Text(order.paymentMethod.label),
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  Text(formatPrice(order.totalPrice), style: text.titleMedium),
                  TextButton(
                    onPressed: onOpen,
                    child: Text(
                      customerName == null ? 'Pogledaj detalje' : 'Detalji',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
