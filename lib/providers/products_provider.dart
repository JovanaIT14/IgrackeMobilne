import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../services/products_service.dart';
import 'user_provider.dart';

class ProductsProvider extends ChangeNotifier {
  ProductsProvider(this._service, {this.user});

  final ProductsService _service;
  final UserProvider? user;
  final _usedIds = <String>{};
  List<ProductModel> _products = const [];
  var _nextId = 1;

  List<ProductModel> get products => _products;

  Future<void> loadProducts() async {
    _products = List.unmodifiable(await _service.fetchProducts());
    _usedIds.addAll(_products.map((product) => product.id));
    notifyListeners();
  }

  bool addProduct(ProductModel product) {
    if (user?.isAdmin != true) return false;
    String id;
    do {
      id = 'product-${_nextId++}';
    } while (_usedIds.contains(id));

    _usedIds.add(id);
    _save([..._products, product.copyWith(id: id)]);
    return true;
  }

  bool updateProduct(ProductModel product) {
    if (user?.isAdmin != true) return false;
    final index = _products.indexWhere((item) => item.id == product.id);
    if (index < 0) return false;
    final updated = _products.toList();
    updated[index] = product;
    _save(updated);
    return true;
  }

  bool deleteProduct(String productId) {
    if (user?.isAdmin != true || findById(productId) == null) return false;
    _save(_products.where((product) => product.id != productId).toList());
    return true;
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

    _save([for (final product in _products) updated[product.id] ?? product]);
    return true;
  }

  void _save(List<ProductModel> products) {
    _service.saveProducts(products);
    _products = List.unmodifiable(products);
    notifyListeners();
  }

  ProductModel? findById(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }
}
