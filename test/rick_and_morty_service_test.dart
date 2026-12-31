import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:rickmot/core/constants.dart';
import 'package:rickmot/services/rick_and_morty_service.dart';

void main() {
  final samplePayload = jsonEncode({
    'info': {
      'count': 826,
      'pages': 42,
      'next': 'https://rickandmortyapi.com/api/character?page=2',
      'prev': null,
    },
    'results': [
      {
        'id': 1,
        'name': 'Rick Sanchez',
        'status': 'Alive',
        'species': 'Human',
        'type': '',
        'gender': 'Male',
        'origin': {'name': 'Earth (C-137)'},
        'location': {'name': 'Citadel of Ricks'},
        'image': 'https://rickandmortyapi.com/api/character/avatar/1.jpeg',
        'episode': [
          'https://rickandmortyapi.com/api/episode/1',
          'https://rickandmortyapi.com/api/episode/2',
        ],
      },
    ],
  });

  group('RickAndMortyService', () {
    test('parses characters and sends expected query params', () async {
      late Uri capturedUri;
      final client = MockClient((request) async {
        capturedUri = request.url;
        return http.Response(samplePayload, 200);
      });

      final service = RickAndMortyService(client: client);
      final response = await service.fetchCharacters(
        page: 2,
        name: 'Rick',
        status: 'Alive',
      );

      expect(capturedUri.queryParameters['page'], '2');
      expect(capturedUri.queryParameters['name'], 'Rick');
      expect(capturedUri.queryParameters['status'], 'alive');
      expect(response.info.count, 826);
      expect(response.info.hasNextPage, isTrue);
      expect(response.results.length, 1);
      expect(response.results.first.name, 'Rick Sanchez');
      expect(response.results.first.episodeCount, 2);
      expect(response.results.first.origin, 'Earth (C-137)');
    });

    test('omits status query param when filter is All', () async {
      late Uri capturedUri;
      final client = MockClient((request) async {
        capturedUri = request.url;
        return http.Response(samplePayload, 200);
      });

      final service = RickAndMortyService(client: client);
      await service.fetchCharacters(status: 'All');

      expect(capturedUri.queryParameters.containsKey('status'), isFalse);
    });

    test('returns empty response on 404', () async {
      final client = MockClient(
        (_) async => http.Response('{"error":"There is nothing here"}', 404),
      );

      final service = RickAndMortyService(client: client);
      final response = await service.fetchCharacters(name: 'zzzzzz');

      expect(response.results, isEmpty);
      expect(response.info.count, 0);
    });

    test('throws ApiException on server error', () async {
      final client = MockClient(
        (_) async => http.Response('Server Error', 500),
      );

      final service = RickAndMortyService(client: client);

      await expectLater(
        service.fetchCharacters(),
        throwsA(isA<ApiException>()),
      );
    });

    test('throws friendly ApiException on SocketException', () async {
      final client = MockClient(
        (_) async => throw const SocketException('No route to host'),
      );

      final service = RickAndMortyService(client: client);

      await expectLater(
        service.fetchCharacters(),
        throwsA(
          predicate<ApiException>(
            (e) => e.message == AppConstants.noNetworkToast,
          ),
        ),
      );
    });
  });
}
