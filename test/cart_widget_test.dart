import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:toyland/data/demo_products.dart';
import 'package:toyland/main.dart';
import 'package:toyland/providers/cart_provider.dart';
import 'package:toyland/providers/user_provider.dart';
import 'package:toyland/screens/product_details_screen.dart';
import 'package:toyland/widgets/cart_item_widget.dart';
import 'package:toyland/widgets/quantity_selector.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Korpa prikazuje prazno stanje i otvara postojeći katalog', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    final context = tester.element(find.byType(NavigationBar));
    context.read<UserProvider>().login('korisnik@toyland.com', '123456');
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(NavigationDestination, 'Korpa'));
    expect(find.text('Vaša korpa je prazna.'), findsOneWidget);

    await _tap(tester, find.text('Pregledaj proizvode'));
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
    expect(find.text('Pronađeno proizvoda: 12'), findsOneWidget);
  });

  testWidgets(
    'Popunjena korpa omogućava izmjenu, pregled detalja i pražnjenje uz potvrdu',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 680));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(NavigationBar));
      context.read<UserProvider>().login('korisnik@toyland.com', '123456');
      final cart = context.read<CartProvider>();
      cart.addProduct(demoProducts.first.id, 1);
      cart.addProduct(demoProducts[1].id, 1);
      await tester.pumpAndSettle();

      await _tap(tester, find.widgetWithText(NavigationDestination, 'Korpa'));
      final rows = find.byType(CartItemWidget);
      expect(rows, findsNWidgets(2));
      expect(find.text('Ukupno: 3.480 RSD'), findsOneWidget);
      await _tap(tester, find.byTooltip('Povećaj količinu').first);
      expect(
        tester
            .widget<QuantitySelector>(find.byType(QuantitySelector).first)
            .quantity,
        2,
      );
      expect(find.text('Ukupno: 5.070 RSD'), findsOneWidget);
      await _tap(tester, find.byTooltip('Smanji količinu').first);
      expect(find.text('Ukupno: 3.480 RSD'), findsOneWidget);

      await _tap(
        tester,
        find.descendant(
          of: rows.first,
          matching: find.text(demoProducts.first.title),
        ),
      );
      expect(find.byType(ProductDetailsScreen), findsOneWidget);
      await _tap(tester, find.byType(BackButton));

      await _tap(tester, find.byTooltip('Ukloni proizvod').last);
      expect(rows, findsOneWidget);
      await _tap(tester, find.text('Isprazni korpu'));
      await _tap(tester, find.text('Odustani'));
      expect(rows, findsOneWidget);
      await _tap(tester, find.text('Isprazni korpu'));
      await _tap(tester, find.text('Isprazni'));
      expect(find.text('Vaša korpa je prazna.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
