import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:toyland/constants/app_theme.dart';
import 'package:toyland/data/demo_products.dart';
import 'package:toyland/main.dart';
import 'package:toyland/models/product_model.dart';
import 'package:toyland/providers/cart_provider.dart';
import 'package:toyland/providers/products_provider.dart';
import 'package:toyland/providers/user_provider.dart';
import 'package:toyland/screens/product_details_screen.dart';
import 'package:toyland/services/auth_service.dart';
import 'package:toyland/services/products_service.dart';
import 'package:toyland/widgets/local_asset_visual.dart';
import 'package:toyland/widgets/product_card.dart';
import 'package:toyland/widgets/quantity_selector.dart';

class _TestProductsService implements ProductsService {
  _TestProductsService(this.product);

  ProductModel product;

  @override
  Future<List<ProductModel>> fetchProducts() async => [product];

  @override
  void saveProducts(List<ProductModel> products) {
    product = products.single;
  }
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _openDetailsWithStock(WidgetTester tester, int stock) async {
  final product = demoProducts.first.copyWith(stockQuantity: stock);
  final provider = ProductsProvider(_TestProductsService(product));
  await provider.loadProducts();
  addTearDown(provider.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: provider),
        ChangeNotifierProvider(
          create: (_) =>
              UserProvider(AuthService())
                ..login('korisnik@toyland.com', '123456'),
        ),
        ChangeNotifierProvider(
          create: (context) => CartProvider(
            context.read<ProductsProvider>(),
            context.read<UserProvider>(),
          ),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: ProductDetailsScreen(productId: product.id),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Kartica s početne otvara detalje odgovarajućeg proizvoda', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final product = demoProducts.first;

    await _tap(tester, find.widgetWithText(ProductCard, product.title));

    expect(find.text('Detalji proizvoda'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text(product.title), findsOneWidget);
    expect(find.text(product.category), findsOneWidget);
    expect(find.text('1.590 RSD'), findsOneWidget);
    expect(find.text('Uzrast: 1+'), findsOneWidget);
    expect(find.text('Na stanju'), findsOneWidget);
    expect(find.text(product.description), findsOneWidget);
    final photo = tester.widget<LocalAssetVisual>(
      find.descendant(
        of: find.byType(ProductDetailsScreen),
        matching: find.byType(LocalAssetVisual),
      ),
    );
    expect(photo.path, product.imagePath);
    expect(photo.fit, BoxFit.contain);

    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final width in [320.0, 390.0, 1280.0]) {
      await tester.binding.setSurfaceSize(Size(width, 700));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Dodaj u korpu'));
      expect(tester.takeException(), isNull);
    }

    await _tap(tester, find.byType(BackButton));
    expect(find.text('Toyland'), findsOneWidget);
  });

  testWidgets(
    'Povratak iz detalja čuva pretragu, kategoriju i filter kataloga',
    (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      await _tap(tester, find.widgetWithText(NavigationDestination, 'Katalog'));
      await _tap(tester, find.widgetWithText(ChoiceChip, 'Vozila'));

      final search = find.byType(TextField);
      await tester.enterText(search, 'lokomotive');
      await tester.pumpAndSettle();
      await _tap(tester, find.byTooltip('Filteri i sortiranje'));
      await _tap(tester, find.widgetWithText(ChoiceChip, '3+'));
      await _tap(tester, find.text('Primijeni'));

      await _tap(tester, find.widgetWithText(ProductCard, 'Drveni voz'));
      expect(find.text('Drveni voz'), findsOneWidget);
      expect(find.text('2.490 RSD'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await _tap(tester, find.byType(BackButton));
      expect(tester.widget<TextField>(search).controller?.text, 'lokomotive');
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Vozila'))
            .selected,
        isTrue,
      );
      expect(find.text('Pronađeno proizvoda: 1'), findsOneWidget);
      await _tap(tester, find.byTooltip('Filteri i sortiranje'));
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '3+'))
            .selected,
        isTrue,
      );
    },
  );

  testWidgets(
    'Količina ostaje između 1 i zalihe i proizvod se dodaje u korpu',
    (tester) async {
      await _openDetailsWithStock(tester, 2);

      final decrease = find.widgetWithIcon(IconButton, Icons.remove);
      final increase = find.widgetWithIcon(IconButton, Icons.add);
      final quantity = find.byType(QuantitySelector);

      expect(tester.widget<QuantitySelector>(quantity).quantity, 1);
      expect(tester.widget<IconButton>(decrease).onPressed, isNull);
      await _tap(tester, increase);
      expect(tester.widget<QuantitySelector>(quantity).quantity, 2);
      expect(tester.widget<IconButton>(increase).onPressed, isNull);

      await _tap(tester, decrease);
      expect(tester.widget<QuantitySelector>(quantity).quantity, 1);
      expect(tester.widget<IconButton>(decrease).onPressed, isNull);

      await _tap(tester, find.text('Dodaj u korpu'));
      expect(find.text('Proizvod je dodat u korpu.'), findsOneWidget);
      final details = find.byType(ProductDetailsScreen);
      final cart = tester.element(details).read<CartProvider>();
      expect(cart.itemCount, 1);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Dodaj u korpu'));
      expect(cart.itemCount, 2);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Dodaj u korpu'));
      expect(cart.itemCount, 2);
      expect(
        find.text('Nema dovoljno proizvoda na stanju za tu količinu.'),
        findsOneWidget,
      );
      expect(details, findsOneWidget);
    },
  );

  testWidgets('Rasprodat proizvod ima onemogućene kontrole', (tester) async {
    await _openDetailsWithStock(tester, 0);

    expect(find.text('Rasprodato'), findsOneWidget);
    expect(
      tester.widget<QuantitySelector>(find.byType(QuantitySelector)).quantity,
      0,
    );
    expect(
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.remove))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.add))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Dodaj u korpu'),
          )
          .onPressed,
      isNull,
    );
  });
}
