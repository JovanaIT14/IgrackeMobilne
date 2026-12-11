import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toyland/main.dart';
import 'package:toyland/screens/auth/login_screen.dart';
import 'package:toyland/screens/auth/register_screen.dart';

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
  testWidgets('Prijava validira email i lozinku i prikazuje najavu', (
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
    expect(find.text('Prijava će biti dostupna kasnije.'), findsOneWidget);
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
    expect(find.text('Registracija će biti dostupna kasnije.'), findsOneWidget);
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
