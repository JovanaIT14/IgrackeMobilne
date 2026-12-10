import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:toyland/main.dart';
import 'package:toyland/providers/products_provider.dart';
import 'package:toyland/screens/cart_screen.dart';
import 'package:toyland/screens/home_screen.dart';
import 'package:toyland/screens/profile_screen.dart';
import 'package:toyland/screens/search_screen.dart';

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

    await tester.drag(find.byType(PageView), const Offset(-300, 0));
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
    expect(products.findById('plush-bear')?.title, 'Plišani medo Ogi');
    expect(products.findById('missing'), isNull);
  });
}
