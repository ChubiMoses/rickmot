import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/character.dart';
import 'character_avatar.dart';

/// Exact stacked playing-card fan carousel with depth-sorted z-ordering
/// and bottom-center rotation pivot.
class FeaturedCarousel extends StatefulWidget {
  const FeaturedCarousel({
    super.key,
    required this.characters,
    required this.onCardTap,
    required this.onActiveChanged,
  });

  final List<Character> characters;
  final ValueChanged<Character> onCardTap;
  final ValueChanged<int> onActiveChanged;

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _snapController;
  Animation<double>? _snapAnimation;
  Timer? _autoPlayTimer;

  double _page = 0;
  int _activeIndex = 0;

  static const Duration _autoPlayInterval = Duration(milliseconds: 3500);

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..addListener(() {
        final anim = _snapAnimation;
        if (anim != null) {
          setState(() => _page = anim.value);
        }
      });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _startAutoPlay();
    });
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    if (widget.characters.length <= 1) return;
    _autoPlayTimer = Timer.periodic(_autoPlayInterval, (_) {
      if (!mounted || widget.characters.length <= 1) return;
      if (!TickerMode.valuesOf(context).enabled) return;
      if (ModalRoute.of(context)?.isCurrent == false) return;
      _animateToPage(
        _page.roundToDouble() + 1,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _stopAutoPlay() {
    _autoPlayTimer?.cancel();
  }

  @override
  void didUpdateWidget(covariant FeaturedCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final firstChanged = widget.characters.isNotEmpty &&
        (oldWidget.characters.isEmpty ||
            widget.characters.first.id != oldWidget.characters.first.id);
    if (firstChanged || _activeIndex >= widget.characters.length) {
      _snapController.stop();
      _page = 0;
      _activeIndex = 0;
      _startAutoPlay();
    } else if (oldWidget.characters.length != widget.characters.length) {
      _startAutoPlay();
    }
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _snapController.dispose();
    super.dispose();
  }

  double _wrapPage(double value, int count) {
    final m = value % count;
    return m < 0 ? m + count : m;
  }

  double _signedOffset(int index, double page, int count) {
    var diff = index - page;
    while (diff > count / 2) {
      diff -= count;
    }
    while (diff < -count / 2) {
      diff += count;
    }
    return diff;
  }

  void _animateToPage(
    double target, {
    Duration duration = const Duration(milliseconds: 320),
    Curve curve = Curves.easeOutCubic,
  }) {
    _snapController.stop();
    _snapController.duration = duration;
    _snapAnimation = Tween<double>(begin: _page, end: target).animate(
      CurvedAnimation(parent: _snapController, curve: curve),
    );
    _snapController.forward(from: 0);

    final count = widget.characters.length;
    final nextIndex = _wrapPage(target, count).round() % count;
    if (nextIndex != _activeIndex) {
      _activeIndex = nextIndex;
      widget.onActiveChanged(nextIndex);
    }
  }

  void _onDragStart(DragStartDetails details) {
    _stopAutoPlay();
    _snapController.stop();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _snapController.stop();
    setState(() {
      _page -= details.primaryDelta! / 210;
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    double target = _page.roundToDouble();
    if (velocity < -320) {
      target = _page.floorToDouble() + 1;
    } else if (velocity > 320) {
      target = _page.ceilToDouble() - 1;
    }
    _animateToPage(target);
    _startAutoPlay();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final characters = widget.characters;
    final count = characters.length;
    final safeIndex = _activeIndex.clamp(0, count - 1);
    final active = characters[safeIndex];

    // Compute visible cards and sort back-to-front so center card sits on top.
    final entries = <({int index, double offset})>[];
    for (var i = 0; i < count; i++) {
      final offset = _signedOffset(i, _page, count);
      if (offset.abs() <= 2.45) {
        entries.add((index: i, offset: offset));
      }
    }
    entries.sort((a, b) => b.offset.abs().compareTo(a.offset.abs()));

    final pillBg = isDark
        ? const Color(0xFF1F1F24)
        : Colors.black.withValues(alpha: 0.08);
    final pillFg = isDark ? Colors.white : const Color(0xFF18181B);

    return Column(
      mainAxisSize: .min,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: _onDragStart,
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          child: SizedBox(
            height: 310,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: entries.map((entry) {
                final character = characters[entry.index];
                final offset = entry.offset;
                final absOffset = offset.abs();

                // Lock all cards behind the front card at the bottom edge;
                // let bottomCenter rotation fan only the upper edges.
                final angle = offset * (7.5 * math.pi / 180);
                final translateX = offset * 8;
                final translateY = -absOffset * 8;
                final scale = (1 - absOffset * 0.085).clamp(0.76, 1.0);
                final opacity = (1 - absOffset * 0.14).clamp(0.5, 1.0);
                final isFront = absOffset < 0.35;
                final haloColor = isDark
                    ? Colors.white.withValues(alpha: isFront ? 0.09 : 0.06)
                    : Colors.black.withValues(alpha: isFront ? 0.08 : 0.05);

                return Transform.translate(
                  offset: Offset(translateX, translateY),
                  child: Transform.rotate(
                    angle: angle,
                    alignment: Alignment.bottomCenter,
                    child: Transform.scale(
                      scale: scale,
                      alignment: Alignment.bottomCenter,
                      child: Opacity(
                        opacity: opacity,
                        child: GestureDetector(
                          onTap: () {
                            if (isFront) {
                              widget.onCardTap(character);
                            } else {
                              _animateToPage(_page + offset);
                              _startAutoPlay();
                            }
                          },
                          child: Container(
                            // Halo wraps ONLY the upper section (top/left/right),
                            // fading out to zero at the bottom edge.
                            padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(42),
                                bottom: Radius.circular(32),
                              ),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  haloColor,
                                  haloColor.withValues(alpha: haloColor.a * 0.5),
                                  Colors.transparent,
                                ],
                                stops: const [0.0, 0.58, 0.92],
                              ),
                            ),
                            child: Container(
                              width: 192,
                              height: 274,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(32),
                                boxShadow: isFront
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.45,
                                          ),
                                          blurRadius: 24,
                                          offset: const Offset(0, -2),
                                        ),
                                      ]
                                    : null,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: CharacterAvatar(
                                heroTag: 'character-${character.id}',
                                imageUrl: character.imageUrl,
                                width: 192,
                                height: 274,
                                borderRadius: 32,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 18),
        // Centered spotlight title & metadata pills.
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: child,
          ),
          child: Column(
            key: ValueKey(active.id),
            children: [
              Text(
                active.species,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  active.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  _DarkMetaPill(
                    label: active.status,
                    background: pillBg,
                    foreground: pillFg,
                  ),
                  _DarkMetaPill(
                    label: active.gender,
                    background: pillBg,
                    foreground: pillFg,
                  ),
                  _DarkMetaPill(
                    label: '${active.episodeCount} ${AppConstants.episodesSuffix}',
                    background: pillBg,
                    foreground: pillFg,
                    icon: Icons.star_rounded,
                    iconColor: const Color(0xFFFACC15),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        // Clean round dot indicator matching the reference.
        Row(
          mainAxisAlignment: .center,
          children: List.generate(count, (index) {
            final isActive = index == _activeIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: isActive ? 9 : 5,
              height: isActive ? 9 : 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive
                    ? (isDark ? Colors.white : const Color(0xFF18181B))
                    : (isDark
                        ? Colors.white.withValues(alpha: 0.3)
                        : Colors.black.withValues(alpha: 0.2)),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _DarkMetaPill extends StatelessWidget {
  const _DarkMetaPill({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    this.iconColor,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final text = label.isEmpty
        ? AppConstants.unknownStatus
        : '${label[0].toUpperCase()}${label.substring(1)}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: TextStyle(
              color: foreground,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
