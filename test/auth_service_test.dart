import 'package:flutter_test/flutter_test.dart';
import 'package:toyland/models/user_model.dart';
import 'package:toyland/providers/user_provider.dart';
import 'package:toyland/services/auth_service.dart';

void main() {
  test('Nalozi ostaju u memoriji servisa i dobijaju jedinstvene ID-jeve', () {
    final service = AuthService();
    final admin = service.login('admin@toyland.com', 'admin123');
    final customer = service.login('korisnik@toyland.com', '123456');
    final newUser = service.register(
      firstName: ' Ana ',
      lastName: 'Anić',
      email: ' ANA@example.com ',
      password: '123456',
    );

    expect(admin?.role, UserRole.admin);
    expect(customer?.role, UserRole.customer);
    expect(newUser?.role, UserRole.customer);
    expect(newUser?.fullName, 'Ana Anić');
    expect(newUser?.email, 'ana@example.com');
    expect({admin?.id, customer?.id, newUser?.id}, hasLength(3));
    expect(service.emailExists('ANA@example.com'), isTrue);
    expect(service.login('ana@example.com', '123456'), same(newUser));
    expect(AuthService().emailExists('ana@example.com'), isFalse);
  });

  test(
    'Provider mijenja stanje i obavještava prikaz samo pri uspješnoj promjeni',
    () {
      final provider = UserProvider(AuthService());
      addTearDown(provider.dispose);
      var notifications = 0;
      provider.addListener(() => notifications++);

      expect(provider.currentUser, isNull);
      expect(provider.login('admin@toyland.com', 'neispravno'), isFalse);
      expect(notifications, 0);
      expect(provider.login('admin@toyland.com', 'admin123'), isTrue);
      expect(provider.isLoggedIn, isTrue);
      expect(provider.isAdmin, isTrue);

      provider.logout();
      expect(provider.currentUser, isNull);
      expect(provider.isAdmin, isFalse);
      expect(notifications, 2);
    },
  );
}
