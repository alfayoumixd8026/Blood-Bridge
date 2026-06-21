import 'package:get/get.dart';

import 'app_lang.dart';
import 'lang_ar.dart';
import 'lang_en.dart';

class DictionaryMap {
  static Map<dynamic, dynamic> dictionaryMapLocal = {};
  static Map<dynamic, dynamic> dictionaryMap = {};

  static void updateDictionary(String languageCode) {
    dictionaryMapLocal = languageCode == 'en' ? langEN : langAR;
    dictionaryMap = languageCode == 'en' ? langEN : langAR;
    Lang.clearCache(); // Clears cached lowercase maps
  }

  static void initialize() {
    String languageCode = Get.locale?.languageCode ?? langCode;
    updateDictionary(languageCode);
  }
}

extension Lang on String {
  static Map<dynamic, dynamic> dictionaryMapLocalLowerCase = {};
  static Map<dynamic, dynamic> dictionaryMapLowerCase = {};

  static void clearCache() {
    dictionaryMapLocalLowerCase.clear();
    dictionaryMapLowerCase.clear();
  }

  String get lang {
    if (dictionaryMapLocalLowerCase.isEmpty) {
      dictionaryMapLocalLowerCase = DictionaryMap.dictionaryMapLocal
          .map((key, value) => MapEntry(key.toLowerCase(), value));
    }
    if (dictionaryMapLowerCase.isEmpty) {
      dictionaryMapLowerCase = DictionaryMap.dictionaryMap
          .map((key, value) => MapEntry(key.toLowerCase(), value));
    }

    return dictionaryMapLowerCase[toLowerCase()] ??
        dictionaryMapLocalLowerCase[toLowerCase()] ??
        this;
  }
}
