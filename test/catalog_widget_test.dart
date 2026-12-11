import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toyland/main.dart';
import 'package:toyland/models/catalog_filters.dart';
import 'package:toyland/screens/search_screen.dart';
import 'package:toyland/widgets/product_card.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder get _catalogCards => find.descendant(
  of: find.byType(SearchScreen),
  matching: find.byType(ProductCard),
);

void main() {
  testWidgets('Katalog prikazuje 12 kartica i prilagođava broj kolona', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());
    await _tap(tester, find.widgetWithText(NavigationDestination, 'Katalog'));

    for (final width in [320.0, 360.0, 390.0, 430.0, 760.0, 1280.0]) {
      await tester.binding.setSurfaceSize(Size(width, 740));
      await tester.pumpAndSettle();
      expect(_catalogCards, findsNWidgets(12));
      final firstY = tester.getTopLeft(_catalogCards.first).dy;
      final rowCount = tester
          .widgetList(_catalogCards)
          .indexed
          .where(
            (entry) =>
                tester.getTopLeft(_catalogCards.at(entry.$1)).dy == firstY,
          )
          .length;
      expect(rowCount, width < 600 ? 2 : (width < 900 ? 3 : 4));
      expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'Pretraga, kategorija, prazni rezultati i poništavanje rade zajedno',
    (tester) async {
      await tester.pumpWidget(const MyApp());
      await _tap(tester, find.widgetWithText(NavigationDestination, 'Katalog'));
      final search = find.byType(TextField);

      await tester.enterText(search, 'Plišani');
      await tester.pumpAndSettle();
      expect(_catalogCards, findsNWidgets(2));
      await _tap(tester, find.widgetWithText(ChoiceChip, 'Vozila'));
      expect(find.text('Nema pronađenih proizvoda'), findsOneWidget);

      await _tap(tester, find.byTooltip('Obriši pretragu'));
      expect(_catalogCards, findsNWidgets(2));
      await tester.enterText(search, 'LOKOMOTIVE');
      await tester.pumpAndSettle();
      expect(_catalogCards, findsOneWidget);
      expect(
        tester.widget<ProductCard>(_catalogCards).product.id,
        'wooden-train',
      );

      await tester.enterText(search, 'nepoznato');
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Poništi pretragu i filtere'));
      expect(_catalogCards, findsNWidgets(12));
      expect(tester.widget<TextField>(search).controller?.text, isEmpty);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Sve'))
            .selected,
        isTrue,
      );
    },
  );

  testWidgets('Modal primjenjuje cijenu, uzrast, zalihe i sortiranje', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());
    await _tap(tester, find.widgetWithText(NavigationDestination, 'Katalog'));
    await _tap(tester, find.byTooltip('Filteri i sortiranje'));
    tester.widget<RangeSlider>(find.byType(RangeSlider)).onChanged!(
      const RangeValues(1100, 2700),
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(ChoiceChip, '3+'));
    await _tap(tester, find.byType(SwitchListTile));
    await _tap(tester, find.byType(DropdownButton<CatalogSort>));
    await _tap(tester, find.text('Cijena opadajuće').last);
    await _tap(tester, find.text('Primijeni'));

    final cards = tester.widgetList<ProductCard>(_catalogCards).toList();
    expect(cards.length, greaterThan(1));
    final prices = cards.map((card) => card.product.price).toList();
    expect(prices, [...prices]..sort((a, b) => b.compareTo(a)));
    expect(
      cards.every(
        (card) =>
            card.product.ageGroup == '3+' &&
            card.product.stockQuantity > 0 &&
            card.product.price >= 1100 &&
            card.product.price <= 2700,
      ),
      isTrue,
    );

    await _tap(tester, find.widgetWithText(ChoiceChip, 'Vozila'));
    expect(_catalogCards, findsOneWidget);
    await _tap(tester, find.widgetWithText(ChoiceChip, 'Sve'));
    expect(_catalogCards, findsNWidgets(cards.length));
    await _tap(tester, find.byTooltip('Filteri i sortiranje'));
    await _tap(tester, find.text('Poništi filtere'));
    expect(_catalogCards, findsNWidgets(12));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sva tri banera otvaraju katalog s odgovarajućim izborom', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    for (final (title, button, count) in [
      ('Mali svijet velike mašte', 'Otkrij ponudu', 12),
      ('Učenje kroz igru', 'Istraži igračke', 4),
      ('Pronađi savršen poklon', 'Pogledaj poklone', 4),
    ]) {
      await _tap(tester, find.byTooltip(title));
      await _tap(tester, find.text(button));
      expect(_catalogCards, findsNWidgets(count));

      if (button == 'Istraži igračke') {
        expect(
          tester
              .widgetList<ProductCard>(_catalogCards)
              .map((card) => card.product.category)
              .toSet(),
          {'Kocke i slagalice', 'Edukativne igračke'},
        );
      } else if (button == 'Pogledaj poklone') {
        expect(
          tester
              .widgetList<ProductCard>(_catalogCards)
              .every((card) => card.product.isRecommended),
          isTrue,
        );
      }
      if (count < 12) {
        await _tap(tester, find.byTooltip('Ukloni promotivni filter'));
        expect(_catalogCards, findsNWidgets(12));
      }
      await _tap(tester, find.widgetWithText(NavigationDestination, 'Početna'));
    }
  });
}
