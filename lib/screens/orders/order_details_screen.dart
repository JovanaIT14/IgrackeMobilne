import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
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
                            style: text.titleMedium?.copyWith(
                              color: AppColors.purple,
                            ),
                          ),
                        ]),
                        _section(text, 'Podaci za isporuku', [
                          _shippingField(
                            text,
                            Icons.person_outline,
                            'Ime i prezime',
                            '${order.firstName} ${order.lastName}',
                          ),
                          const SizedBox(height: 6),
                          _shippingField(
                            text,
                            Icons.phone_outlined,
                            'Broj telefona',
                            order.phone,
                          ),
                          const SizedBox(height: 6),
                          _shippingField(
                            text,
                            Icons.location_on_outlined,
                            'Adresa za isporuku',
                            order.address,
                            secondLine: '${order.postalCode} ${order.city}',
                          ),
                        ]),
                        _section(text, 'Plaćanje', [
                          Row(
                            children: [
                              Icon(
                                order.paymentMethod == PaymentMethod.card
                                    ? Icons.credit_card_outlined
                                    : Icons.payments_outlined,
                                color: AppColors.purple,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(order.paymentMethod.label)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          _paymentBadge(text, order.isPaid),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _shippingField(
    TextTheme text,
    IconData icon,
    String label,
    String value, {
    String? secondLine,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.purple, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: text.labelMedium),
              Text(value),
              if (secondLine != null) Text(secondLine),
            ],
          ),
        ),
      ],
    );
  }

  Widget _paymentBadge(TextTheme text, bool isPaid) {
    final color = isPaid ? AppColors.successText : AppColors.warningText;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isPaid ? AppColors.lightMint : AppColors.lightYellow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Wrap(
          spacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (isPaid) Icon(Icons.check, color: color, size: 14),
            Text(
              isPaid ? 'Plaćeno' : 'Nije plaćeno',
              style: text.labelLarge?.copyWith(color: color),
            ),
          ],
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
