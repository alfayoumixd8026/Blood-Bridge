import 'package:flutter/material.dart';
import 'package:get/get.dart';

class GlobalUtilities {
  Future<void> closeAllDialogs() async {
    Get.closeAllSnackbars();
    if (Get.isDialogOpen ?? false) {
      Get.until((_) => !(Get.isDialogOpen ?? false));
    }
    if (Get.isBottomSheetOpen ?? false) {
      Get.until((_) => !(Get.isBottomSheetOpen ?? false));
    }
  }

  /// Scale dialog for confirmations and other modals.
  Future<T?> showScaleDialog<T>({
    BuildContext? context,
    required Widget widget,
    bool dismissible = true,
    Color? barrierColor,
    Duration transitionDuration = const Duration(milliseconds: 280),
  }) {
    final dialogContext = context ?? Get.overlayContext ?? Get.context;
    if (dialogContext == null) return Future.value(null);

    return showGeneralDialog<T>(
      context: dialogContext,
      barrierDismissible: dismissible,
      barrierLabel: MaterialLocalizations.of(dialogContext).modalBarrierDismissLabel,
      barrierColor: barrierColor ?? Colors.black.withValues(alpha: 0.45),
      transitionDuration: transitionDuration,
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(child: widget);
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final scaleAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        );

        return ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1).animate(scaleAnimation),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
    );
  }

  /// Full-screen no-internet dialog — same pattern as SbRoute.
  void scaleDialog(Widget widget, {bool dismissible = false}) {
    Get.generalDialog(
      pageBuilder: (ctx, a1, a2) => Container(),
      transitionBuilder: (ctx, a1, a2, child) {
        final curve = Curves.easeInOut.transform(a1.value);
        return Transform.scale(
          scale: curve,
          child: widget,
        );
      },
      barrierColor: Get.theme.scaffoldBackgroundColor.withValues(alpha: 0.6),
      barrierDismissible: dismissible,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
