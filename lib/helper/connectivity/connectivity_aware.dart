import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constant/app_constants.dart';
import '../../network/app_exception.dart';
import '../custom/no_internet_widget.dart';
import '../global_utilities.dart';
import 'connectivity_guard.dart';

mixin ConnectivityAware on GetxController {
  Future<bool> ensureInternetConnection({VoidCallback? onRetry}) async {
    if (await ConnectivityGuard.hasInternet()) return true;
    showNoInternetDialog(onRetry: onRetry);
    return false;
  }

  void showNoInternetDialog({VoidCallback? onRetry}) {
    GlobalUtilities().scaleDialog(
      NoInternetWidget(onTap: onRetry),
      dismissible: false,
    );
  }

  bool isNoInternetError(Object error) {
    if (error is AppException && error.code == AppConstants.noInternetCode) {
      return true;
    }
    return error is String && error == 'auth_error_no_internet';
  }

  void handleConnectivityError(
    Object error, {
    VoidCallback? onRetry,
  }) {
    if (isNoInternetError(error)) {
      showNoInternetDialog(onRetry: onRetry);
    }
  }
}
