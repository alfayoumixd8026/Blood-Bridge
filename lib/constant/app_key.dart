class AppKey {
  AppKey._();

  // Cloudinary
  static const String cloudName = 'donrmp3ub';
  static const String uploadPreset = 'upload_image_blood_bridge';
  static const String profileFolder = 'profile picture';
  static const String apiKey = '423172924318217';
  static const String apiSecret = 'hLIT2UKhcM0kNqoz51B2J7dIAkM';

  // SharedPreferences — profile image URL cache
  static const String profileImageUrlKey = 'user_profile_image_url';
  static const String profileImageUserIdKey = 'user_profile_image_uid';

  // Firestore user field
  static const String profileImageUrlField = 'profileImageUrl';
}
