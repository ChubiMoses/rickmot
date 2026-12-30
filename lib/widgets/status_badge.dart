import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.onDark = false,
  });

  final String status;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final dotColor = AppTheme.statusColor(status);
    final label = status.isEmpty
        ? AppConstants.unknownStatus
        : '${status[0].toUpperCase()}${status.substring(1).toLowerCase()}';

    final bgColor = onDark
        ? Colors.black.withValues(alpha: 0.28)
        : Colors.white.withValues(alpha: 0.55);
    final textColor = onDark ? Colors.white : const Color(0xFF1C1917);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: dotColor.withValues(alpha: 0.75),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
