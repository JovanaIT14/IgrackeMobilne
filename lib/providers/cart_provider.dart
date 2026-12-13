import 'package:flutter/foundation.dart';

import '../models/cart_item_model.dart';
import 'products_provider.dart';
import 'user_provider.dart';

class CartProvider extends ChangeNotifier {
  CartProvider(this._products, this._user) {
    _customerId = _activeCustomerId;
    _user.addListener(_checkCustomer);
    _products.addListener(_removeDeletedProducts);
  }

  final ProductsProvider _products;
  final UserProvider _user;
  final _items = <String, CartItemModel>{};
  String? _customerId;

  String? get _activeCustomerId => _user.isAdmin ? null : _user.currentUser?.id;

  List<CartItemModel> get items => List.unmodifiable(_items.values);

  int get itemCount {
    var count = 0;
    for (final item in _items.values) {
      count += item.quantity;
    }
    return count;
  }

  double get totalPrice {
    var total = 0.0;
    for (final item in _items.values) {
      final price = _products.findById(item.productId)?.price ?? 0;
      total += price * item.quantity;
    }
    return total;
  }

  bool addProduct(String productId, int quantity) {
    if (quantity < 1) return false;
    final existing = _items[productId]?.quantity ?? 0;
    return _setQuantity(productId, existing + quantity);
  }

  bool updateQuantity(String productId, int quantity) {
    if (!_items.containsKey(productId)) return false;
    return _setQuantity(productId, quantity);
  }

  bool _setQuantity(String productId, int quantity) {
    final stock = _products.findById(productId)?.stockQuantity ?? 0;
    if (_activeCustomerId == null || quantity < 1 || quantity > stock) {
      return false;
    }
    if (_items[productId]?.quantity == quantity) return true;
    _items[productId] = CartItemModel(productId: productId, quantity: quantity);
    notifyListeners();
    return true;
  }

  void removeProduct(String productId) {
    if (_activeCustomerId != null && _items.remove(productId) != null) {
      notifyListeners();
    }
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }

  void _checkCustomer() {
    final customerId = _activeCustomerId;
    if (customerId == _customerId) return;
    _customerId = customerId;
    clear();
  }

  void _removeDeletedProducts() {
    final previousLength = _items.length;
    _items.removeWhere((id, _) => _products.findById(id) == null);
    if (_items.length != previousLength) notifyListeners();
  }

  @override
  void dispose() {
    _products.removeListener(_removeDeletedProducts);
    _user.removeListener(_checkCustomer);
    super.dispose();
  }
}
