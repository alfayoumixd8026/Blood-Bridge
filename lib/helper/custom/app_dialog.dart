import 'package:flutter/material.dart';

import '../../constant/app_colors.dart';

class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.content,
    this.showCloseButton = false,
    this.primaryText,
    this.onPrimary,
    this.secondaryText,
    this.onSecondary,
    this.isPrimaryLoading = false,
    this.isSecondaryEnabled = true,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? content;
  final bool showCloseButton;
  final String? primaryText;
  final VoidCallback? onPrimary;
  final String? secondaryText;
  final VoidCallback? onSecondary;
  final bool isPrimaryLoading;
  final bool isSecondaryEnabled;

  static Future<T?> show<T>({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? message,
    Widget? content,
    bool showCloseButton = false,
    bool barrierDismissible = true,
    String? primaryText,
    VoidCallback? onPrimary,
    String? secondaryText,
    VoidCallback? onSecondary,
    bool isPrimaryLoading = false,
    bool isSecondaryEnabled = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => AppDialog(
        icon: icon,
        title: title,
        message: message,
        content: content,
        showCloseButton: showCloseButton,
        primaryText: primaryText,
        onPrimary: onPrimary,
        secondaryText: secondaryText,
        onSecondary: onSecondary,
        isPrimaryLoading: isPrimaryLoading,
        isSecondaryEnabled: isSecondaryEnabled,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showCloseButton)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  onPressed: isPrimaryLoading
                      ? null
                      : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Colors.black45),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 28),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
            if (content != null) ...[
              const SizedBox(height: 18),
              content!,
            ],
            if (primaryText != null || secondaryText != null) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  if (secondaryText != null)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: !isSecondaryEnabled || isPrimaryLoading
                            ? null
                            : onSecondary ??
                                () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.black87,
                          side: const BorderSide(color: Color(0xFFD9D4D5)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(secondaryText!),
                      ),
                    ),
                  if (secondaryText != null && primaryText != null)
                    const SizedBox(width: 12),
                  if (primaryText != null)
                    Expanded(
                      child: ElevatedButton(
                        onPressed:
                            isPrimaryLoading || onPrimary == null ? null : onPrimary,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0xFFD8A4AC),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: isPrimaryLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(primaryText!),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
