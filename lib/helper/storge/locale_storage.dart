import 'package:shared_preferences/shared_preferences.dart';

class LocaleStorage {
  LocaleStorage({SharedPreferences? preferences}) : _preferences = preferences;

  SharedPreferences? _preferences;

  static const _languageCodeKey = 'app_language_code';
  static const _defaultLanguageCode = 'en';

  Future<SharedPreferences> get _prefs async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  Future<String> readLanguageCode() async {
    final prefs = await _prefs;
    final saved = prefs.getString(_languageCodeKey);
    if (saved == 'ar' || saved == 'en') return saved!;
    return _defaultLanguageCode;
  }

  Future<void> saveLanguageCode(String languageCode) async {
    if (languageCode != 'ar' && languageCode != 'en') return;
    final prefs = await _prefs;
    await prefs.setString(_languageCodeKey, languageCode);
  }
}
