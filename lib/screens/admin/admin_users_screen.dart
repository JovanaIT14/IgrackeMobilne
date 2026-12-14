import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../providers/orders_provider.dart';
import '../../providers/user_provider.dart';
import 'admin_section_scaffold.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    const title = 'Korisnici';
    final user = context.watch<UserProvider>();
    if (!user.isAdmin) return const AdminSectionScaffold(title: title);

    final customers = user.customers;
    final matching = customers
        .where(
          (customer) =>
              customer.fullName.toLowerCase().contains(_query) ||
              customer.email.toLowerCase().contains(_query),
        )
        .toList();
    final counts = <String, int>{};
    for (final order in context.watch<OrdersProvider>().orders) {
      counts[order.userId] = (counts[order.userId] ?? 0) + 1;
    }
    final text = Theme.of(context).textTheme;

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
                    labelText: 'Pretraži kupce',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
                const SizedBox(height: 12),
                Text(
                  'Ukupno registrovanih kupaca: ${customers.length}',
                  style: text.titleMedium,
                ),
                if (matching.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      customers.isEmpty
                          ? 'Još nema registrovanih kupaca.'
                          : 'Nema kupaca koji odgovaraju pretrazi.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (final customer in matching)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppColors.lightLavender,
                          child: Icon(
                            Icons.person_outline,
                            color: AppColors.purple,
                          ),
                        ),
                        title: Text(
                          customer.fullName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(customer.email),
                            Text(
                              'Broj narudžbina: ${counts[customer.id] ?? 0}',
                            ),
                          ],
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
