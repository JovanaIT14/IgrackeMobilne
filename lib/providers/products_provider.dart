import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../services/products_service.dart';

class ProductsProvider extends ChangeNotifier {
  ProductsProvider(this._service);

  final ProductsService _service;
  List<ProductModel> _products = const [];

  List<ProductModel> get products => _products;

  Future<void> loadProducts() async {
    _products = List.unmodifiable(await _service.fetchProducts());
    notifyListeners();
  }

  bool reduceStock(Map<String, int> quantities) {
    if (quantities.isEmpty) return false;
    final updated = <String, ProductModel>{};
    for (final entry in quantities.entries) {
      final product = findById(entry.key);
      if (product == null ||
          entry.value < 1 ||
          entry.value > product.stockQuantity) {
        return false;
      }
      updated[entry.key] = product.copyWith(
        stockQuantity: product.stockQuantity - entry.value,
      );
    }

    _products = List.unmodifiable(
      _products.map((product) => updated[product.id] ?? product),
    );
    notifyListeners();
    return true;
  }

  ProductModel? findById(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }
}
