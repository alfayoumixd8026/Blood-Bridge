
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';

import 'Screen/splash_screen/splash_screen.dart';
import 'helper/lang/dictionary_map.dart';
import 'helper/lang/locale_controller.dart';

class BloodBridge extends StatelessWidget {
  const BloodBridge({super.key, required this.initialLocale});

  final String initialLocale;

  @override
  Widget build(BuildContext context) {
    final localeController = Get.put(
      LocaleController(initialLocale: initialLocale),
    );
    DictionaryMap.initialize();

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      locale: localeController.locale.value,
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
      ],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        ...PhoneFieldLocalization.delegates,
      ],
      theme: localeController.theme,
      home: const SplashScreen(),
    );
  }
}
