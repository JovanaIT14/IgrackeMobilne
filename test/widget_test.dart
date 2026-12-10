import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toyland/main.dart';

void main() {
  testWidgets('Toyland opens with its themed home screen', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Toyland'), findsOneWidget);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.debugShowCheckedModeBanner, isFalse);
    expect(app.theme?.useMaterial3, isTrue);
  });
}
