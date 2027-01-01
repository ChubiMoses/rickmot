import 'package:material_ui/material_ui.dart';

import 'shimmer.dart';

/// Skeleton list mirroring the rows on AllCharactersScreen.
class AllCharactersSkeleton extends StatelessWidget {
  const AllCharactersSkeleton({super.key, this.itemCount = 8});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF14141A) : Colors.white;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 28),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
        ),
        child: const Shimmer(
          child: Row(
            children: [
              ShimmerBox(width: 78, height: 78, borderRadius: 16),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  mainAxisSize: .min,
                  children: [
                    ShimmerBox(width: 150, height: 18, borderRadius: 8),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        ShimmerBox(width: 64, height: 22, borderRadius: 14),
                        SizedBox(width: 8),
                        ShimmerBox(width: 72, height: 14, borderRadius: 7),
                      ],
                    ),
                    SizedBox(height: 10),
                    ShimmerBox(width: 180, height: 12, borderRadius: 6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
