import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_lang.dart';
import 'dictionary_map.dart';
import '../navigation/app_navigation.dart';
import '../storge/locale_storage.dart';

class LocaleController extends GetxController {
  LocaleController({required String initialLocale})
      : _initialLocale = initialLocale;

  final String _initialLocale;
  final LocaleStorage _storage = LocaleStorage();

  final Rx<Locale> locale = const Locale('en').obs;

  @override
  void onInit() {
    super.onInit();
    _applyLocale(_initialLocale);
  }

  Future<void> setLocale(String languageCode) async {
    if (locale.value.languageCode == languageCode) return;

    await _storage.saveLanguageCode(languageCode);
    _applyLocale(languageCode);
    Get.updateLocale(Locale(languageCode));
  }

  Future<void> setLocaleAndRestart(String languageCode) async {
    if (locale.value.languageCode == languageCode) return;

    await _storage.saveLanguageCode(languageCode);
    _applyLocale(languageCode);
    Get.updateLocale(Locale(languageCode));
    AppNavigation.restartFromSplash();
  }

  void toggleLocale() {
    unawaited(
      setLocale(locale.value.languageCode == 'en' ? 'ar' : 'en'),
    );
  }

  bool get isArabic => locale.value.languageCode == 'ar';

  ThemeData get theme => ThemeData(
        fontFamily: 'Tajawal',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFAD2754)),
      );

  void _applyLocale(String languageCode) {
    final normalized = languageCode == 'ar' ? 'ar' : 'en';
    langCode = normalized;
    locale.value = Locale(normalized);
    DictionaryMap.updateDictionary(normalized);
  }
}
