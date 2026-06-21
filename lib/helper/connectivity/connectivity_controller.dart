import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

class ConnectivityController extends GetxController {
  static const Duration internetCheckTimeout = Duration(seconds: 5);

  final hasConnection = true.obs;
  final isChecking = false.obs;

  Future<bool> checkInternet() async {
    isChecking.value = true;

    try {
      final results = await Connectivity().checkConnectivity();
      if (results.every((result) => result == ConnectivityResult.none)) {
        hasConnection.value = false;
        return false;
      }

      try {
        final lookup = await InternetAddress.lookup('google.com').timeout(
          internetCheckTimeout,
        );
        final connected =
            lookup.isNotEmpty && lookup.first.rawAddress.isNotEmpty;
        hasConnection.value = connected;
        return connected;
      } on SocketException {
        hasConnection.value = false;
        return false;
      } on TimeoutException {
        hasConnection.value = false;
        return false;
      }
    } finally {
      isChecking.value = false;
    }
  }
}
