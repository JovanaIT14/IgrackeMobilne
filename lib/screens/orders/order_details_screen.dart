import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order_model.dart';
import '../../models/user_model.dart';
import '../../providers/orders_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/order_date_formatter.dart';
import '../../utils/price_formatter.dart';
import '../../widgets/orders/order_status_badge.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  OrderStatus? _selectedStatus;

  void _saveStatus(OrderStatus status) {
    if (!context.read<OrdersProvider>().updateStatus(widget.orderId, status)) {
      return;
    }
    setState(() => _selectedStatus = null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Status narudžbine je uspješno izmijenjen.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final order = context.watch<OrdersProvider>().findAccessibleOrder(
      widget.orderId,
    );
    UserModel? customer;
    if (user.isAdmin && order != null) {
      for (final account in user.customers) {
        if (account.id == order.userId) {
          customer = account;
          break;
        }
      }
    }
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
                        if (user.isAdmin) ...[
                          _section(text, 'Kupac', [
                            if (customer != null) ...[
                              Text(customer.fullName),
                              Text(customer.email),
                            ] else
                              const Text('Podaci o nalogu nisu dostupni.'),
                          ]),
                          _section(text, 'Promjena statusa', [
                            DropdownButtonFormField<OrderStatus>(
                              key: ValueKey(order.status),
                              initialValue: _selectedStatus ?? order.status,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Status narudžbine',
                              ),
                              items: [
                                for (final status in OrderStatus.values)
                                  DropdownMenuItem(
                                    value: status,
                                    child: Text(status.label),
                                  ),
                              ],
                              onChanged: (status) =>
                                  setState(() => _selectedStatus = status),
                            ),
                            const SizedBox(height: 8),
                            FilledButton(
                              onPressed:
                                  _selectedStatus == null ||
                                      _selectedStatus == order.status
                                  ? null
                                  : () => _saveStatus(_selectedStatus!),
                              child: const Text('Sačuvaj status'),
                            ),
                          ]),
                        ],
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
