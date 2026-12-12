import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:toyland/data/demo_products.dart';
import 'package:toyland/main.dart';
import 'package:toyland/providers/cart_provider.dart';
import 'package:toyland/providers/orders_provider.dart';
import 'package:toyland/providers/products_provider.dart';
import 'package:toyland/providers/user_provider.dart';
import 'package:toyland/screens/admin/admin_orders_screen.dart';
import 'package:toyland/screens/admin/admin_products_screen.dart';
import 'package:toyland/screens/admin/admin_screen.dart';
import 'package:toyland/screens/admin/admin_users_screen.dart';

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Finder _stat(String label) => find.widgetWithText(Card, label).first;

void _expectStat(String label, int value) {
  expect(
    find.descendant(of: _stat(label), matching: find.text('$value')),
    findsOneWidget,
  );
}

void main() {
  testWidgets('Administrator vidi trenutnu statistiku i odjava čuva podatke', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(NavigationBar));
    final user = context.read<UserProvider>();
    final products = context.read<ProductsProvider>();
    final cart = context.read<CartProvider>();
    final orders = context.read<OrdersProvider>();

    expect(user.login('admin@toyland.com', 'admin123'), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Toyland'), findsOneWidget);
    expect(find.text('Administratorski panel'), findsOneWidget);
    expect(find.text('Dobro došli, Admin Toyland.'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    _expectStat('Proizvodi', 12);
    _expectStat('Narudžbine', 0);
    _expectStat('Kupci', 1);
    _expectStat('Rasprodato', 0);
    expect(
      tester.getTopLeft(_stat('Proizvodi')).dy,
      tester.getTopLeft(_stat('Narudžbine')).dy,
    );
    expect(
      tester.getTopLeft(_stat('Kupci')).dy,
      tester.getTopLeft(_stat('Rasprodato')).dy,
    );
    expect(
      tester.getTopLeft(_stat('Kupci')).dy,
      greaterThan(tester.getTopLeft(_stat('Proizvodi')).dy),
    );
    expect(tester.takeException(), isNull);

    await _tap(tester, find.text('Odjavi se'));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(AdminScreen, skipOffstage: false), findsNothing);
    expect(
      await tester.state<NavigatorState>(find.byType(Navigator)).maybePop(),
      isFalse,
    );
    expect(user.isLoggedIn, isFalse);

    expect(
      user.register(
        firstName: 'Ana',
        lastName: 'Anić',
        email: 'ana@example.com',
        password: '123456',
      ),
      isTrue,
    );
    final product = demoProducts.first;
    expect(cart.addProduct(product.id, product.stockQuantity), isTrue);
    expect(
      orders.placeOrder(
        firstName: 'Ana',
        lastName: 'Anić',
        phone: '064 123 4567',
        address: 'Primjer 5',
        city: 'Novi Sad',
        postalCode: '21000',
      ),
      isNull,
    );
    expect(user.login('admin@toyland.com', 'admin123'), isTrue);
    await tester.pumpAndSettle();

    _expectStat('Proizvodi', 12);
    _expectStat('Narudžbine', 1);
    _expectStat('Kupci', 2);
    _expectStat('Rasprodato', 1);
    final second = demoProducts[1];
    expect(products.reduceStock({second.id: second.stockQuantity}), isTrue);
    await tester.pumpAndSettle();
    _expectStat('Rasprodato', 2);

    await _tap(tester, find.text('Odjavi se'));
    expect(user.isLoggedIn, isFalse);
    expect(products.products, hasLength(12));
    expect(products.findById(product.id)?.stockQuantity, 0);
    expect(orders.orders, hasLength(1));
    expect(user.customerCount, 2);
    expect(user.login('ana@example.com', '123456'), isTrue);
  });

  testWidgets(
    'Kartice otvaraju sva tri administratorska ekrana i vraćaju na panel',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const MyApp());
      final context = tester.element(find.byType(NavigationBar));
      context.read<UserProvider>().login('admin@toyland.com', 'admin123');
      await tester.pumpAndSettle();

      final descriptions = [
        'Dodavanje, izmjena i brisanje proizvoda',
        'Pregled i upravljanje narudžbinama',
        'Pregled registrovanih kupaca',
      ];
      final screens = [
        AdminProductsScreen,
        AdminOrdersScreen,
        AdminUsersScreen,
      ];
      final titles = ['Proizvodi', 'Narudžbine', 'Korisnici'];
      for (var i = 0; i < screens.length; i++) {
        await _tap(tester, find.text(descriptions[i]));
        expect(find.byType(screens[i]), findsOneWidget);
        expect(find.widgetWithText(AppBar, titles[i]), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
        await _tap(tester, find.byType(BackButton));
        expect(find.text('Administratorski panel'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Gost i kupac dobijaju odbijenicu pri direktnom otvaranju admin ekrana',
    (tester) async {
      await tester.pumpWidget(const MyApp());
      final context = tester.element(find.byType(NavigationBar));
      final user = context.read<UserProvider>();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      const screens = [
        AdminScreen(),
        AdminProductsScreen(),
        AdminOrdersScreen(),
        AdminUsersScreen(),
      ];

      for (final loggedIn in [false, true]) {
        if (loggedIn) user.login('korisnik@toyland.com', '123456');
        await tester.pumpAndSettle();
        for (final screen in screens) {
          navigator.push<void>(MaterialPageRoute(builder: (_) => screen));
          await tester.pumpAndSettle();
          expect(
            find.text('Pristup je dozvoljen samo administratoru.'),
            findsOneWidget,
          );
          expect(find.text('Pregled prodavnice'), findsNothing);
          await _tap(tester, find.byType(BackButton));
          expect(find.byType(NavigationBar), findsOneWidget);
        }
      }
    },
  );
}
