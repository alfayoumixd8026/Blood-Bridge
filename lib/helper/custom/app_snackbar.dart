import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../lang/dictionary_map.dart';

class AppSnackbar {
  AppSnackbar._();

  static const Duration _duration = Duration(seconds: 3);

  static void success({
    required String title,
    required String message,
  }) {
    _show(
      title: title,
      message: message,
      backgroundColor: const Color(0xFF2E7D32),
      icon: Icons.check_circle_outline,
    );
  }

  static void error({
    required String title,
    required String message,
  }) {
    _show(
      title: title,
      message: message,
      backgroundColor: const Color(0xFFC62828),
      icon: Icons.error_outline,
    );
  }

  static void successKey({
    required String titleKey,
    required String messageKey,
  }) {
    success(title: titleKey.lang, message: messageKey.lang);
  }

  static void errorKey({
    required String titleKey,
    required String messageKey,
  }) {
    error(title: titleKey.lang, message: messageKey.lang);
  }

  static void _show({
    required String title,
    required String message,
    required Color backgroundColor,
    required IconData icon,
  }) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
      icon: Icon(icon, color: Colors.white),
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      borderRadius: 12,
      duration: _duration,
      isDismissible: true,
      dismissDirection: DismissDirection.up,
    );
  }
}
