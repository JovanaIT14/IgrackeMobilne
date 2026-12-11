import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

class EmptyProductsView extends StatelessWidget {
  const EmptyProductsView({super.key, required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        child: Column(
          children: [
            const Icon(Icons.search_off, color: AppColors.purple, size: 42),
            const SizedBox(height: 12),
            Text(
              'Nema pronađenih proizvoda',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: onReset,
              child: const Text(
                'Poništi pretragu i filtere',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
