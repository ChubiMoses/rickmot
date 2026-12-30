import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';

/// Shows a sleek floating no-network toast with an optional retry action.
void showNoNetworkToast(
  BuildContext context, {
  String message = AppConstants.noNetworkToast,
  VoidCallback? onRetry,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        backgroundColor: const Color(0xFF1F1F24),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: const Color(0xFFEF4444).withValues(alpha: 0.45),
            width: 1,
          ),
        ),
        content: Row(
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              color: Color(0xFFEF4444),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        action: onRetry == null
            ? null
            : SnackBarAction(
                label: AppConstants.retryLabel,
                textColor: const Color(0xFFFCA5A5),
                onPressed: onRetry,
              ),
      ),
    );
}
