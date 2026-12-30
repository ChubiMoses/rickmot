import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import 'character_avatar.dart';
import 'status_badge.dart';

class CharacterCard extends StatefulWidget {
  const CharacterCard({
    super.key,
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.gender,
    required this.location,
    required this.imageUrl,
    required this.episodeCount,
    required this.onTap,
    this.animationIndex = 0,
  });

  final int id;
  final String name;
  final String status;
  final String species;
  final String gender;
  final String location;
  final String imageUrl;
  final int episodeCount;
  final VoidCallback onTap;
  final int animationIndex;

  @override
  State<CharacterCard> createState() => _CharacterCardState();
}

class _CharacterCardState extends State<CharacterCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.cardPalette(widget.id);
    final isDarkCard = palette.foreground == Colors.white;
    final staggerMs = (widget.animationIndex.clamp(0, 8)) * 55;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + staggerMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 22 * (1 - value)),
            child: child,
          ),
        );
      },
      child: AnimatedScale(
        scale: _pressed ? 0.965 : 1,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOut,
        child: Container(
          height: 196,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [palette.top, palette.bottom],
            ),
            boxShadow: [
              BoxShadow(
                color: palette.bottom.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              onHighlightChanged: (highlighted) {
                setState(() => _pressed = highlighted);
              },
              splashColor: palette.foreground.withValues(alpha: 0.14),
              highlightColor: palette.foreground.withValues(alpha: 0.06),
              child: Stack(
                children: [
                  // Soft decorative background circle echoing poster depth.
                  Positioned(
                    right: -28,
                    top: -28,
                    child: Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.foreground.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  // Large blended character portrait on the right.
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.28),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: CharacterAvatar(
                        heroTag: 'character-${widget.id}',
                        imageUrl: widget.imageUrl,
                        width: 112,
                        height: 112,
                        borderRadius: 22,
                      ),
                    ),
                  ),
                  // Editorial typography layout.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        StatusBadge(
                          status: widget.status,
                          onDark: isDarkCard,
                        ),
                        const SizedBox(height: 14),
                        Padding(
                          padding: const EdgeInsets.only(right: 124),
                          child: Column(
                            crossAxisAlignment: .start,
                            children: [
                              Text(
                                '${widget.species} • ${widget.gender}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: palette.mutedForeground,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: palette.foreground,
                                  fontSize: 22,
                                  height: 1.08,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Container(
                          height: 1,
                          color: palette.foreground.withValues(alpha: 0.18),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 15,
                              color: palette.mutedForeground,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                widget.location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: palette.mutedForeground,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${widget.episodeCount} ${AppConstants.episodesSuffix}',
                              style: TextStyle(
                                color: palette.foreground,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
