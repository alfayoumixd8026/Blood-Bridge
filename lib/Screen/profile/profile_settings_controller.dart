import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../helper/custom/app_snackbar.dart';
import '../../helper/global_utilities.dart';
import '../../helper/navigation/app_navigation.dart';
import '../../helper/storge/session_cache.dart';
import '../auth/auth_repo.dart';
import '../auth/auth_screen.dart';
import '../auth/auth_controller.dart';
import '../home/home_controller.dart';
import '../my_request/my_request_controller.dart';
import '../request/request_controller.dart';
import 'history/donation_history_controller.dart';
import 'history/request_history_controller.dart';
import 'profile_controller.dart';
import 'widgets/logout_confirm_dialog.dart';

class ProfileSettingsController extends GetxController {
  static const logoutDialogId = 'logout_dialog';

  final AuthRepo _authRepo = AuthRepo();
  final SessionCache _sessionCache = SessionCache();
  bool isLoggingOut = false;

  Future<void> confirmLogout(BuildContext context) async {
    if (isLoggingOut) return;

    await GlobalUtilities().showScaleDialog<void>(
      context: context,
      dismissible: false,
      widget: const LogoutConfirmDialog(),
    );
  }

  void restartFromSplash() {
    AppNavigation.restartFromSplash();
  }

  Future<void> logout({VoidCallback? closeDialog}) async {
    if (isLoggingOut) return;

    isLoggingOut = true;
    update([logoutDialogId]);

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      await _sessionCache.clearOnLogout(userId: userId);
      await _authRepo.logout();

      _deleteController<HomeController>();
      _deleteController<ProfileController>();
      _deleteController<MyRequestController>();
      _deleteController<RequestController>();
      _deleteController<RequestHistoryController>();
      _deleteController<DonationHistoryController>();
      _deleteController<AuthController>();

      closeDialog?.call();
      Get.offAll(() => const AuthScreen());
    } catch (_) {
      AppSnackbar.errorKey(
        titleKey: 'Logout',
        messageKey: 'auth_error_generic',
      );
    } finally {
      isLoggingOut = false;
      update([logoutDialogId]);
    }
  }

  void _deleteController<T>() {
    if (Get.isRegistered<T>()) {
      Get.delete<T>(force: true);
    }
  }
}
