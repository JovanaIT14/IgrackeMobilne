import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../widgets/placeholder_screen_content.dart';
import 'auth/login_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (context.watch<UserProvider>().isLoggedIn) {
      return const PlaceholderScreenContent(title: 'Korpa');
    }

    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text('Korpa', style: text.headlineMedium),
            const SizedBox(height: 8),
            const Text(
              'Za korištenje korpe potrebno je da se prijavite.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              ),
              child: const Text('Prijavi se'),
            ),
          ],
        ),
      ),
    );
  }
}
