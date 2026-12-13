import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:toyland/main.dart';
import 'package:toyland/models/order_model.dart';
import 'package:toyland/providers/cart_provider.dart';
import 'package:toyland/providers/orders_provider.dart';
import 'package:toyland/providers/products_provider.dart';
import 'package:toyland/providers/user_provider.dart';
import 'package:toyland/screens/orders/order_details_screen.dart';
import 'package:toyland/utils/order_date_formatter.dart';
import 'package:toyland/utils/price_formatter.dart';
import 'package:toyland/widgets/orders/order_card.dart';
import 'package:toyland/widgets/orders/order_status_badge.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<BuildContext> _start(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(320, 700));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
  return tester.element(find.byType(NavigationBar));
}

OrderModel _placeOrder(
  CartProvider cart,
  OrdersProvider orders,
  String productId,
) {
  expect(cart.addProduct(productId, 2), isTrue);
  expect(
    orders.placeOrder(
      firstName: 'Ana',
      lastName: 'Anić',
      phone: '064 123 4567',
      address: 'Primjer 5',
      city: 'Novi Sad',
      postalCode: '21000',
      paymentMethod: PaymentMethod.card,
      simulatePayment: () => null,
    ),
    isNull,
  );
  return orders.orders.last;
}

Future<void> _search(WidgetTester tester, String value) async {
  final search = find.byType(TextField);
  await tester.ensureVisible(search);
  await tester.enterText(search, value);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Administrator pretražuje i filtrira narudžbine svih kupaca', (
    tester,
  ) async {
    final context = await _start(tester);
    final user = context.read<UserProvider>();
    final orders = context.read<OrdersProvider>();
    final cart = context.read<CartProvider>();
    final productId = context.read<ProductsProvider>().products.first.id;

    user.login('korisnik@toyland.com', '123456');
    final first = _placeOrder(cart, orders, productId);
    user.register(
      firstName: 'Iva',
      lastName: 'Ivić',
      email: 'iva@example.com',
      password: '123456',
    );
    final second = _placeOrder(cart, orders, productId);
    user.login('admin@toyland.com', 'admin123');
    expect(orders.updateStatus(second.id, OrderStatus.shipped), isTrue);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Pregled i upravljanje narudžbinama'));

    expect(find.text('Ukupno narudžbina: 2'), findsOneWidget);
    final cards = tester.widgetList<OrderCard>(find.byType(OrderCard));
    expect(cards.map((card) => card.order.id), [second.id, first.id]);
    expect(find.text('Marko Petrović'), findsOneWidget);
    expect(find.text('Iva Ivić'), findsOneWidget);
    expect(find.text('Broj artikala: 2'), findsNWidgets(2));
    expect(find.text('Online plaćanje'), findsNWidgets(2));

    await _search(tester, 'PETROVIĆ');
    expect(find.text('Narudžbina 1'), findsOneWidget);
    expect(find.text('Narudžbina 2'), findsNothing);
    final filter = find.byType(DropdownButtonFormField<OrderStatus>);
    await _tap(tester, filter);
    await _tap(tester, find.text('Poslata').last);
    expect(
      find.text('Nema narudžbina koje odgovaraju pretrazi i filteru.'),
      findsOneWidget,
    );

    await _search(tester, '2');
    expect(find.text('Narudžbina 2'), findsOneWidget);
    await _tap(tester, filter);
    await _tap(tester, find.text('Svi statusi').last);
    await _search(tester, '');
    expect(find.byType(OrderCard), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Admin mijenja samo status, a kupac vidi isti status i sačuvane podatke',
    (tester) async {
      final context = await _start(tester);
      final user = context.read<UserProvider>();
      final orders = context.read<OrdersProvider>();
      final products = context.read<ProductsProvider>();
      final product = products.products.first;

      user.login('korisnik@toyland.com', '123456');
      final order = _placeOrder(
        context.read<CartProvider>(),
        orders,
        product.id,
      );
      expect(orders.updateStatus(order.id, OrderStatus.delivered), isFalse);
      user.logout();
      expect(orders.findAccessibleOrder(order.id), isNull);
      expect(orders.updateStatus(order.id, OrderStatus.delivered), isFalse);
      user.login('admin@toyland.com', 'admin123');
      expect(orders.updateStatus('nepoznato', OrderStatus.delivered), isFalse);
      expect(
        products.updateProduct(
          products
              .findById(product.id)!
              .copyWith(title: 'Novi naziv', price: 20),
        ),
        isTrue,
      );
      expect(products.deleteProduct(product.id), isTrue);
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Pregled i upravljanje narudžbinama'));
      await _tap(tester, find.text('Detalji'));
      expect(find.byType(OrderDetailsScreen), findsOneWidget);
      expect(find.text('Narudžbina 1'), findsOneWidget);
      expect(
        find.text(formatOrderDate(order.createdAt, includeTime: true)),
        findsOneWidget,
      );
      expect(find.text('Marko Petrović'), findsOneWidget);
      expect(find.text('korisnik@toyland.com'), findsOneWidget);
      expect(find.text(order.phone), findsOneWidget);
      expect(find.text(order.address), findsOneWidget);
      expect(find.text(product.title), findsOneWidget);
      expect(
        find.text('${formatPrice(product.price)} po komadu'),
        findsOneWidget,
      );
      expect(find.text('Količina: 2'), findsOneWidget);
      expect(
        find.text('Iznos stavke: ${formatPrice(order.totalPrice)}'),
        findsOneWidget,
      );
      expect(
        find.text('Ukupno: ${formatPrice(order.totalPrice)}'),
        findsOneWidget,
      );
      expect(find.text('Plaćeno'), findsOneWidget);

      final save = find.widgetWithText(FilledButton, 'Sačuvaj status');
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await _tap(tester, find.byType(DropdownButtonFormField<OrderStatus>));
      await _tap(tester, find.text('Otkazana').last);
      await _tap(tester, save);
      expect(
        find.text('Status narudžbine je uspješno izmijenjen.'),
        findsOneWidget,
      );
      expect(
        tester.widget<OrderStatusBadge>(find.byType(OrderStatusBadge)).status,
        OrderStatus.cancelled,
      );
      expect(orders.orders.single.isPaid, isTrue);
      expect(orders.orders.single.items.single.unitPrice, product.price);
      expect(orders.orders.single.totalPrice, order.totalPrice);
      expect(orders.orders.single.address, order.address);

      await tester.pump(const Duration(seconds: 5));
      await _tap(tester, find.byType(BackButton));
      expect(find.text('Otkazana'), findsOneWidget);
      await _tap(tester, find.byType(BackButton));
      await _tap(tester, find.text('Odjavi se'));
      user.login('korisnik@toyland.com', '123456');
      await tester.pumpAndSettle();
      await _tap(tester, find.widgetWithText(NavigationDestination, 'Profil'));
      await _tap(tester, find.text('Moje narudžbine'));
      expect(find.text('Otkazana'), findsOneWidget);
      await _tap(tester, find.text('Pogledaj detalje'));
      expect(find.text('Otkazana'), findsOneWidget);
      expect(find.text('Plaćeno'), findsOneWidget);
      expect(find.text('Sačuvaj status'), findsNothing);
      expect(find.text('korisnik@toyland.com'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Prikaz kupaca, broj narudžbina, pretraga i prazna stanja', (
    tester,
  ) async {
    final context = await _start(tester);
    final user = context.read<UserProvider>();
    final orders = context.read<OrdersProvider>();
    final cart = context.read<CartProvider>();
    final product = context.read<ProductsProvider>().products.first;
    user.login('admin@toyland.com', 'admin123');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Pregled i upravljanje narudžbinama'));
    expect(find.text('Još nema kreiranih narudžbina.'), findsOneWidget);
    expect(find.text('Ukupno narudžbina: 0'), findsOneWidget);
    await _tap(tester, find.byType(BackButton));

    user.login('korisnik@toyland.com', '123456');
    _placeOrder(cart, orders, product.id);
    user.register(
      firstName: 'Iva',
      lastName: 'Ivić',
      email: 'iva@example.com',
      password: '123456',
    );
    user.login('admin@toyland.com', 'admin123');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Pregled registrovanih kupaca'));

    expect(find.text('Ukupno registrovanih kupaca: 2'), findsOneWidget);
    expect(find.text('admin@toyland.com'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Marko Petrović'), findsOneWidget);
    final marko = find.widgetWithText(ListTile, 'korisnik@toyland.com');
    expect(
      find.descendant(of: marko, matching: find.text('Broj narudžbina: 1')),
      findsOneWidget,
    );
    final iva = find.widgetWithText(ListTile, 'iva@example.com');
    expect(
      find.descendant(of: iva, matching: find.text('Broj narudžbina: 0')),
      findsOneWidget,
    );

    for (final query in ['IVA', 'IVIĆ', 'IVA@EXAMPLE.COM']) {
      await _search(tester, query);
      expect(iva, findsOneWidget);
      expect(marko, findsNothing);
    }
    await _search(tester, 'nepoznat kupac');
    expect(find.text('Nema kupaca koji odgovaraju pretrazi.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
