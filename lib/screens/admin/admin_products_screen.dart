import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product_model.dart';
import '../../providers/products_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/admin_product_card.dart';
import 'add_edit_product_screen.dart';
import 'admin_section_scaffold.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  String _query = '';

  Future<void> _openForm([ProductModel? product]) async {
    final message = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => AddEditProductScreen(product: product)),
    );
    if (mounted && message != null) _showMessage(message);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmDelete(ProductModel product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Obrisati proizvod?'),
        content: Text('Da li želite da obrišete proizvod „${product.title}“?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Otkaži'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFA33D46),
              foregroundColor: Colors.white,
            ),
            child: const Text('Obriši'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    if (context.read<ProductsProvider>().deleteProduct(product.id)) {
      _showMessage('Proizvod je uspješno obrisan.');
    }
  }

  @override
  Widget build(BuildContext context) {
    const title = 'Proizvodi';
    if (!context.watch<UserProvider>().isAdmin) {
      return const AdminSectionScaffold(title: title);
    }

    final products = context.watch<ProductsProvider>().products;
    final matching = products
        .where((product) => product.title.toLowerCase().contains(_query))
        .toList();
    final text = Theme.of(context).textTheme;

    return AdminSectionScaffold(
      title: title,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Pretraži po nazivu',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) =>
                        setState(() => _query = value.trim().toLowerCase()),
                  ),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Text(
                        'Ukupno proizvoda: ${products.length}',
                        style: text.titleMedium,
                      ),
                      FilledButton.icon(
                        onPressed: () => _openForm(),
                        icon: const Icon(Icons.add),
                        label: const Text('Dodaj proizvod'),
                      ),
                    ],
                  ),
                  if (matching.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        _query.isEmpty
                            ? 'U katalogu još nema proizvoda.'
                            : 'Nema proizvoda koji odgovaraju pretrazi.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  for (final product in matching)
                    AdminProductCard(
                      key: ValueKey(product.id),
                      product: product,
                      onEdit: () => _openForm(product),
                      onDelete: () => _confirmDelete(product),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
