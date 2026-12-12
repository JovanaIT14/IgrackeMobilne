import 'package:flutter_test/flutter_test.dart';
import 'package:toyland/data/demo_products.dart';
import 'package:toyland/providers/cart_provider.dart';
import 'package:toyland/providers/products_provider.dart';
import 'package:toyland/providers/user_provider.dart';
import 'package:toyland/services/auth_service.dart';
import 'package:toyland/services/products_service.dart';

void main() {
  late UserProvider user;
  late CartProvider cart;

  setUp(() async {
    final products = ProductsProvider(const DemoProductsService());
    await products.loadProducts();
    user = UserProvider(AuthService());
    cart = CartProvider(products, user);
    addTearDown(() {
      cart.dispose();
      user.dispose();
      products.dispose();
    });
  });

  test(
    'Dodavanje istog proizvoda povećava količinu i izračunava ukupnu cijenu',
    () {
      user.login('korisnik@toyland.com', '123456');
      final first = demoProducts.first;
      final second = demoProducts[1];

      expect(cart.addProduct(first.id, 2), isTrue);
      expect(cart.addProduct(first.id, 1), isTrue);
      expect(cart.items.single.quantity, 3);
      expect(cart.addProduct(second.id, 1), isTrue);
      expect(cart.items, hasLength(2));
      expect(cart.itemCount, 4);
      expect(cart.totalPrice, first.price * 3 + second.price);
    },
  );

  test(
    'Količina se mijenja unutar granica i odbija višak bez promjene stavke',
    () {
      user.login('korisnik@toyland.com', '123456');
      final product = demoProducts.first;
      expect(cart.addProduct(product.id, 1), isTrue);
      expect(cart.updateQuantity(product.id, 2), isTrue);
      expect(cart.updateQuantity(product.id, 1), isTrue);
      expect(cart.updateQuantity(product.id, 0), isFalse);
      expect(
        cart.updateQuantity(product.id, product.stockQuantity + 1),
        isFalse,
      );
      expect(cart.addProduct(product.id, product.stockQuantity), isFalse);
      expect(cart.addProduct(product.id, product.stockQuantity - 1), isTrue);
      expect(cart.items.single.quantity, product.stockQuantity);
      expect(cart.addProduct(product.id, 1), isFalse);
      expect(cart.addProduct('nepoznat', 1), isFalse);
    },
  );

  test('Stavke se uklanjaju pojedinačno ili sve zajedno', () {
    user.login('korisnik@toyland.com', '123456');
    cart.addProduct(demoProducts.first.id, 1);
    cart.addProduct(demoProducts[1].id, 1);
    cart.removeProduct(demoProducts.first.id);
    expect(cart.items.single.productId, demoProducts[1].id);
    cart.clear();
    expect(cart.items, isEmpty);
    expect(cart.totalPrice, 0);
  });

  test('Korpa je dostupna samo kupcu i briše se pri promjeni sesije', () {
    final product = demoProducts.first;
    expect(cart.addProduct(product.id, 1), isFalse);
    user.login('admin@toyland.com', 'admin123');
    expect(cart.addProduct(product.id, 1), isFalse);
    user.logout();
    user.login('korisnik@toyland.com', '123456');
    expect(cart.addProduct(product.id, 1), isTrue);
    user.logout();
    expect(cart.items, isEmpty);
    user.register(
      firstName: 'Ana',
      lastName: 'Anić',
      email: 'ana@example.com',
      password: '123456',
    );
    expect(cart.items, isEmpty);
  });
}
