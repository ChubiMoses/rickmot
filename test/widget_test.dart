import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rickmot/core/constants.dart';
import 'package:rickmot/main.dart';
import 'package:rickmot/models/character.dart';
import 'package:rickmot/services/rick_and_morty_service.dart';
import 'package:rickmot/widgets/home_skeleton.dart';

class _FakeRickAndMortyService extends RickAndMortyService {
  _FakeRickAndMortyService({this.shouldFail = false});

  final bool shouldFail;

  @override
  Future<CharacterResponse> fetchCharacters({
    int page = 1,
    String? name,
    String? status,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (shouldFail) {
      throw const ApiException(AppConstants.noNetworkToast);
    }
    return const CharacterResponse(
      info: PageInfo(count: 1, pages: 1),
      results: [
        Character(
          id: 1,
          name: 'Rick Sanchez',
          status: 'Alive',
          species: 'Human',
          type: '',
          gender: 'Male',
          origin: 'Earth (C-137)',
          location: 'Citadel of Ricks',
          imageUrl: 'https://rickandmortyapi.com/api/character/avatar/1.jpeg',
          episodes: ['https://rickandmortyapi.com/api/episode/1'],
        ),
      ],
    );
  }
}

void main() {
  testWidgets('App shows shimmer skeleton then renders live API characters', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          rickAndMortyServiceProvider.overrideWithValue(
            _FakeRickAndMortyService(),
          ),
        ],
        child: const RickMotApp(),
      ),
    );

    expect(find.byType(HomeSkeleton), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.byType(HomeSkeleton), findsNothing);
    expect(find.text(AppConstants.characterStatuses.first), findsOneWidget);
    expect(find.text(AppConstants.moreCharactersTitle), findsOneWidget);
    expect(find.text('Rick Sanchez'), findsWidgets);
  });

  testWidgets('App shows no-network toast when API fails', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          rickAndMortyServiceProvider.overrideWithValue(
            _FakeRickAndMortyService(shouldFail: true),
          ),
        ],
        child: const RickMotApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.noNetworkToast), findsOneWidget);
  });
}
