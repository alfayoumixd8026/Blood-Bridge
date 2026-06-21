import 'package:get/get.dart';

import '../../constant/app_constants.dart';
import '../../network/app_exception.dart';
import 'connectivity_controller.dart';

class ConnectivityGuard {
  ConnectivityGuard._();

  static ConnectivityController get _controller {
    if (!Get.isRegistered<ConnectivityController>()) {
      Get.put(ConnectivityController(), permanent: true);
    }
    return Get.find<ConnectivityController>();
  }

  static Future<bool> hasInternet() => _controller.checkInternet();

  static Future<void> ensureInternet() async {
    if (await hasInternet()) return;

    throw AppException(
      'auth_error_no_internet',
      'auth_error_no_internet',
      AppConstants.noInternetCode,
    );
  }
}
