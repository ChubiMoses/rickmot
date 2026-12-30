class AppConstants {
  AppConstants._();

  // API
  static const String baseUrl = 'https://rickandmortyapi.com/api';
  static const String charactersEndpoint = '/character';

  // Filters
  static const List<String> characterStatuses = [
    'All',
    'Alive',
    'Dead',
    'Unknown',
  ];

  // App UI text
  static const String appName = 'Rick & Morty';
  static const String exploreSubtitle = 'Explore the multiverse';
  static const String previewLabel = 'preview';
  static const String searchHint = 'Search characters...';
  static const String clearSearchTooltip = 'Clear search';
  static const String lightModeTooltip = 'Light mode';
  static const String darkModeTooltip = 'Dark mode';
  static const String unknownStatus = 'Unknown';
  static const String detailComingSoon = 'detail view coming soon';
  static const String episodesSuffix = 'EP';
  static const String moreCharactersTitle = 'More Characters';
  static const String seeAllLabel = 'See all';
  static const String searchTooltip = 'Search';
  static const String closeSearchTooltip = 'Close search';
  static const String breadcrumbHome = 'Home';
  static const String breadcrumbCharacters = 'Characters';
  static const String originLabel = 'Origin';
  static const String locationLabel = 'Last known location';
  static const String youMayLikeLabel = 'You may like these';
  static const String aboutLabel = 'About';
  static const String characterIdPrefix = 'Character #';
  static const String viewEpisodesLabel = 'View Episodes';
  static const String episodesComingSoon = 'Episode list coming soon';
  static const String addedToFavorites = 'Added to favorites';
  static const String removedFromFavorites = 'Removed from favorites';
}
