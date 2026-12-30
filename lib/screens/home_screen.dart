import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/mock_character.dart';
import '../widgets/character_poster_tile.dart';
import '../widgets/featured_carousel.dart';
import 'character_detail_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = AppConstants.characterStatuses.first;
  int _activeIndex = 0;
  bool _showSearch = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<MockCharacter> get _previewCharacters => MockCharacter.samples;

  void _onCharacterTap(MockCharacter character, {Object? heroTag}) {
    final related = _previewCharacters
        .where((c) => c.id != character.id)
        .toList();
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, animation, _) => FadeTransition(
          opacity: animation,
          child: CharacterDetailScreen(
            character: character,
            relatedCharacters: related,
            heroTag: heroTag,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final characters = _previewCharacters;
    final activeCharacter = characters[_activeIndex.clamp(0, characters.length - 1)];
    final activePalette = AppTheme.cardPalette(activeCharacter.id);

    final glowBase = isDark ? const Color(0xFF0A0A0F) : const Color(0xFFF6F7F4);
    final glowTint = Color.alphaBlend(
      activePalette.top.withValues(alpha: isDark ? 0.34 : 0.2),
      glowBase,
    );

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.32),
            radius: 1.05,
            colors: [glowTint, glowBase],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 28),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                const SizedBox(height: 10),
                // Top pill category tabs + search / theme icons.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: AppConstants.characterStatuses.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 6),
                            itemBuilder: (context, index) {
                              final status =
                                  AppConstants.characterStatuses[index];
                              final isSelected = status == _selectedStatus;
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedStatus = status),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 240),
                                  curve: Curves.easeOutCubic,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? activePalette.top
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: activePalette.top
                                                  .withValues(alpha: 0.45),
                                              blurRadius: 14,
                                              offset: const Offset(0, 4),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Text(
                                    status,
                                    style: TextStyle(
                                      color: isSelected
                                          ? activePalette.foreground
                                          : theme.colorScheme.onSurface
                                                .withValues(alpha: 0.72),
                                      fontSize: 14,
                                      fontWeight: isSelected
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: _showSearch
                            ? AppConstants.closeSearchTooltip
                            : AppConstants.searchTooltip,
                        onPressed: () {
                          setState(() {
                            _showSearch = !_showSearch;
                            if (!_showSearch) _searchController.clear();
                          });
                        },
                        icon: Icon(
                          _showSearch
                              ? Icons.close_rounded
                              : Icons.search_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
                // Expandable search bar keeping the hero spotlight clean.
                AnimatedSize(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  child: _showSearch
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            onChanged: (_) => setState(() {}),
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: AppConstants.searchHint,
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      tooltip: AppConstants.clearSearchTooltip,
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 20,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {});
                                      },
                                    )
                                  : null,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 22),
                // Fanned card deck spotlight carousel.
                FeaturedCarousel(
                  characters: characters,
                  onCardTap: (character) => _onCharacterTap(
                    character,
                    heroTag: 'character-${character.id}',
                  ),
                  onActiveChanged: (index) {
                    setState(() => _activeIndex = index);
                  },
                ),
                const SizedBox(height: 28),
                // Bottom "More Characters" gallery row.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Text(
                        AppConstants.moreCharactersTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => _onCharacterTap(
                          activeCharacter,
                          heroTag: 'character-${activeCharacter.id}',
                        ),
                        child: Text(
                          AppConstants.seeAllLabel,
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 210,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: characters.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final character = characters[index];
                      return CharacterPosterTile(
                        id: character.id,
                        name: character.name,
                        species: character.species,
                        status: character.status,
                        episodeCount: character.episodeCount,
                        imageUrl: character.imageUrl,
                        onTap: () => _onCharacterTap(
                          character,
                          heroTag: 'poster-${character.id}',
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
