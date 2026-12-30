import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rickmot/core/constants.dart';
import 'package:rickmot/main.dart';

void main() {
  testWidgets('App renders spotlight carousel home UI', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: RickMotApp()));
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.characterStatuses.first), findsOneWidget);
    expect(find.text(AppConstants.moreCharactersTitle), findsOneWidget);
    expect(find.text('Rick Sanchez'), findsWidgets);
  });
}
