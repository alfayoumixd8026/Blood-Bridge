import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'blood_bridge.dart';
import 'helper/notification/messaging_background.dart';
import 'helper/storge/locale_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  final savedLocale = await LocaleStorage().readLanguageCode();

  runApp(BloodBridge(initialLocale: savedLocale));
}
