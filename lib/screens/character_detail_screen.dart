import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/character.dart';

/// Dark cinematic streaming-style character detail screen matching the
/// spotlight carousel home screen.
class CharacterDetailScreen extends StatefulWidget {
  const CharacterDetailScreen({
    super.key,
    required this.character,
    required this.relatedCharacters,
    this.heroTag,
  });

  final Character character;
  final List<Character> relatedCharacters;
  final Object? heroTag;

  @override
  State<CharacterDetailScreen> createState() => _CharacterDetailScreenState();
}

class _CharacterDetailScreenState extends State<CharacterDetailScreen> {
  bool _isFavorite = false;

  void _openRelated(Character target) {
    final nextRelated = widget.relatedCharacters
        .where((c) => c.id != target.id)
        .toList();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, animation, _) => FadeTransition(
          opacity: animation,
          child: CharacterDetailScreen(
            character: target,
            relatedCharacters: [widget.character, ...nextRelated],
            heroTag: 'related-${target.id}',
          ),
        ),
      ),
    );
  }

  void _toggleFavorite() {
    setState(() => _isFavorite = !_isFavorite);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _isFavorite
                ? AppConstants.addedToFavorites
                : AppConstants.removedFromFavorites,
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1400),
        ),
      );
  }

  void _showEpisodesNotice() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(AppConstants.episodesComingSoon),
          behavior: SnackBarBehavior.floating,
          duration: Duration(milliseconds: 1500),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final character = widget.character;
    final statusColor = AppTheme.statusColor(character.status);
    final statusText = character.status.isEmpty
        ? AppConstants.unknownStatus
        : '${character.status[0].toUpperCase()}${character.status.substring(1)}';
    final screenHeight = MediaQuery.sizeOf(context).height;
    final heroHeight = (screenHeight * 0.36).clamp(260.0, 340.0);

    const bgColor = Color(0xFF0A0A0C);
    const mutedText = Color(0xFFA1A1AA);
    const buttonBg = Color(0xFF3A3A3E);

    return Scaffold(
      backgroundColor: bgColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 36),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            // Full-bleed dark hero portrait with floating circular buttons.
            SizedBox(
              width: double.infinity,
              height: heroHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: widget.heroTag ?? 'character-${character.id}',
                    flightShuttleBuilder: (
                      flightContext,
                      animation,
                      direction,
                      fromHeroContext,
                      toHeroContext,
                    ) {
                      final curved = CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      );
                      return AnimatedBuilder(
                        animation: curved,
                        builder: (context, _) {
                          final t = direction == HeroFlightDirection.push
                              ? curved.value
                              : 1 - curved.value;
                          final radius = (1 - t) * 28.0;
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(radius),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  character.imageUrl,
                                  fit: BoxFit.cover,
                                ),
                                Opacity(
                                  opacity: t,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.black.withValues(alpha: 0.42),
                                          Colors.transparent,
                                          bgColor.withValues(alpha: 0.7),
                                          bgColor,
                                        ],
                                        stops: const [0.0, 0.3, 0.82, 1.0],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          character.imageUrl,
                          width: double.infinity,
                          height: heroHeight,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: Colors.white.withValues(alpha: 0.06),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.person_rounded,
                              size: 56,
                              color: Colors.white.withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                        // Gradient travels WITH the hero so it never pops on landing.
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.42),
                                Colors.transparent,
                                bgColor.withValues(alpha: 0.7),
                                bgColor,
                              ],
                              stops: const [0.0, 0.3, 0.82, 1.0],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Top circular back & more buttons.
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            _CircleIconButton(
                              icon: Icons.chevron_left_rounded,
                              onTap: () => Navigator.of(context).maybePop(),
                            ),
                            const Spacer(),
                            _CircleIconButton(
                              icon: Icons.more_horiz_rounded,
                              onTap: _showEpisodesNotice,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Bottom-left ID label mirroring "Preview".
                  Positioned(
                    left: 18,
                    bottom: 14,
                    child: Text(
                      '${AppConstants.characterIdPrefix}${character.id}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Main content block.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  const SizedBox(height: 6),
                  // Title + quick action icons row.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          character.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                            height: 1.1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _toggleFavorite,
                        icon: Icon(
                          _isFavorite
                              ? Icons.check_rounded
                              : Icons.add_rounded,
                          color: _isFavorite ? AppTheme.aliveGreen : Colors.white,
                          size: 28,
                        ),
                      ),
                      IconButton(
                        onPressed: _showEpisodesNotice,
                        icon: const Icon(
                          Icons.share_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Compact metadata line matching streaming detail hierarchy.
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        character.species,
                        style: const TextStyle(
                          color: mutedText,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        character.gender,
                        style: const TextStyle(
                          color: mutedText,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${character.episodeCount} ${AppConstants.episodesSuffix}',
                        style: const TextStyle(
                          color: mutedText,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Highlight row mirroring "Most Liked".
                  Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.public_rounded,
                          size: 13,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${AppConstants.originLabel}: ${character.origin}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // Full-width rounded action button mirroring "Play".
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: buttonBg,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      onPressed: _showEpisodesNotice,
                      icon: const Icon(Icons.play_arrow_rounded, size: 22),
                      label: Text(
                        '${AppConstants.viewEpisodesLabel} '
                        '(${character.episodeCount})',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  // About section mirroring "Prolog".
                  const Text(
                    AppConstants.aboutLabel,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${character.name} is a ${character.status.toLowerCase()} '
                    '${character.species.toLowerCase()} '
                    '(${character.gender.toLowerCase()}) originally from '
                    '${character.origin}. Last seen at ${character.location}, '
                    'with ${character.episodeCount} episode appearances across '
                    'the multiverse.',
                    style: const TextStyle(
                      color: mutedText,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  if (widget.relatedCharacters.isNotEmpty) ...[
                    const SizedBox(height: 26),
                    // Circular avatar strip mirroring "Top Cast".
                    const Text(
                      AppConstants.moreCharactersTitle,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 118,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.relatedCharacters.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 16),
                        itemBuilder: (context, index) {
                          final related = widget.relatedCharacters[index];
                          return GestureDetector(
                            onTap: () => _openRelated(related),
                            child: SizedBox(
                              width: 78,
                              child: Column(
                                children: [
                                  ClipOval(
                                    child: Image.network(
                                      related.imageUrl,
                                      width: 68,
                                      height: 68,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(
                                        width: 68,
                                        height: 68,
                                        color: buttonBg,
                                        child: const Icon(
                                          Icons.person_rounded,
                                          color: mutedText,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    related.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    related.species,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: mutedText,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.22),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: Colors.white, size: 24),
        ),
      ),
    );
  }
}
