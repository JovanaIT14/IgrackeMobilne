import 'order_item_model.dart';

enum PaymentMethod {
  cashOnDelivery('Plaćanje pouzećem'),
  card('Online plaćanje');

  const PaymentMethod(this.label);

  final String label;
}

enum OrderStatus {
  pending('Na čekanju'),
  processing('U obradi'),
  shipped('Poslata'),
  delivered('Isporučena'),
  cancelled('Otkazana');

  const OrderStatus(this.label);

  final String label;
}

class OrderModel {
  OrderModel({
    required this.id,
    required this.userId,
    required List<OrderItemModel> items,
    required this.createdAt,
    required this.totalPrice,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.address,
    required this.city,
    required this.postalCode,
    this.status = OrderStatus.pending,
    this.paymentMethod = PaymentMethod.cashOnDelivery,
    this.isPaid = false,
  }) : items = List.unmodifiable(items);

  final String id;
  final String userId;
  final List<OrderItemModel> items;
  final DateTime createdAt;
  final double totalPrice;
  final String firstName;
  final String lastName;
  final String phone;
  final String address;
  final String city;
  final String postalCode;
  final OrderStatus status;
  final PaymentMethod paymentMethod;
  final bool isPaid;

  OrderModel copyWithStatus(OrderStatus status) {
    return OrderModel(
      id: id,
      userId: userId,
      items: items,
      createdAt: createdAt,
      totalPrice: totalPrice,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      address: address,
      city: city,
      postalCode: postalCode,
      status: status,
      paymentMethod: paymentMethod,
      isPaid: isPaid,
    );
  }

  String get displayNumber => id.startsWith('order-') ? id.substring(6) : id;
}
