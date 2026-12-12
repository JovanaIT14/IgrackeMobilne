import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:toyland/data/demo_products.dart';
import 'package:toyland/main.dart';
import 'package:toyland/models/order_model.dart';
import 'package:toyland/providers/cart_provider.dart';
import 'package:toyland/providers/orders_provider.dart';
import 'package:toyland/providers/products_provider.dart';
import 'package:toyland/providers/user_provider.dart';
import 'package:toyland/screens/checkout_screen.dart';
import 'package:toyland/widgets/card_payment_form.dart';

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.pumpAndSettle();
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _openCheckout(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(320, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
  final root = tester.element(find.byType(NavigationBar));
  root.read<UserProvider>().login('korisnik@toyland.com', '123456');
  root.read<CartProvider>().addProduct(demoProducts.first.id, 2);
  await tester.pumpAndSettle();
  await _tap(tester, find.widgetWithText(NavigationDestination, 'Korpa'));
  await _tap(tester, find.text('Nastavi na naručivanje'));
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(2), '064 123 4567');
  await tester.enterText(fields.at(3), 'Primjer 5');
  await tester.enterText(fields.at(4), 'Novi Sad');
  await tester.enterText(fields.at(5), '21000');
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Forma provjerava isporuku, potvrđuje narudžbinu i vraća u praznu korpu',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      final root = tester.element(find.byType(NavigationBar));
      root.read<UserProvider>().login('korisnik@toyland.com', '123456');
      root.read<CartProvider>().addProduct(demoProducts.first.id, 2);
      final orders = root.read<OrdersProvider>();
      await tester.pumpAndSettle();
      await _tap(tester, find.widgetWithText(NavigationDestination, 'Korpa'));
      await _tap(tester, find.text('Nastavi na naručivanje'));

      expect(find.byType(CheckoutScreen), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Marko'), findsOneWidget);
      expect(find.text('Petrović'), findsOneWidget);
      expect(find.text('2 × Plišani medvjedić'), findsOneWidget);
      expect(find.text('Ukupno: 3.180 RSD'), findsOneWidget);
      expect(find.text('Plaćanje pouzećem'), findsOneWidget);

      final submit = find.text('Potvrdi narudžbinu');
      await _tap(tester, submit);
      expect(find.text('Popunite ovo polje.'), findsNWidgets(4));
      expect(orders.orders, isEmpty);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Ana');
      await tester.enterText(fields.at(2), 'nije broj');
      await tester.enterText(fields.at(3), 'Primjer 5');
      await tester.enterText(fields.at(4), 'Novi Sad');
      await tester.enterText(fields.at(5), '21A00');
      await _tap(tester, submit);
      expect(find.text('Unesite ispravan broj telefona.'), findsOneWidget);
      expect(
        find.text('Poštanski broj mora sadržati samo cifre.'),
        findsOneWidget,
      );
      expect(orders.orders, isEmpty);

      await tester.enterText(fields.at(2), '+381 (64) 123-4567');
      await tester.enterText(fields.at(5), '21000');
      await _tap(tester, submit);
      expect(find.text('Narudžbina je uspješno kreirana.'), findsOneWidget);
      expect(orders.orders.single.firstName, 'Ana');
      expect(orders.orders.single.totalPrice, 3180);
      expect(orders.orders.single.paymentMethod, PaymentMethod.cashOnDelivery);
      expect(orders.orders.single.isPaid, isFalse);
      expect(orders.orders.single.status, OrderStatus.pending);
      await _tap(tester, find.text('U redu'));
      expect(find.byType(CheckoutScreen), findsNothing);
      expect(find.text('Vaša korpa je prazna.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Izbor kartice prikazuje prazna polja i provjerava njihov format',
    (tester) async {
      await _openCheckout(tester);
      expect(find.byType(CardPaymentForm), findsNothing);
      await _tap(tester, find.text('Online plaćanje'));
      final fields = find.descendant(
        of: find.byType(CardPaymentForm),
        matching: find.byType(EditableText),
      );
      expect(fields, findsNWidgets(4));
      expect(
        tester
            .widgetList<EditableText>(fields)
            .every((field) => field.controller.text.isEmpty),
        isTrue,
      );
      expect(tester.widget<EditableText>(fields.last).obscureText, isTrue);

      final submit = find.text('Plati i potvrdi narudžbinu');
      await _tap(tester, submit);
      expect(find.text('Unesite ime i prezime vlasnika.'), findsOneWidget);
      expect(find.text('Broj kartice mora imati 16 cifara.'), findsOneWidget);
      expect(find.text('Unesite datum u formatu MM/YY.'), findsOneWidget);
      expect(find.text('CVV mora imati 3 cifre.'), findsOneWidget);

      await tester.enterText(fields.at(0), 'Test Kupac');
      await tester.enterText(fields.at(1), '12345');
      await tester.enterText(fields.at(2), '13/99');
      await tester.enterText(fields.at(3), '1234');
      await _tap(tester, submit);
      expect(find.text('Unesite datum u formatu MM/YY.'), findsOneWidget);
      expect(find.text('Broj kartice mora imati 16 cifara.'), findsOneWidget);
      expect(find.text('CVV mora imati 3 cifre.'), findsOneWidget);

      await tester.enterText(fields.at(2), '01/00');
      await _tap(tester, submit);
      expect(find.text('Kartica je istekla.'), findsOneWidget);
      await _tap(tester, find.text('Plaćanje pouzećem'));
      expect(find.byType(CardPaymentForm), findsNothing);
      await _tap(tester, find.text('Online plaćanje'));
      expect(
        tester
            .widgetList<EditableText>(fields)
            .every((field) => field.controller.text.isEmpty),
        isTrue,
      );
      await _tap(tester, find.text('Plaćanje pouzećem'));
      await _tap(tester, find.text('Potvrdi narudžbinu'));
      expect(find.text('Narudžbina je uspješno kreirana.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Neispravan broj čuva korpu, a validan unos kreira plaćenu narudžbinu',
    (tester) async {
      await _openCheckout(tester);
      final context = tester.element(find.byType(CheckoutScreen));
      final cart = context.read<CartProvider>();
      final products = context.read<ProductsProvider>();
      final orders = context.read<OrdersProvider>();
      final product = demoProducts.first;
      await _tap(tester, find.text('Online plaćanje'));
      final fields = find.descendant(
        of: find.byType(CardPaymentForm),
        matching: find.byType(EditableText),
      );
      final submit = find.text('Plati i potvrdi narudžbinu');

      Future<void> enterCard(String number) async {
        await tester.enterText(fields.at(0), 'Test Kupac');
        await tester.enterText(fields.at(1), number);
        await tester.enterText(fields.at(2), '12/99');
        await tester.enterText(fields.at(3), '123');
        await _tap(tester, submit);
      }

      await enterCard('1234 5678');
      expect(find.text('Broj kartice mora imati 16 cifara.'), findsOneWidget);
      expect(orders.orders, isEmpty);
      expect(cart.itemCount, 2);
      expect(
        products.findById(product.id)?.stockQuantity,
        product.stockQuantity,
      );

      await enterCard('1234  5678  9012  3456');
      expect(find.text('Narudžbina je uspješno kreirana.'), findsOneWidget);
      expect(orders.orders.single.paymentMethod, PaymentMethod.card);
      expect(orders.orders.single.isPaid, isTrue);
      expect(orders.orders.single.status, OrderStatus.pending);
      expect(orders.orders.single.totalPrice, 3180);
      expect(
        products.findById(product.id)?.stockQuantity,
        product.stockQuantity - 2,
      );
      expect(cart.items, isEmpty);
      await _tap(tester, find.text('U redu'));
      expect(find.text('Vaša korpa je prazna.'), findsOneWidget);
    },
  );
}
