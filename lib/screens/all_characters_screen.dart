import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/character.dart';
import '../providers/characters_provider.dart';
import '../widgets/app_toast.dart';
import '../widgets/character_avatar.dart';
import '../widgets/search_filter_bar.dart';
import '../widgets/state_feedback_view.dart';
import '../widgets/status_badge.dart';
import 'character_detail_screen.dart';

/// Full vertical character directory with lazy-loaded infinite scroll,
/// search, and status filtering powered by [charactersProvider].
class AllCharactersScreen extends ConsumerStatefulWidget {
  const AllCharactersScreen({super.key});

  @override
  ConsumerState<AllCharactersScreen> createState() =>
      _AllCharactersScreenState();
}

class _AllCharactersScreenState extends ConsumerState<AllCharactersScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(charactersProvider).searchQuery;
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 320) {
      ref.read(charactersProvider.notifier).loadMore();
    }
  }

  void _openDetail(Character character, List<Character> allCharacters) {
    final related = allCharacters
        .where((c) => c.id != character.id)
        .take(10)
        .toList();
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 340),
        pageBuilder: (_, animation, _) => FadeTransition(
          opacity: animation,
          child: CharacterDetailScreen(
            character: character,
            relatedCharacters: related,
            heroTag: 'all-${character.id}',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final state = ref.watch(charactersProvider);
    final notifier = ref.read(charactersProvider.notifier);

    ref.listen<String?>(
      charactersProvider.select((s) => s.errorMessage),
      (previous, next) {
        if (next != null && next != previous && mounted) {
          showNoNetworkToast(
            context,
            message: next,
            onRetry: notifier.refresh,
          );
          notifier.clearError();
        }
      },
    );

    const bgColor = Color(0xFF0A0A0C);
    final characters = state.characters;
    final showFooter = state.isLoadingMore ||
        (!state.hasNextPage && characters.isNotEmpty && !state.isLoading);

    return Scaffold(
      backgroundColor: isDark ? bgColor : theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: isDark ? bgColor : theme.colorScheme.surface,
        title: const Text(AppConstants.allCharactersTitle),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 30),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 6),
              SearchFilterBar(
                controller: _searchController,
                statuses: AppConstants.characterStatuses,
                selectedStatus: state.selectedStatus,
                onSearchChanged: (value) {
                  setState(() {});
                  notifier.search(value);
                },
                onClearSearch: () {
                  _searchController.clear();
                  setState(() {});
                  notifier.search('');
                },
                onStatusSelected: notifier.selectStatus,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : characters.isEmpty
                        ? StateFeedbackView.empty(
                            onReset: () {
                              _searchController.clear();
                              notifier.resetFilters();
                            },
                          )
                        : RefreshIndicator(
                            onRefresh: notifier.refresh,
                            child: ListView.builder(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(bottom: 28),
                              itemCount:
                                  characters.length + (showFooter ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index >= characters.length) {
                                  if (state.isLoadingMore) {
                                    return const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 20,
                                      ),
                                      child: Center(
                                        child: SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 20,
                                    ),
                                    child: Center(
                                      child: Text(
                                        AppConstants.allCharactersLoadedLabel,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme.colorScheme.onSurface
                                                  .withValues(alpha: 0.5),
                                            ),
                                      ),
                                    ),
                                  );
                                }

                                final character = characters[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _CharacterListRow(
                                    character: character,
                                    isDark: isDark,
                                    onTap: () =>
                                        _openDetail(character, characters),
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CharacterListRow extends StatelessWidget {
  const _CharacterListRow({
    required this.character,
    required this.isDark,
    required this.onTap,
  });

  final Character character;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardBg = isDark ? const Color(0xFF14141A) : Colors.white;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CharacterAvatar(
                heroTag: 'all-${character.id}',
                imageUrl: character.imageUrl,
                width: 78,
                height: 78,
                borderRadius: 16,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  mainAxisSize: .min,
                  children: [
                    Text(
                      character.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        StatusBadge(status: character.status, onDark: isDark),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            character.species,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.62,
                              ),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      character.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.52,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
