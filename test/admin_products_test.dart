import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:toyland/constants/product_categories.dart';
import 'package:toyland/data/demo_products.dart';
import 'package:toyland/main.dart';
import 'package:toyland/providers/cart_provider.dart';
import 'package:toyland/providers/orders_provider.dart';
import 'package:toyland/providers/products_provider.dart';
import 'package:toyland/providers/user_provider.dart';
import 'package:toyland/screens/admin/add_edit_product_screen.dart';
import 'package:toyland/screens/admin/admin_products_screen.dart';
import 'package:toyland/services/auth_service.dart';
import 'package:toyland/services/products_service.dart';
import 'package:toyland/widgets/admin_product_card.dart';
import 'package:toyland/widgets/cart_item_widget.dart';
import 'package:toyland/widgets/product_card.dart';

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

Future<void> enter(WidgetTester tester, String label, String value) async {
  final input = field(label);
  await tester.ensureVisible(input);
  await tester.pumpAndSettle();
  await tester.enterText(input, value);
  await tester.pumpAndSettle();
}

Future<void> openProducts(WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
  tester
      .element(find.byType(NavigationBar))
      .read<UserProvider>()
      .login('admin@toyland.com', 'admin123');
  await tester.pumpAndSettle();
  await tap(tester, find.text('Dodavanje, izmjena i brisanje proizvoda'));
}

void main() {
  test('CRUD zahtijeva administratora i ne reciklira obrisani ID', () async {
    final user = UserProvider(AuthService());
    final products = ProductsProvider(DemoProductsService(), user: user);
    addTearDown(user.dispose);
    addTearDown(products.dispose);
    await products.loadProducts();
    final original = products.products.first;
    expect(products.addProduct(original), isFalse);
    user.login('korisnik@toyland.com', '123456');
    expect(products.addProduct(original), isFalse);
    expect(products.updateProduct(original), isFalse);
    expect(products.deleteProduct(original.id), isFalse);

    user.login('admin@toyland.com', 'admin123');
    expect(products.addProduct(original), isTrue);
    final firstId = products.products.last.id;
    expect(firstId, isNot(original.id));
    expect(products.deleteProduct(firstId), isTrue);
    expect(products.addProduct(original), isTrue);
    expect(products.products.last.id, isNot(firstId));
    await products.loadProducts();
    expect(products.products, hasLength(demoProducts.length + 1));
    expect(products.findById(firstId), isNull);
  });

  test(
    'Izmjene kataloga osvježavaju korpu i čuvaju istorijske podatke',
    () async {
      final admin = UserProvider(AuthService())
        ..login('admin@toyland.com', 'admin123');
      final buyer = UserProvider(AuthService())
        ..login('korisnik@toyland.com', '123456');
      final products = ProductsProvider(DemoProductsService(), user: admin);
      await products.loadProducts();
      final cart = CartProvider(products, buyer);
      final orders = OrdersProvider(buyer, cart, products);
      addTearDown(() {
        orders.dispose();
        cart.dispose();
        products.dispose();
        buyer.dispose();
        admin.dispose();
      });
      String? placeOrder() => orders.placeOrder(
        firstName: 'Ana',
        lastName: 'Anić',
        phone: '0641234567',
        address: 'Primjer 5',
        city: 'Novi Sad',
        postalCode: '21000',
      );

      final first = products.products.first;
      cart.addProduct(first.id, 1);
      expect(placeOrder(), isNull);
      cart.addProduct(first.id, 2);
      expect(
        products.updateProduct(
          products
              .findById(first.id)!
              .copyWith(title: 'Novi naziv', price: 250, stockQuantity: 1),
        ),
        isTrue,
      );
      expect(cart.totalPrice, 500);
      expect(placeOrder(), isNotNull);
      expect(cart.itemCount, 2);
      expect(products.findById(first.id)!.stockQuantity, 1);
      expect(products.deleteProduct(first.id), isTrue);
      expect(cart.items, isEmpty);
      expect(cart.totalPrice, 0);
      final item = orders.orders.single.items.single;
      expect(item.productName, first.title);
      expect(item.unitPrice, first.price);
    },
  );

  testWidgets('Lista, pretraga, izmjena, brisanje i statistika na 320 px', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await openProducts(tester);
    final first = demoProducts.first;
    expect(find.byType(AdminProductCard), findsNWidgets(demoProducts.length));
    final search = find.byType(TextField);
    await tester.enterText(search, first.title.toUpperCase());
    await tester.pumpAndSettle();
    expect(find.byType(AdminProductCard), findsOneWidget);
    await tester.enterText(search, 'bez rezultata');
    await tester.pumpAndSettle();
    expect(
      find.text('Nema proizvoda koji odgovaraju pretrazi.'),
      findsOneWidget,
    );
    await tester.enterText(search, first.title);
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Izmijeni'));
    expect(find.text('Izmjena proizvoda'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Image && widget.image is AssetImage,
      ),
      findsWidgets,
    );

    await enter(tester, 'Cijena (RSD)', '0');
    await tap(tester, find.text('Sačuvaj proizvod'));
    expect(find.text('Unesite cijenu veću od nule.'), findsOneWidget);
    await enter(tester, 'Cijena (RSD)', '250,50');
    await enter(tester, 'Količina na stanju', '0');
    await tap(tester, find.text('Sačuvaj proizvod'));
    expect(find.text('Rasprodato'), findsOneWidget);
    final products = tester
        .element(find.byType(AdminProductsScreen))
        .read<ProductsProvider>();
    expect(products.findById(first.id)!.price, 250.5);
    expect(products.findById(first.id)!.imagePath, first.imagePath);
    await tap(tester, find.byType(BackButton));
    final soldOut = find.widgetWithText(Card, 'Rasprodato');
    expect(
      find.descendant(of: soldOut, matching: find.text('1')),
      findsOneWidget,
    );
    await tap(tester, find.text('Dodavanje, izmjena i brisanje proizvoda'));
    await tester.enterText(find.byType(TextField), first.title);
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 5));
    await tap(tester, find.byTooltip('Obriši'));
    await tap(tester, find.text('Otkaži'));
    expect(products.findById(first.id), isNotNull);
    await tap(tester, find.byTooltip('Obriši'));
    await tap(tester, find.widgetWithText(FilledButton, 'Obriši'));
    expect(products.findById(first.id), isNull);
    await tap(tester, find.byType(BackButton));
    final stat = find.widgetWithText(Card, 'Proizvodi').first;
    expect(
      find.descendant(of: stat, matching: find.text('11')),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tap(tester, find.text('Odjavi se'));
    await tap(tester, find.widgetWithText(NavigationDestination, 'Katalog'));
    expect(find.widgetWithText(ProductCard, first.title), findsNothing);
    expect(find.text('Pronađeno proizvoda: 11'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Gost i kupac ne mogu direktno otvoriti listu ili formu', (
    tester,
  ) async {
    final user = UserProvider(AuthService());
    addTearDown(user.dispose);
    for (final screen in [
      const AdminProductsScreen(),
      const AddEditProductScreen(),
    ]) {
      for (final customer in [false, true]) {
        if (customer) {
          user.login('korisnik@toyland.com', '123456');
        } else {
          user.logout();
        }
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: user,
            child: MaterialApp(home: screen),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Pristup je dozvoljen samo administratoru.'),
          findsOneWidget,
        );
        expect(find.byType(TextField), findsNothing);
      }
    }
  });

  testWidgets('Neispravna forma i URL se ne mogu sačuvati', (tester) async {
    await openProducts(tester);
    await tap(tester, find.text('Dodaj proizvod'));
    await tap(tester, find.text('Sačuvaj proizvod'));
    expect(find.text('Unesite naziv proizvoda.'), findsOneWidget);
    expect(find.text('Unesite opis proizvoda.'), findsOneWidget);
    expect(find.text('Odaberite kategoriju.'), findsOneWidget);
    expect(find.text('Unesite uzrast u formatu 3+.'), findsOneWidget);
    expect(
      find.text('Odaberite fotografiju ili unesite njen URL.'),
      findsOneWidget,
    );
    await enter(tester, 'URL adresa fotografije', 'file:///image.webp');
    await tap(tester, find.text('Sačuvaj proizvod'));
    expect(
      find.text('Unesite ispravnu HTTP ili HTTPS adresu.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Fotografije sa uređaja i URL-a se međusobno zamjenjuju i čuvaju',
    (tester) async {
      final png = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      );
      const url = 'https://example.test/toy.png';
      await openProducts(tester);
      final context = tester.element(find.byType(AdminProductsScreen));
      final products = context.read<ProductsProvider>();
      final navigator = Navigator.of(context);
      final user = context.read<UserProvider>();
      final cart = context.read<CartProvider>();

      for (final useUrl in [false, true]) {
        navigator.push<void>(
          MaterialPageRoute(
            builder: (_) => AddEditProductScreen(
              pickPhoto: () async => XFile.fromData(png, name: 'toy.png'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await enter(
          tester,
          'Naziv proizvoda',
          useUrl ? 'Igračka URL' : 'Igračka uređaj',
        );
        await enter(tester, 'Opis proizvoda', 'Drvena igračka.');
        await tap(tester, find.text('Kategorija'));
        await tap(tester, find.text(ProductCategory.values.first.label).last);
        await enter(tester, 'Cijena (RSD)', '1000');
        await enter(tester, 'Količina na stanju', '2');
        await enter(tester, 'Preporučeni uzrast', '3+');
        await tap(tester, find.text('Odaberi sa uređaja'));
        final memory = find.byWidgetPredicate(
          (widget) => widget is Image && widget.image is MemoryImage,
        );
        expect(memory, findsOneWidget);
        final sample = await tester.runAsync(() async {
          final codec = await ui.instantiateImageCodec(png);
          final frame = await codec.getNextFrame();
          codec.dispose();
          return ImageInfo(image: frame.image);
        });
        await tester.pumpAndSettle();
        expect(sample, isNotNull);
        if (useUrl) {
          PaintingBinding.instance.imageCache.putIfAbsent(
            const NetworkImage(url),
            () => OneFrameImageStreamCompleter(Future.value(sample!.clone())),
          );
          await enter(tester, 'URL adresa fotografije', url);
          expect(memory, findsNothing);
          expect(
            find.byWidgetPredicate(
              (widget) => widget is Image && widget.image is NetworkImage,
            ),
            findsOneWidget,
          );
        }
        sample!.dispose();
        await tap(tester, find.text('Sačuvaj proizvod'));
        expect(find.byType(AddEditProductScreen), findsNothing);
        expect(products.products.last.imagePath, useUrl ? url : '');
        expect(
          products.products.last.imageBytes,
          useUrl ? isNull : orderedEquals(png),
        );
      }
      expect(find.text('Ukupno proizvoda: 14'), findsOneWidget);
      await tap(tester, find.byType(BackButton));
      final stat = find.widgetWithText(Card, 'Proizvodi').first;
      expect(
        find.descendant(of: stat, matching: find.text('14')),
        findsOneWidget,
      );
      user.logout();
      user.login('korisnik@toyland.com', '123456');
      await tester.pumpAndSettle();
      final added = products.products.skip(demoProducts.length);
      for (final product in added) {
        expect(cart.addProduct(product.id, 1), isTrue);
      }
      await tap(tester, find.widgetWithText(NavigationDestination, 'Korpa'));
      final images = tester
          .widgetList<Image>(
            find.descendant(
              of: find.byType(CartItemWidget),
              matching: find.byType(Image),
            ),
          )
          .map((image) => image.image);
      expect(images, containsAll([isA<MemoryImage>(), isA<NetworkImage>()]));
    },
  );
}
