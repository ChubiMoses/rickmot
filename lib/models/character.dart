/// Immutable model representing a Rick and Morty API character.
class Character {
  const Character({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.type,
    required this.gender,
    required this.origin,
    required this.location,
    required this.imageUrl,
    required this.episodes,
  });

  final int id;
  final String name;
  final String status;
  final String species;
  final String type;
  final String gender;
  final String origin;
  final String location;
  final String imageUrl;
  final List<String> episodes;

  int get episodeCount => episodes.length;

  factory Character.fromJson(Map<String, dynamic> json) {
    final originMap = json['origin'] as Map<String, dynamic>?;
    final locationMap = json['location'] as Map<String, dynamic>?;
    final rawEpisodes = json['episode'] as List<dynamic>? ?? const [];

    return Character(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'Unknown',
      status: json['status'] as String? ?? 'unknown',
      species: json['species'] as String? ?? 'Unknown',
      type: json['type'] as String? ?? '',
      gender: json['gender'] as String? ?? 'unknown',
      origin: originMap?['name'] as String? ?? 'unknown',
      location: locationMap?['name'] as String? ?? 'unknown',
      imageUrl: json['image'] as String? ?? '',
      episodes: rawEpisodes.map((e) => e.toString()).toList(),
    );
  }
}

/// Pagination metadata returned by the Rick and Morty API.
class PageInfo {
  const PageInfo({
    required this.count,
    required this.pages,
    this.next,
    this.prev,
  });

  final int count;
  final int pages;
  final String? next;
  final String? prev;

  bool get hasNextPage => next != null && next!.isNotEmpty;

  static const PageInfo empty = PageInfo(count: 0, pages: 0);

  factory PageInfo.fromJson(Map<String, dynamic> json) {
    return PageInfo(
      count: json['count'] as int? ?? 0,
      pages: json['pages'] as int? ?? 0,
      next: json['next'] as String?,
      prev: json['prev'] as String?,
    );
  }
}

/// Paginated response wrapper for `/api/character`.
class CharacterResponse {
  const CharacterResponse({
    required this.info,
    required this.results,
  });

  final PageInfo info;
  final List<Character> results;

  static const CharacterResponse empty = CharacterResponse(
    info: PageInfo.empty,
    results: [],
  );

  factory CharacterResponse.fromJson(Map<String, dynamic> json) {
    final infoJson = json['info'] as Map<String, dynamic>? ?? const {};
    final rawResults = json['results'] as List<dynamic>? ?? const [];

    return CharacterResponse(
      info: PageInfo.fromJson(infoJson),
      results: rawResults
          .map((item) => Character.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
