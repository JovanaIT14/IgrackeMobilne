import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order_model.dart';
import '../../providers/orders_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/orders/order_card.dart';
import '../orders/order_details_screen.dart';
import 'admin_section_scaffold.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String _query = '';
  OrderStatus? _status;

  @override
  Widget build(BuildContext context) {
    const title = 'Narudžbine';
    final user = context.watch<UserProvider>();
    if (!user.isAdmin) return const AdminSectionScaffold(title: title);

    final orders = context.watch<OrdersProvider>().orders;
    final names = {
      for (final customer in user.customers) customer.id: customer.fullName,
    };
    final matching = <OrderModel>[];
    //filtriranje po statusu 
    for (final order in orders) {
      if (_status != null && order.status != _status) continue;

      final name = names[order.userId]?.toLowerCase() ?? '';
      final number = 'narudžbina ${order.displayNumber}'.toLowerCase();
      if (name.contains(_query) || number.contains(_query)) {
        matching.add(order);
      }
    }
    matching.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return AdminSectionScaffold(
      title: title,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Pretraži narudžbine',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<OrderStatus>(
                  initialValue: _status,
                  isExpanded: true,
                  hint: const Text('Svi statusi'),
                  decoration: const InputDecoration(
                    labelText: 'Status narudžbine',
                  ),
                  items: [
                    const DropdownMenuItem<OrderStatus>(
                      child: Text('Svi statusi'),
                    ),
                    for (final status in OrderStatus.values)
                      DropdownMenuItem(
                        value: status,
                        child: Text(status.label),
                      ),
                  ],
                  onChanged: (status) => setState(() => _status = status),
                ),
                const SizedBox(height: 12),
                Text(
                  'Ukupno narudžbina: ${orders.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (matching.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      orders.isEmpty ? 'Još nema kreiranih narudžbina.' : 'Nema narudžbina koje odgovaraju pretrazi i filteru.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (final order in matching)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: OrderCard(
                      order: order,
                      customerName:
                          names[order.userId] ?? 'Nalog kupca nije dostupan',
                      onOpen: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => OrderDetailsScreen(orderId: order.id),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
