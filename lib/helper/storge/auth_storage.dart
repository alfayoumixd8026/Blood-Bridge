import 'package:shared_preferences/shared_preferences.dart';

class AuthStorage {
  AuthStorage({SharedPreferences? preferences}) : _preferences = preferences;

  SharedPreferences? _preferences;

  static const _emailKey = 'auth_email';
  static const _passwordKey = 'auth_password';
  static const _rememberMeKey = 'auth_remember_me';

  Future<SharedPreferences> get _prefs async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  Future<void> saveCredentials({
    required String email,
    required String password,
  }) async {
    final prefs = await _prefs;
    await prefs.setString(_emailKey, email.trim());
    await prefs.setString(_passwordKey, password);
    await prefs.setBool(_rememberMeKey, true);
  }

  Future<void> clearCredentials() async {
    final prefs = await _prefs;
    await prefs.remove(_emailKey);
    await prefs.remove(_passwordKey);
    await prefs.setBool(_rememberMeKey, false);
  }

  Future<({
    String? email,
    String? password,
    bool rememberMe,
  })> loadCredentials() async {
    final prefs = await _prefs;
    return (
      email: prefs.getString(_emailKey),
      password: prefs.getString(_passwordKey),
      rememberMe: prefs.getBool(_rememberMeKey) ?? false,
    );
  }
}
