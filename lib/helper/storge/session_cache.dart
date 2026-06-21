import '../notification/notification_service.dart';
import 'auth_storage.dart';
import 'profile_image_storage.dart';

class SessionCache {
  SessionCache({
    AuthStorage? authStorage,
    ProfileImageStorage? profileImageStorage,
  })  : _authStorage = authStorage ?? AuthStorage(),
        _profileImageStorage = profileImageStorage ?? ProfileImageStorage();

  final AuthStorage _authStorage;
  final ProfileImageStorage _profileImageStorage;

  Future<void> clearOnLogout({String? userId}) async {
    await _authStorage.clearCredentials();
    await _profileImageStorage.clear();
    await NotificationService.instance.clearOnLogout(userId: userId);
  }
}
