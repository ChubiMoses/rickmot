import 'package:material_ui/material_ui.dart';

import 'shimmer.dart';

class CharacterAvatar extends StatelessWidget {
  const CharacterAvatar({
    super.key,
    required this.heroTag,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius = 20,
    this.fit = BoxFit.cover,
  });

  final Object heroTag;
  final String imageUrl;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: heroTag,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.network(
          imageUrl,
          width: width,
          height: height,
          fit: fit,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded) return child;
            return Stack(
              fit: StackFit.passthrough,
              children: [
                if (frame == null)
                  Shimmer(
                    child: ShimmerBox(
                      width: width,
                      height: height ?? 120,
                      borderRadius: borderRadius,
                    ),
                  ),
                AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                  child: child,
                ),
              ],
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: width,
              height: height,
              color: Colors.white.withValues(alpha: 0.06),
              alignment: Alignment.center,
              child: Icon(
                Icons.person_rounded,
                size: 44,
                color: Colors.white.withValues(alpha: 0.55),
              ),
            );
          },
        ),
      ),
    );
  }
}
