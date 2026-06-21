import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../auth/model/user_model.dart';
import '../../constant/app_key.dart';
import '../../helper/connectivity/connectivity_guard.dart';
import '../../helper/firestore/current_user_loader.dart';

class ProfileRepo {
  ProfileRepo({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const _usersCollection = 'users';

  Future<UserModel?> getCurrentUser() async {
    final result = await loadCurrentUserDocument(
      auth: _auth,
      firestore: _firestore,
    );
    return result.user;
  }

  Future<bool> getAvailability(String userId) async {
    await ConnectivityGuard.ensureInternet();

    try {
      final doc = await _firestore.collection(_usersCollection).doc(userId).get();
      return doc.data()?['availableToDonate'] as bool? ?? true;
    } on FirebaseException {
      return true;
    }
  }

  Future<void> setAvailability(String userId, bool value) async {
    await ConnectivityGuard.ensureInternet();

    await _firestore.collection(_usersCollection).doc(userId).set(
      {'availableToDonate': value},
      SetOptions(merge: true),
    );
  }

  Future<void> updateProfile({
    required String userId,
    required String fullName,
    required String phoneNumber,
    required String bloodType,
    required String city,
    String? profileImageUrl,
  }) async {
    await ConnectivityGuard.ensureInternet();

    final payload = <String, dynamic>{
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'bloodType': bloodType,
      'city': city,
    };

    final imageUrl = profileImageUrl?.trim();
    if (imageUrl != null && imageUrl.isNotEmpty) {
      payload[AppKey.profileImageUrlField] = imageUrl;
    }

    await _firestore.collection(_usersCollection).doc(userId).set(
      payload,
      SetOptions(merge: true),
    );
  }

  Future<void> ensureProfileImageField(String userId) async {
    await ConnectivityGuard.ensureInternet();

    final doc = await _firestore.collection(_usersCollection).doc(userId).get();
    if (!doc.exists || doc.data() == null) return;
    if (doc.data()!.containsKey(AppKey.profileImageUrlField)) return;

    await _firestore.collection(_usersCollection).doc(userId).set(
      {AppKey.profileImageUrlField: ''},
      SetOptions(merge: true),
    );
  }

  Future<void> updateProfileImageUrl({
    required String userId,
    required String imageUrl,
  }) async {
    await ConnectivityGuard.ensureInternet();

    await _firestore.collection(_usersCollection).doc(userId).set(
      {AppKey.profileImageUrlField: imageUrl.trim()},
      SetOptions(merge: true),
    );
  }
}
