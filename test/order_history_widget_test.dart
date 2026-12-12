import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:toyland/data/demo_products.dart';
import 'package:toyland/main.dart';
import 'package:toyland/models/order_model.dart';
import 'package:toyland/providers/cart_provider.dart';
import 'package:toyland/providers/orders_provider.dart';
import 'package:toyland/providers/user_provider.dart';
import 'package:toyland/screens/orders/order_details_screen.dart';
import 'package:toyland/screens/orders/orders_screen.dart';
import 'package:toyland/screens/profile_screen.dart';
import 'package:toyland/utils/order_date_formatter.dart';
import 'package:toyland/widgets/orders/order_card.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<BuildContext> _openProfile(WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
  final context = tester.element(find.byType(NavigationBar));
  context.read<UserProvider>().login('korisnik@toyland.com', '123456');
  await tester.pumpAndSettle();
  await _tap(tester, find.widgetWithText(NavigationDestination, 'Profil'));
  return context;
}

OrderModel _placeOrder(
  BuildContext context, {
  int productIndex = 0,
  PaymentMethod method = PaymentMethod.cashOnDelivery,
}) {
  final orders = context.read<OrdersProvider>();
  final cart = context.read<CartProvider>();
  expect(cart.addProduct(demoProducts[productIndex].id, 2), isTrue);
  final error = orders.placeOrder(
    firstName: 'Ana',
    lastName: 'Anić',
    phone: '064 123 4567',
    address: 'Primjer 5',
    city: 'Novi Sad',
    postalCode: '21000',
    paymentMethod: method,
    simulatePayment: method == PaymentMethod.card ? () => null : null,
  );
  expect(error, isNull);
  return orders.orders.last;
}

void main() {
  testWidgets(
    'Profil prikazuje podatke kupca i vodi iz prazne istorije u katalog',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _openProfile(tester);

      expect(find.byType(CircleAvatar), findsOneWidget);
      expect(find.text('Marko Petrović'), findsOneWidget);
      expect(find.text('korisnik@toyland.com'), findsOneWidget);
      expect(find.text('Lični podaci'), findsOneWidget);
      expect(find.text('Ime: Marko'), findsOneWidget);
      expect(find.text('Prezime: Petrović'), findsOneWidget);
      expect(find.text('Email adresa: korisnik@toyland.com'), findsOneWidget);

      await _tap(tester, find.text('Moje narudžbine'));
      expect(find.byType(OrdersScreen), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Još uvijek nemate narudžbina'), findsOneWidget);
      await _tap(tester, find.byType(BackButton));
      expect(find.byType(ProfileScreen).hitTestable(), findsOneWidget);

      await _tap(tester, find.text('Moje narudžbine'));
      await _tap(tester, find.text('Pregledaj proizvode'));
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );
      expect(find.byType(OrdersScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Narudžbine su sortirane i prikazuju sačuvane detalje i podatke o plaćanju',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final context = await _openProfile(tester);
      final first = _placeOrder(context);
      final latest = _placeOrder(
        context,
        productIndex: 1,
        method: PaymentMethod.card,
      );
      await _tap(tester, find.text('Moje narudžbine'));

      final cards = find.byType(OrderCard);
      expect(cards, findsNWidgets(2));
      expect(find.text('Narudžbina 1'), findsOneWidget);
      expect(find.text('Narudžbina 2'), findsOneWidget);
      expect(latest.id, 'order-2');
      expect(tester.widget<OrderCard>(cards.first).order.id, latest.id);
      expect(tester.widget<OrderCard>(cards.last).order.id, first.id);
      expect(find.text('Broj artikala: 2'), findsNWidgets(2));
      expect(find.text('Na čekanju'), findsNWidgets(2));
      expect(find.text('Plaćanje pouzećem'), findsOneWidget);
      expect(find.text('Online plaćanje'), findsOneWidget);

      await _tap(tester, find.text('Pogledaj detalje').first);
      expect(find.byType(OrderDetailsScreen), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Narudžbina 2'), findsOneWidget);
      expect(
        find.text(formatOrderDate(latest.createdAt, includeTime: true)),
        findsOneWidget,
      );
      expect(find.text('Na čekanju'), findsOneWidget);
      expect(find.text('Plišani zec'), findsOneWidget);
      expect(find.text('1.890 RSD po komadu'), findsOneWidget);
      expect(find.text('Količina: 2'), findsOneWidget);
      expect(find.text('Iznos stavke: 3.780 RSD'), findsOneWidget);
      expect(find.text('Ukupno: 3.780 RSD'), findsOneWidget);
      expect(find.text('Ana Anić'), findsOneWidget);
      expect(find.text('064 123 4567'), findsOneWidget);
      expect(find.text('Primjer 5'), findsOneWidget);
      expect(find.text('21000 Novi Sad'), findsOneWidget);
      expect(find.text('Online plaćanje'), findsOneWidget);
      expect(find.text('Plaćeno'), findsOneWidget);

      await _tap(tester, find.byType(BackButton));
      expect(find.byType(OrdersScreen), findsOneWidget);
      await _tap(tester, find.text('Narudžbina 1'));
      expect(find.text('Plaćanje pouzećem'), findsOneWidget);
      expect(find.text('Nije plaćeno'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Drugi kupac ne vidi tuđu narudžbinu ni preko direktnog ID-a', (
    tester,
  ) async {
    final context = await _openProfile(tester);
    final user = context.read<UserProvider>();
    final first = _placeOrder(context);
    await _tap(tester, find.text('Odjavi se'));
    expect(find.text('Niste prijavljeni.'), findsOneWidget);
    user.register(
      firstName: 'Iva',
      lastName: 'Ivić',
      email: 'iva@example.com',
      password: '123456',
    );
    _placeOrder(context, productIndex: 1);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Moje narudžbine'));
    expect(find.text('Narudžbina 1'), findsNothing);
    expect(find.text('Narudžbina 2'), findsOneWidget);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push<void>(
      MaterialPageRoute(builder: (_) => OrderDetailsScreen(orderId: first.id)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Narudžbina nije dostupna.'), findsOneWidget);
    expect(find.text(first.address), findsNothing);
    await _tap(tester, find.byType(BackButton));
    await _tap(tester, find.byType(BackButton));

    await _tap(tester, find.text('Odjavi se'));
    user.login('korisnik@toyland.com', '123456');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Moje narudžbine'));
    expect(find.text('Narudžbina 1'), findsOneWidget);
    expect(find.text('Narudžbina 2'), findsNothing);
  });
}
