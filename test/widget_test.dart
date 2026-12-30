import 'package:flutter_test/flutter_test.dart';

import 'package:rickmot/main.dart';

void main() {
  testWidgets('App renders home screen shell', (WidgetTester tester) async {
    await tester.pumpWidget(const RickMotApp());

    expect(find.text('Rick & Morty'), findsOneWidget);
    expect(find.text('Characters will appear here'), findsOneWidget);
  });
}
