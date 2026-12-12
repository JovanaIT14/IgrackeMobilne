import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import 'auth/login_screen.dart';
import 'auth/register_screen.dart';
import 'orders/orders_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onOpenCatalog});

  final VoidCallback onOpenCatalog;

  Future<void> _openOrders(BuildContext context) async {
    final openCatalog = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const OrdersScreen()));
    if (openCatalog == true && context.mounted) onOpenCatalog();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.currentUser;
    final text = Theme.of(context).textTheme;

    if (user != null) {
      return _customerProfile(context, user, userProvider.logout);
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.person_outline,
                size: 54,
                color: AppColors.purple,
              ),
              const SizedBox(height: 12),
              Text(
                'Profil',
                textAlign: TextAlign.center,
                style: text.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Niste prijavljeni.',
                textAlign: TextAlign.center,
                style: text.bodyLarge,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
                child: const Text('Prijavi se'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                ),
                child: const Text('Registruj se'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _customerProfile(
    BuildContext context,
    UserModel user,
    VoidCallback logout,
  ) {
    final text = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.lightLavender,
                foregroundColor: AppColors.purple,
                child: Icon(Icons.person_outline, size: 36),
              ),
              const SizedBox(height: 12),
              Text(
                user.fullName,
                style: text.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                user.email,
                style: text.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Text('Lični podaci', style: text.titleLarge),
                      Text('Ime: ${user.firstName}'),
                      Text('Prezime: ${user.lastName}'),
                      Text('Email adresa: ${user.email}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: const Icon(
                    Icons.receipt_long_outlined,
                    color: AppColors.purple,
                  ),
                  title: const Text('Moje narudžbine'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openOrders(context),
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton(onPressed: logout, child: const Text('Odjavi se')),
            ],
          ),
        ),
      ),
    );
  }
}
