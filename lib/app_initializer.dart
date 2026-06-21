import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'firebase_options.dart';
import 'helper/connectivity/connectivity_guard.dart';
import 'helper/notification/notification_service.dart';

class AppInitializerException implements Exception {
  AppInitializerException(this.message);

  final String message;
}

class AppInitializer {
  static const Duration _firebaseInitTimeout = Duration(seconds: 10);

  static Future<void> initialize() async {
    final connected = await ConnectivityGuard.hasInternet();

    if (!connected) {
      throw AppInitializerException('No internet connection');
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        ).timeout(_firebaseInitTimeout);
      }

      await NotificationService.instance.initialize();
    } on TimeoutException {
      throw AppInitializerException('No internet connection');
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Firebase initialization failed: $error');
      }
    }
  }
}
