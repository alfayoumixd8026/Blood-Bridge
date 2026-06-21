import 'package:shared_preferences/shared_preferences.dart';

import '../../constant/app_key.dart';

class ProfileImageStorage {
  ProfileImageStorage({SharedPreferences? preferences})
      : _preferences = preferences;

  SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  Future<String?> readImageUrl(String userId) async {
    if (userId.isEmpty) return null;

    final prefs = await _prefs;
    final cachedUserId = prefs.getString(AppKey.profileImageUserIdKey);
    if (cachedUserId != userId) return null;

    final url = prefs.getString(AppKey.profileImageUrlKey)?.trim();
    if (url == null || url.isEmpty) return null;
    return url;
  }

  Future<void> saveImageUrl({
    required String userId,
    required String imageUrl,
  }) async {
    if (userId.isEmpty) return;

    final normalizedUrl = imageUrl.trim();
    if (normalizedUrl.isEmpty) return;

    final prefs = await _prefs;
    await prefs.setString(AppKey.profileImageUserIdKey, userId);
    await prefs.setString(AppKey.profileImageUrlKey, normalizedUrl);
  }

  Future<void> clear() async {
    final prefs = await _prefs;
    await prefs.remove(AppKey.profileImageUserIdKey);
    await prefs.remove(AppKey.profileImageUrlKey);
  }
}
