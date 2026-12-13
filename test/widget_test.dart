import 'package:flutter_test/flutter_test.dart';
import 'package:toyland/main.dart';
import 'package:toyland/screens/home_screen.dart';

void main() {
  testWidgets('Toyland se pokreće na početnom ekranu', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen).hitTestable(), findsOneWidget);
    expect(find.text('Toyland'), findsOneWidget);
  });
}
