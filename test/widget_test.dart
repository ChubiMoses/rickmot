import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rickmot/core/constants.dart';
import 'package:rickmot/main.dart';
import 'package:rickmot/services/network_service.dart';
import 'package:rickmot/widgets/home_skeleton.dart';

class _FakeNetworkService extends NetworkService {
  const _FakeNetworkService(this.connected);

  final bool connected;

  @override
  Future<bool> hasConnection({String host = 'rickandmortyapi.com'}) async {
    return connected;
  }
}

void main() {
  testWidgets('App shows shimmer skeleton then renders spotlight home UI', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          networkServiceProvider.overrideWithValue(
            const _FakeNetworkService(true),
          ),
        ],
        child: const RickMotApp(),
      ),
    );

    // Immediately shows the shimmer loading skeleton.
    expect(find.byType(HomeSkeleton), findsOneWidget);

    // Advance past the simulated 2-second network load.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(HomeSkeleton), findsNothing);
    expect(find.text(AppConstants.characterStatuses.first), findsOneWidget);
    expect(find.text(AppConstants.moreCharactersTitle), findsOneWidget);
    expect(find.text('Rick Sanchez'), findsWidgets);
  });

  testWidgets('App shows no-network toast when offline', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          networkServiceProvider.overrideWithValue(
            const _FakeNetworkService(false),
          ),
        ],
        child: const RickMotApp(),
      ),
    );

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.errorTitle), findsNothing);
    expect(find.text(AppConstants.noNetworkToast), findsOneWidget);
  });
}
