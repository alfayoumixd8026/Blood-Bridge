import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

import '../../Screen/auth/auth_controller.dart';
import '../../Screen/home/home_controller.dart';
import '../../Screen/my_request/my_request_controller.dart';
import '../../Screen/profile/history/donation_history_controller.dart';
import '../../Screen/profile/history/request_history_controller.dart';
import '../../Screen/profile/profile_controller.dart';
import '../../Screen/profile/profile_settings_controller.dart';
import '../../Screen/request/request_controller.dart';
import '../../Screen/splash_screen/splash_controller.dart';
import '../../Screen/splash_screen/splash_screen.dart';
import '../global_utilities.dart';

class AppNavigation {
  AppNavigation._();

  static void restartFromSplash() {
    _deleteIfRegistered<HomeController>();
    _deleteIfRegistered<ProfileController>();
    _deleteIfRegistered<ProfileSettingsController>();
    _deleteIfRegistered<MyRequestController>();
    _deleteIfRegistered<RequestController>();
    _deleteIfRegistered<RequestHistoryController>();
    _deleteIfRegistered<DonationHistoryController>();
    _deleteIfRegistered<AuthController>();
    _deleteIfRegistered<SplashController>();

    SchedulerBinding.instance.scheduleFrameCallback((_) async {
      await GlobalUtilities().closeAllDialogs();
      Get.offAll(
        () => const SplashScreen(),
        transition: Transition.noTransition,
        duration: Duration.zero,
      );
    });
  }

  static void _deleteIfRegistered<T>() {
    if (Get.isRegistered<T>()) {
      Get.delete<T>(force: true);
    }
  }
}
