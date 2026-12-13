import 'package:flutter/foundation.dart';

import '../models/order_item_model.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';
import 'cart_provider.dart';
import 'products_provider.dart';
import 'user_provider.dart';

class OrdersProvider extends ChangeNotifier {
  OrdersProvider(this._user, this._cart, this._products);

  final UserProvider _user;
  final CartProvider _cart;
  final ProductsProvider _products;
  final _orders = <OrderModel>[];
  bool _creatingOrder = false;

  List<OrderModel> get orders => List.unmodifiable(_orders);

  List<OrderModel> ordersForUser(String userId) {
    return _orders.where((order) => order.userId == userId).toList();
  }

  OrderModel? findAccessibleOrder(String orderId) {
    final user = _user.currentUser;
    if (user == null) return null;

    for (final order in _orders) {
      if (order.id == orderId && (_user.isAdmin || order.userId == user.id)) {
        return order;
      }
    }
    return null;
  }

  bool updateStatus(String orderId, OrderStatus status) {
    if (!_user.isAdmin) return false;

    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index < 0 || _orders[index].status == status) return false;

    _orders[index] = _orders[index].copyWithStatus(status);
    notifyListeners();
    return true;
  }

  String? placeOrder({
    required String firstName,
    required String lastName,
    required String phone,
    required String address,
    required String city,
    required String postalCode,
    PaymentMethod paymentMethod = PaymentMethod.cashOnDelivery,
    String? Function()? simulatePayment,
  }) {
    if (_creatingOrder) return 'Kreiranje narudžbine je u toku.';

    final user = _user.currentUser;
    if (user == null || user.role != UserRole.customer) {
      return 'Prijavite se kao kupac da biste naručili proizvode.';
    }

    final cartItems = _cart.items;
    if (cartItems.isEmpty) return 'Vaša korpa je prazna.';

    final orderItems = <OrderItemModel>[];
    final quantities = <String, int>{};
    var total = 0.0;

    for (final cartItem in cartItems) {
      final product = _products.findById(cartItem.productId);
      if (product == null) {
        return 'Jedan od proizvoda više nije dostupan.';
      }

      if (cartItem.quantity < 1 || cartItem.quantity > product.stockQuantity) {
        return 'Nema dovoljno zaliha za odabrane količine.';
      }

      final item = OrderItemModel(
        productId: product.id,
        productName: product.title,
        unitPrice: product.price,
        quantity: cartItem.quantity,
      );
      orderItems.add(item);
      quantities[product.id] = item.quantity;
      total += item.totalPrice;
    }

    _creatingOrder = true;
    try {
      if (paymentMethod == PaymentMethod.card) {
        if (simulatePayment == null) {
          return 'Potvrdite demonstraciono plaćanje.';
        }
        final paymentError = simulatePayment();
        if (paymentError != null) return paymentError;
      }

      if (!_products.reduceStock(quantities)) {
        return 'Nema dovoljno zaliha za odabrane količine.';
      }

      _orders.add(
        OrderModel(
          id: 'order-${_orders.length + 1}',
          userId: user.id,
          items: orderItems,
          createdAt: DateTime.now(),
          totalPrice: total,
          firstName: firstName.trim(),
          lastName: lastName.trim(),
          phone: phone.trim(),
          address: address.trim(),
          city: city.trim(),
          postalCode: postalCode.trim(),
          paymentMethod: paymentMethod,
          isPaid: paymentMethod == PaymentMethod.card,
        ),
      );
      _cart.clear();
      notifyListeners();
      return null;
    } finally {
      _creatingOrder = false;
    }
  }
}
