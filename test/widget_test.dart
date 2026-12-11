import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:toyland/main.dart';
import 'package:toyland/providers/products_provider.dart';
import 'package:toyland/screens/cart_screen.dart';
import 'package:toyland/screens/home_screen.dart';
import 'package:toyland/screens/profile_screen.dart';
import 'package:toyland/screens/search_screen.dart';
import 'package:toyland/widgets/home/category_card.dart';
import 'package:toyland/widgets/product_card.dart';

void main() {
  testWidgets('Toyland počinje na početnoj stranici', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Toyland'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.debugShowCheckedModeBanner, isFalse);
    expect(app.theme?.useMaterial3, isTrue);
  });

  testWidgets('Donja navigacija mijenja ekran klikom', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());

    await tester.drag(find.text('Toyland'), const Offset(-150, 0));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen).hitTestable(), findsOneWidget);

    final destinations = find.byType(NavigationDestination);
    const screens = [HomeScreen, SearchScreen, CartScreen, ProfileScreen];
    for (final index in [1, 2, 3, 0]) {
      await tester.tap(destinations.at(index));
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        index,
      );
      expect(find.byType(screens[index]).hitTestable(), findsOneWidget);
    }
  });

  testWidgets('ProductsProvider daje demonstracione proizvode', (tester) async {
    await tester.pumpWidget(const MyApp());
    final products = tester
        .element(find.byType(HomeScreen))
        .read<ProductsProvider>();
    await tester.pumpAndSettle();

    expect(products.products, hasLength(12));
    expect(
      products.products.map((product) => product.category).toSet(),
      hasLength(6),
    );
    expect(products.findByCategory('Plišane igračke'), hasLength(2));
    expect(products.findById('plush-bear')?.title, 'Plišani medvjedić');
    expect(products.findById('missing'), isNull);
  });

  testWidgets('Početna radi na uskoj i širokoj površini', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final width in [320.0, 360.0, 390.0, 430.0, 1280.0]) {
      await tester.binding.setSurfaceSize(Size(width, 760));
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.byType(CategoryCard), findsNWidgets(6));
      final products = find.byType(ProductCard);
      expect(products, findsNWidgets(4));
      final cardSizes = <Size>{};
      for (var index = 0; index < 4; index++) {
        final product = products.at(index);
        cardSizes.add(tester.getSize(product));
        final photo = tester.getSize(
          find.descendant(of: product, matching: find.byType(AspectRatio)),
        );
        expect(photo.width, closeTo(photo.height, 0.01));
      }
      expect(cardSizes, hasLength(1));

      await tester.ensureVisible(find.text('Izdvajamo iz ponude'));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Početna otvara katalog i prenosi odabranu kategoriju', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pretražite igračke'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SearchScreen>(find.byType(SearchScreen)).selectedCategory,
      isNull,
    );

    await tester.tap(find.text('Početna'));
    await tester.pumpAndSettle();
    final category = find.widgetWithText(CategoryCard, 'Vozila');
    await tester.ensureVisible(category);
    await tester.tap(category);
    await tester.pumpAndSettle();
    expect(
      tester.widget<SearchScreen>(find.byType(SearchScreen)).selectedCategory,
      'Vozila',
    );
    expect(find.text('Vozila').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Početna'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Vidi sve'));
    await tester.tap(find.text('Vidi sve'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SearchScreen>(find.byType(SearchScreen)).selectedCategory,
      isNull,
    );
  });

  testWidgets('Promotivni indikator mijenja baner, a dugme otvara katalog', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final indicator = find.byTooltip('Učenje kroz igru');
    await tester.ensureVisible(indicator);
    await tester.tap(indicator);
    await tester.pumpAndSettle();

    final action = find.text('Istraži igračke');
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen).hitTestable(), findsOneWidget);
  });
}
