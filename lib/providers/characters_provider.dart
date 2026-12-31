import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../models/character.dart';
import '../services/rick_and_morty_service.dart';

/// Immutable UI state for the characters feed, search, filters, and pagination.
class CharactersState {
  const CharactersState({
    this.characters = const [],
    this.isLoading = true,
    this.isLoadingMore = false,
    this.hasNextPage = false,
    this.currentPage = 1,
    this.searchQuery = '',
    this.selectedStatus = 'All',
    this.errorMessage,
  });

  final List<Character> characters;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasNextPage;
  final int currentPage;
  final String searchQuery;
  final String selectedStatus;
  final String? errorMessage;

  CharactersState copyWith({
    List<Character>? characters,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasNextPage,
    int? currentPage,
    String? searchQuery,
    String? selectedStatus,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CharactersState(
      characters: characters ?? this.characters,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      currentPage: currentPage ?? this.currentPage,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages fetching, debounced search, status filtering, and pagination
/// against [RickAndMortyService].
class CharactersNotifier extends Notifier<CharactersState> {
  Timer? _debounce;
  int _requestId = 0;

  @override
  CharactersState build() {
    ref.onDispose(() => _debounce?.cancel());
    // Trigger initial fetch right after the first state build.
    Future.microtask(_fetchFirstPage);
    return CharactersState(
      selectedStatus: AppConstants.characterStatuses.first,
    );
  }

  Future<void> refresh() => _fetchFirstPage();

  void selectStatus(String status) {
    if (state.selectedStatus == status && state.errorMessage == null) return;
    _debounce?.cancel();
    state = state.copyWith(selectedStatus: status, clearError: true);
    _fetchFirstPage();
  }

  void search(String query) {
    _debounce?.cancel();
    state = state.copyWith(searchQuery: query);
    _debounce = Timer(const Duration(milliseconds: 380), _fetchFirstPage);
  }

  void resetFilters() {
    _debounce?.cancel();
    state = state.copyWith(
      searchQuery: '',
      selectedStatus: AppConstants.characterStatuses.first,
      clearError: true,
    );
    _fetchFirstPage();
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }

  Future<void> _fetchFirstPage() async {
    final id = ++_requestId;
    state = state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      clearError: true,
    );

    try {
      final response = await ref
          .read(rickAndMortyServiceProvider)
          .fetchCharacters(
            page: 1,
            name: state.searchQuery,
            status: state.selectedStatus,
          );
      if (id != _requestId) return;

      state = state.copyWith(
        characters: response.results,
        isLoading: false,
        currentPage: 1,
        hasNextPage: response.info.hasNextPage,
        clearError: true,
      );
    } on ApiException catch (e) {
      if (id != _requestId) return;
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    } catch (_) {
      if (id != _requestId) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppConstants.errorMessage,
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasNextPage) return;

    final nextPage = state.currentPage + 1;
    final id = _requestId;
    state = state.copyWith(isLoadingMore: true, clearError: true);

    try {
      final response = await ref
          .read(rickAndMortyServiceProvider)
          .fetchCharacters(
            page: nextPage,
            name: state.searchQuery,
            status: state.selectedStatus,
          );
      if (id != _requestId) return;

      state = state.copyWith(
        characters: [...state.characters, ...response.results],
        isLoadingMore: false,
        currentPage: nextPage,
        hasNextPage: response.info.hasNextPage,
      );
    } on ApiException catch (e) {
      if (id != _requestId) return;
      state = state.copyWith(isLoadingMore: false, errorMessage: e.message);
    } catch (_) {
      if (id != _requestId) return;
      state = state.copyWith(
        isLoadingMore: false,
        errorMessage: AppConstants.errorMessage,
      );
    }
  }
}

final charactersProvider =
    NotifierProvider<CharactersNotifier, CharactersState>(
      CharactersNotifier.new,
    );
