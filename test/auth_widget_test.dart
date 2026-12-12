import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:toyland/main.dart';
import 'package:toyland/models/user_model.dart';
import 'package:toyland/providers/user_provider.dart';
import 'package:toyland/screens/admin/admin_screen.dart';
import 'package:toyland/screens/auth/login_screen.dart';
import 'package:toyland/screens/auth/register_screen.dart';
import 'package:toyland/screens/product_details_screen.dart';
import 'package:toyland/widgets/product_card.dart';

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _openFromProfile(WidgetTester tester, String action) async {
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
  await _tap(tester, find.widgetWithText(NavigationDestination, 'Profil'));
  expect(find.text('Niste prijavljeni.'), findsOneWidget);
  await _tap(tester, find.text(action));
}

Future<void> _enter(WidgetTester tester, int index, String value) async {
  final field = find.byType(EditableText).at(index);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Kupac se prijavljuje bez obzira na velika slova i može se odjaviti',
    (tester) async {
      await _openFromProfile(tester, 'Prijavi se');
      await _enter(tester, 0, 'KORISNIK@TOYLAND.COM');
      await _enter(tester, 1, '123456');
      await _tap(tester, find.widgetWithText(FilledButton, 'Prijavi se'));

      expect(find.byType(LoginScreen), findsNothing);
      expect(find.text('Marko Petrović'), findsOneWidget);
      expect(find.text('korisnik@toyland.com'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(AdminScreen), findsNothing);

      await _tap(tester, find.text('Odjavi se'));
      expect(find.text('Niste prijavljeni.'), findsOneWidget);
      expect(find.text('Marko Petrović'), findsNothing);
    },
  );

  testWidgets(
    'Registracija odbija postojeći email bez obzira na velika slova',
    (tester) async {
      await _openFromProfile(tester, 'Registruj se');
      await _enter(tester, 0, 'Ana');
      await _enter(tester, 1, 'Anić');
      await _enter(tester, 2, 'KORISNIK@Toyland.com');
      await _enter(tester, 3, '123456');
      await _enter(tester, 4, '123456');
      await _tap(tester, find.widgetWithText(FilledButton, 'Registruj se'));

      expect(
        find.text('Nalog sa ovom email adresom već postoji.'),
        findsOneWidget,
      );
      final screen = find.byType(RegisterScreen);
      expect(tester.element(screen).read<UserProvider>().isLoggedIn, isFalse);
    },
  );

  testWidgets('Gost može otvoriti prijavu iz korpe', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(NavigationDestination, 'Korpa'));
    expect(
      find.text('Za korištenje korpe potrebno je da se prijavite.'),
      findsOneWidget,
    );

    await _tap(tester, find.text('Prijavi se'));
    expect(find.byType(LoginScreen), findsOneWidget);
    await _tap(tester, find.byType(BackButton));
    expect(
      find.text('Za korištenje korpe potrebno je da se prijavite.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Gost iz detalja otvara prijavu, a administrator dobija zaseban ekran',
    (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      await _tap(tester, find.widgetWithText(ProductCard, 'Plišani medvjedić'));
      expect(find.byType(ProductDetailsScreen), findsOneWidget);
      await _tap(tester, find.text('Dodaj u korpu'));
      expect(find.text('Potrebna je prijava'), findsOneWidget);
      await _tap(tester, find.text('Prijavi se'));
      expect(find.byType(LoginScreen), findsOneWidget);

      await _enter(tester, 0, 'ADMIN@toyland.com');
      await _enter(tester, 1, 'admin123');
      await _tap(tester, find.widgetWithText(FilledButton, 'Prijavi se'));
      expect(find.text('Administratorski panel'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(
        find.byType(ProductDetailsScreen, skipOffstage: false),
        findsNothing,
      );

      await _tap(tester, find.text('Odjavi se'));
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(AdminScreen, skipOffstage: false), findsNothing);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      expect(await navigator.maybePop(), isFalse);
      await _tap(tester, find.widgetWithText(NavigationDestination, 'Profil'));
      expect(find.text('Niste prijavljeni.'), findsOneWidget);
    },
  );

  testWidgets('Prijava validira unos i odbija neispravne podatke', (
    tester,
  ) async {
    await _openFromProfile(tester, 'Prijavi se');
    expect(find.text('Toyland'), findsOneWidget);
    expect(find.text('Prijava'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    final submit = find.widgetWithText(FilledButton, 'Prijavi se');
    await _tap(tester, submit);
    expect(find.text('Unesite email adresu.'), findsOneWidget);
    expect(find.text('Unesite lozinku.'), findsOneWidget);

    await _enter(tester, 0, 'pogresan@email');
    await _tap(tester, submit);
    expect(find.text('Email adresa nije ispravna.'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await _enter(tester, 0, 'ana@example.com');
    await _enter(tester, 1, 'x');
    await _tap(tester, submit);
    expect(
      find.text('Email adresa ili lozinka nisu ispravni.'),
      findsOneWidget,
    );
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Registracija provjerava svih pet polja i podudaranje lozinki', (
    tester,
  ) async {
    await _openFromProfile(tester, 'Registruj se');
    expect(find.text('Registracija'), findsOneWidget);
    expect(find.text('Toyland'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    final submit = find.widgetWithText(FilledButton, 'Registruj se');
    await _tap(tester, submit);
    expect(find.text('Unesite ime.'), findsOneWidget);
    expect(find.text('Unesite prezime.'), findsOneWidget);
    expect(find.text('Unesite email adresu.'), findsOneWidget);
    expect(find.text('Lozinka mora imati najmanje 6 znakova.'), findsOneWidget);
    expect(find.text('Potvrdite lozinku.'), findsOneWidget);

    await _enter(tester, 0, 'Ana');
    await _enter(tester, 1, 'Anić');
    await _enter(tester, 2, 'ana.example.com');
    await _enter(tester, 3, '12345');
    await _enter(tester, 4, '12345');
    await _tap(tester, submit);
    expect(find.text('Email adresa nije ispravna.'), findsOneWidget);
    expect(find.text('Lozinka mora imati najmanje 6 znakova.'), findsOneWidget);

    await _enter(tester, 2, 'ana@example.com');
    await _enter(tester, 3, '123456');
    await _tap(tester, submit);
    expect(find.text('Lozinke se ne podudaraju.'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await _enter(tester, 4, '123456');
    await _tap(tester, submit);
    expect(find.byType(RegisterScreen), findsNothing);
    final profile = find.text('Ana Anić');
    expect(profile, findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget);
    final user = tester.element(profile).read<UserProvider>().currentUser;
    expect(user?.role, UserRole.customer);

    await _tap(tester, find.text('Odjavi se'));
    await _tap(tester, find.text('Prijavi se'));
    await _enter(tester, 0, 'ANA@example.com');
    await _enter(tester, 1, '123456');
    await _tap(tester, find.widgetWithText(FilledButton, 'Prijavi se'));
    expect(profile, findsOneWidget);
  });

  testWidgets('Lozinke se mogu prikazati i ponovo sakriti u obje forme', (
    tester,
  ) async {
    await _openFromProfile(tester, 'Prijavi se');
    final fields = find.byType(EditableText);
    bool obscured(int index) =>
        tester.widget<EditableText>(fields.at(index)).obscureText;

    expect(obscured(1), isTrue);
    await _tap(tester, find.byTooltip('Prikaži lozinku'));
    expect(obscured(1), isFalse);
    await _tap(tester, find.byTooltip('Sakrij lozinku'));
    expect(obscured(1), isTrue);

    await _tap(tester, find.text('Registrujte se'));
    expect(obscured(3), isTrue);
    expect(obscured(4), isTrue);
    await _tap(tester, find.byTooltip('Prikaži lozinku').last);
    expect(obscured(3), isTrue);
    expect(obscured(4), isFalse);
    await _tap(tester, find.byTooltip('Prikaži lozinku'));
    expect(obscured(3), isFalse);
    expect(obscured(4), isFalse);
    await _tap(tester, find.byTooltip('Sakrij lozinku').last);
    expect(obscured(4), isTrue);
  });

  testWidgets('Prebacivanje formi ne gomila ekrane i povratak vodi na profil', (
    tester,
  ) async {
    await _openFromProfile(tester, 'Prijavi se');
    expect(find.byType(LoginScreen), findsOneWidget);
    await _tap(tester, find.text('Registrujte se'));
    expect(find.byType(RegisterScreen), findsOneWidget);
    await _tap(tester, find.text('Prijavite se'));
    expect(find.byType(LoginScreen), findsOneWidget);
    await _tap(tester, find.text('Registrujte se'));

    await _tap(tester, find.byType(BackButton));
    expect(find.text('Niste prijavljeni.'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(RegisterScreen), findsNothing);
  });

  testWidgets('Registracija se skroluje i kad je tastatura otvorena', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetViewInsets);

    await _openFromProfile(tester, 'Registruj se');
    await _enter(tester, 4, 'primjer');
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    final submit = find.widgetWithText(FilledButton, 'Registruj se');
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    expect(submit.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
