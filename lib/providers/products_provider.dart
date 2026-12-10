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

  ProductModel? findById(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  List<ProductModel> findByCategory(String category) {
    final categoryName = category.trim().toLowerCase();
    return _products
        .where((product) => product.category.toLowerCase() == categoryName)
        .toList();
  }
}
