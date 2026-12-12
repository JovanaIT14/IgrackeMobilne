import 'package:flutter_test/flutter_test.dart';
import 'package:toyland/data/demo_products.dart';
import 'package:toyland/models/order_model.dart';
import 'package:toyland/models/product_model.dart';
import 'package:toyland/providers/cart_provider.dart';
import 'package:toyland/providers/orders_provider.dart';
import 'package:toyland/providers/products_provider.dart';
import 'package:toyland/providers/user_provider.dart';
import 'package:toyland/services/auth_service.dart';
import 'package:toyland/services/products_service.dart';

class _TestProductsService implements ProductsService {
  List<ProductModel> products = demoProducts;

  @override
  Future<List<ProductModel>> fetchProducts() async => products;
}

void main() {
  final first = demoProducts[0];
  final second = demoProducts[1];
  late _TestProductsService service;
  late ProductsProvider products;
  late UserProvider user;
  late CartProvider cart;
  late OrdersProvider orders;

  String? placeOrder() => orders.placeOrder(
    firstName: 'Ana',
    lastName: 'Anić',
    phone: '+381 64 123 4567',
    address: 'Primjer 5',
    city: 'Novi Sad',
    postalCode: '21000',
  );

  setUp(() async {
    service = _TestProductsService();
    products = ProductsProvider(service);
    await products.loadProducts();
    user = UserProvider(AuthService());
    user.login('korisnik@toyland.com', '123456');
    cart = CartProvider(products, user);
    orders = OrdersProvider(user, cart, products);
  });

  tearDown(() {
    orders.dispose();
    cart.dispose();
    user.dispose();
    products.dispose();
  });

  test(
    'Narudžbina pamti stavke i cijene, umanjuje zalihe i prazni korpu',
    () async {
      cart.addProduct(first.id, 2);
      cart.addProduct(second.id, second.stockQuantity);
      final customerId = user.currentUser!.id;
      expect(placeOrder(), isNull);

      final order = orders.orders.single;
      expect(order.userId, customerId);
      expect(order.status, OrderStatus.pending);
      expect(order.createdAt, isNotNull);
      expect(order.firstName, 'Ana');
      expect(order.lastName, 'Anić');
      expect(order.phone, '+381 64 123 4567');
      expect(order.address, 'Primjer 5');
      expect(order.city, 'Novi Sad');
      expect(order.postalCode, '21000');
      expect(
        order.totalPrice,
        first.price * 2 + second.price * second.stockQuantity,
      );
      expect(order.items.first.totalPrice, first.price * 2);
      expect(
        products.findById(first.id)?.stockQuantity,
        first.stockQuantity - 2,
      );
      expect(products.findById(second.id)?.stockQuantity, 0);
      expect(cart.items, isEmpty);
      expect(placeOrder(), isNotNull);
      expect(orders.orders, hasLength(1));

      service.products = [first.copyWith(title: 'Novi naziv', price: 1)];
      await products.loadProducts();
      expect(order.items.first.productId, first.id);
      expect(order.items.first.productName, first.title);
      expect(order.items.first.unitPrice, first.price);
      expect(order.items.last.productName, second.title);
    },
  );

  test('Nedovoljna zaliha ostavlja sve stavke korpe i preostale zalihe', () {
    cart.addProduct(first.id, 2);
    cart.addProduct(second.id, 2);
    products.reduceStock({second.id: second.stockQuantity - 1});
    expect(placeOrder(), 'Nema dovoljno zaliha za odabrane količine.');
    expect(products.findById(first.id)?.stockQuantity, first.stockQuantity);
    expect(products.findById(second.id)?.stockQuantity, 1);
    expect(cart.items.map((item) => item.quantity), [2, 2]);
    expect(orders.orders, isEmpty);
  });

  test(
    'Nedostupan proizvod, gost i administrator ne mogu kreirati narudžbinu',
    () async {
      cart.addProduct(first.id, 1);
      cart.addProduct(second.id, 1);
      service.products = [first];
      await products.loadProducts();
      expect(placeOrder(), 'Jedan od proizvoda više nije dostupan.');
      expect(cart.items, hasLength(2));
      expect(products.findById(first.id)?.stockQuantity, first.stockQuantity);

      user.logout();
      expect(
        placeOrder(),
        'Prijavite se kao kupac da biste naručili proizvode.',
      );
      user.login('admin@toyland.com', 'admin123');
      expect(
        placeOrder(),
        'Prijavite se kao kupac da biste naručili proizvode.',
      );
      expect(orders.orders, isEmpty);
    },
  );

  test('Narudžbine preživljavaju odjavu i razdvajaju se po ID-u kupca', () {
    final originalId = user.currentUser!.id;
    cart.addProduct(first.id, 1);
    expect(placeOrder(), isNull);
    user.logout();
    expect(orders.ordersForUser(originalId), hasLength(1));
    user.register(
      firstName: 'Ana',
      lastName: 'Anić',
      email: 'ana@example.com',
      password: '123456',
    );
    final secondId = user.currentUser!.id;
    expect(orders.ordersForUser(secondId), isEmpty);

    cart.addProduct(second.id, 1);
    expect(placeOrder(), isNull);
    expect(orders.ordersForUser(originalId).single.userId, originalId);
    expect(orders.ordersForUser(secondId).single.userId, secondId);
    expect(orders.orders.map((order) => order.id).toSet(), hasLength(2));
  });
}
