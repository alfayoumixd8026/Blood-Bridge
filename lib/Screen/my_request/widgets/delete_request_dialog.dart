import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../helper/custom/app_dialog.dart';
import '../../../helper/lang/dictionary_map.dart';
import '../my_request_controller.dart';

class DeleteRequestDialog extends StatelessWidget {
  const DeleteRequestDialog({super.key, required this.requestId});

  final String requestId;

  void _close(BuildContext context) {
    final navigator = Navigator.of(context, rootNavigator: true);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MyRequestController>(
      id: MyRequestController.deleteDialogId,
      builder: (controller) {
        return AppDialog(
          icon: Icons.delete_outline_rounded,
          title: 'Delete request'.lang,
          message: 'Delete request confirm'.lang,
          primaryText: 'Yes'.lang,
          secondaryText: 'No'.lang,
          isPrimaryLoading: controller.isDeleting,
          isSecondaryEnabled: !controller.isDeleting,
          onPrimary: () => controller.confirmDeleteRequest(
            requestId,
            closeDialog: () => _close(context),
          ),
          onSecondary: () => controller.cancelDeleteDialog(
            () => _close(context),
          ),
        );
      },
    );
  }
}
