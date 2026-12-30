import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'shimmer.dart';

/// Skeleton placeholder mirroring the fanned carousel and More Characters row.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Column(
        crossAxisAlignment: .start,
        children: [
          // Fanned deck placeholder matching FeaturedCarousel geometry.
          SizedBox(
            height: 310,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                _fanCard(angleDeg: -15, translateX: -16, translateY: -16, scale: 0.83),
                _fanCard(angleDeg: 15, translateX: 16, translateY: -16, scale: 0.83),
                _fanCard(angleDeg: -7.5, translateX: -8, translateY: -8, scale: 0.915),
                _fanCard(angleDeg: 7.5, translateX: 8, translateY: -8, scale: 0.915),
                const ShimmerBox(width: 192, height: 274, borderRadius: 32),
              ],
            ),
          ),
          const SizedBox(height: 18),
          // Spotlight title & metadata pill skeletons.
          const Center(child: ShimmerBox(width: 68, height: 14, borderRadius: 8)),
          const SizedBox(height: 10),
          const Center(child: ShimmerBox(width: 190, height: 28, borderRadius: 12)),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: .center,
            children: [
              ShimmerBox(width: 78, height: 34, borderRadius: 20),
              SizedBox(width: 10),
              ShimmerBox(width: 72, height: 34, borderRadius: 20),
              SizedBox(width: 10),
              ShimmerBox(width: 82, height: 34, borderRadius: 20),
            ],
          ),
          const SizedBox(height: 20),
          const Row(
            mainAxisAlignment: .center,
            children: [
              ShimmerBox(width: 9, height: 9, shape: BoxShape.circle),
              SizedBox(width: 8),
              ShimmerBox(width: 5, height: 5, shape: BoxShape.circle),
              SizedBox(width: 8),
              ShimmerBox(width: 5, height: 5, shape: BoxShape.circle),
              SizedBox(width: 8),
              ShimmerBox(width: 5, height: 5, shape: BoxShape.circle),
            ],
          ),
          const SizedBox(height: 32),
          // "More Characters" header skeleton.
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                ShimmerBox(width: 140, height: 20, borderRadius: 8),
                Spacer(),
                ShimmerBox(width: 52, height: 16, borderRadius: 8),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Horizontal poster tile skeletons.
          SizedBox(
            height: 210,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (_, _) => const ShimmerBox(
                width: 162,
                height: 206,
                borderRadius: 26,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _fanCard({
    required double angleDeg,
    required double translateX,
    required double translateY,
    required double scale,
  }) {
    return Transform.translate(
      offset: Offset(translateX, translateY),
      child: Transform.rotate(
        angle: angleDeg * math.pi / 180,
        alignment: Alignment.bottomCenter,
        child: Transform.scale(
          scale: scale,
          alignment: Alignment.bottomCenter,
          child: const ShimmerBox(width: 192, height: 274, borderRadius: 32),
        ),
      ),
    );
  }
}
