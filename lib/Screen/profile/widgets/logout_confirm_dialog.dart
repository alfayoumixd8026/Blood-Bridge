import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../helper/custom/app_dialog.dart';
import '../../../helper/lang/dictionary_map.dart';
import '../profile_settings_controller.dart';

class LogoutConfirmDialog extends StatelessWidget {
  const LogoutConfirmDialog({super.key});

  void _close(BuildContext context) {
    final navigator = Navigator.of(context, rootNavigator: true);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileSettingsController>(
      id: ProfileSettingsController.logoutDialogId,
      builder: (controller) {
        return AppDialog(
          icon: Icons.logout_rounded,
          title: 'Logout confirm title'.lang,
          message: 'Logout confirm message'.lang,
          primaryText: 'Logout'.lang,
          secondaryText: 'Cancel'.lang,
          isPrimaryLoading: controller.isLoggingOut,
          isSecondaryEnabled: !controller.isLoggingOut,
          onPrimary: () => controller.logout(
            closeDialog: () => _close(context),
          ),
          onSecondary: () => _close(context),
        );
      },
    );
  }
}
