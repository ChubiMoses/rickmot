import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';

/// Clean reusable empty and error feedback view matching the dark cinematic UI.
class StateFeedbackView extends StatelessWidget {
  const StateFeedbackView({
    super.key,
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  factory StateFeedbackView.empty({
    Key? key,
    required VoidCallback onReset,
    String? message,
  }) {
    return StateFeedbackView(
      key: key,
      icon: Icons.search_off_rounded,
      accentColor: const Color(0xFF94A3B8),
      title: AppConstants.emptyTitle,
      message: message ?? AppConstants.emptyMessage,
      actionLabel: AppConstants.resetFiltersLabel,
      onAction: onReset,
    );
  }

  factory StateFeedbackView.error({
    Key? key,
    required VoidCallback onRetry,
    String? message,
  }) {
    return StateFeedbackView(
      key: key,
      icon: Icons.wifi_off_rounded,
      accentColor: const Color(0xFFEF4444),
      title: AppConstants.errorTitle,
      message: message ?? AppConstants.errorMessage,
      actionLabel: AppConstants.retryLabel,
      onAction: onRetry,
    );
  }

  final IconData icon;
  final Color accentColor;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
      child: Center(
        child: Column(
          mainAxisSize: .min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withValues(alpha: 0.14),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.3),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.2),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: Icon(icon, size: 38, color: accentColor),
            ),
            const SizedBox(height: 22),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.62),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.onSurface,
                foregroundColor: colorScheme.surface,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              onPressed: onAction,
              child: Text(
                actionLabel,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
