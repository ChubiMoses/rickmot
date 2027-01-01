import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../core/constants.dart';
import '../models/character.dart';

/// User-friendly error thrown by [RickAndMortyService].
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Clean REST client for the public Rick and Morty API.
class RickAndMortyService {
  RickAndMortyService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 10);

  Future<CharacterResponse> fetchCharacters({
    int page = 1,
    String? name,
    String? status,
  }) async {
    final queryParams = <String, String>{'page': '$page'};

    final trimmedName = name?.trim();
    if (trimmedName != null && trimmedName.isNotEmpty) {
      queryParams['name'] = trimmedName;
    }

    final trimmedStatus = status?.trim();
    if (trimmedStatus != null &&
        trimmedStatus.isNotEmpty &&
        trimmedStatus.toLowerCase() !=
            AppConstants.characterStatuses.first.toLowerCase()) {
      queryParams['status'] = trimmedStatus.toLowerCase();
    }

    final uri = Uri.parse(
      '${AppConstants.baseUrl}${AppConstants.charactersEndpoint}',
    ).replace(queryParameters: queryParams);

    const maxAttempts = 2;
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final response = await _client.get(uri).timeout(_timeout);

        if (response.statusCode == 200) {
          final decoded = jsonDecode(response.body) as Map<String, dynamic>;
          return CharacterResponse.fromJson(decoded);
        }

        // The API returns 404 when no characters match the search/filter query.
        if (response.statusCode == 404) {
          return CharacterResponse.empty;
        }

        throw ApiException(
          'Failed to load characters (error ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      } on SocketException {
        if (attempt < maxAttempts) {
          await Future<void>.delayed(const Duration(milliseconds: 400));
          continue;
        }
        throw const ApiException(AppConstants.noNetworkToast);
      } on http.ClientException {
        if (attempt < maxAttempts) {
          await Future<void>.delayed(const Duration(milliseconds: 400));
          continue;
        }
        throw const ApiException(AppConstants.noNetworkToast);
      } on TimeoutException {
        if (attempt < maxAttempts) {
          await Future<void>.delayed(const Duration(milliseconds: 400));
          continue;
        }
        throw const ApiException('Request timed out. Please try again.');
      } on FormatException {
        throw const ApiException('Received invalid data from the server.');
      }
    }

    throw const ApiException(AppConstants.noNetworkToast);
  }
}

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final rickAndMortyServiceProvider = Provider<RickAndMortyService>((ref) {
  final client = ref.watch(httpClientProvider);
  return RickAndMortyService(client: client);
});
