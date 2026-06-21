import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../helper/connectivity/connectivity_guard.dart';
import '../../helper/firestore/current_user_loader.dart';
import '../auth/model/user_model.dart';
import '../../helper/location/request_location_model.dart';
import 'model/blood_request_model.dart';

class RequestRepo {
  RequestRepo({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const _requestsCollection = 'blood_requests';

  Future<UserModel?> getCurrentUser() async {
    final result = await loadCurrentUserDocument(
      auth: _auth,
      firestore: _firestore,
    );
    return result.user;
  }

  Future<BloodRequestModel?> getBloodRequestById(String requestId) async {
    await ConnectivityGuard.ensureInternet();

    try {
      final doc = await _firestore
          .collection(_requestsCollection)
          .doc(requestId)
          .get(const GetOptions(source: Source.server));

      if (!doc.exists) return null;

      return BloodRequestModel.fromFirestore(
        id: doc.id,
        data: doc.data() ?? {},
      );
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Future<void> createBloodRequest({
    required String requesterId,
    required String bloodType,
    required String hospitalName,
    required String urgency,
    required String patientName,
    required String patientRelation,
    required RequestLocationModel location,
    required String detailedAddress,
    required String phoneNumber,
    required String additionalNotes,
    required bool isCritical,
  }) async {
    await ConnectivityGuard.ensureInternet();

    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw 'request_user_not_logged_in';
    }
    if (requesterId != currentUser.uid) {
      throw 'request_save_permission_denied';
    }

    try {
      final docRef = await _firestore.collection(_requestsCollection).add(
            BloodRequestModel(
              id: '',
              bloodType: bloodType,
              hospitalName: hospitalName,
              distanceKm: 0,
              urgency: urgency,
              requesterId: requesterId,
              patientName: patientName,
              patientRelation: patientRelation,
              latitude: location.latitude,
              longitude: location.longitude,
              locationAddress: location.address,
              detailedAddress: detailedAddress,
              phoneNumber: phoneNumber,
              additionalNotes: additionalNotes,
              isCritical: isCritical,
            ).toFirestore(),
          );

      if (kDebugMode) {
        debugPrint('Blood request saved: ${docRef.id}');
      }
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('Blood request save failed: ${e.code} ${e.message}');
      }
      throw _mapFirestoreError(e);
    }
  }

  Future<void> updateBloodRequest({
    required String requestId,
    required String requesterId,
    required String bloodType,
    required String hospitalName,
    required String urgency,
    required String patientName,
    required String patientRelation,
    required RequestLocationModel location,
    required String detailedAddress,
    required String phoneNumber,
    required String additionalNotes,
    required bool isCritical,
  }) async {
    await ConnectivityGuard.ensureInternet();

    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw 'request_user_not_logged_in';
    }
    if (requesterId != currentUser.uid) {
      throw 'request_save_permission_denied';
    }

    try {
      await _firestore.collection(_requestsCollection).doc(requestId).update(
            BloodRequestModel(
              id: requestId,
              bloodType: bloodType,
              hospitalName: hospitalName,
              distanceKm: 0,
              urgency: urgency,
              requesterId: requesterId,
              patientName: patientName,
              patientRelation: patientRelation,
              latitude: location.latitude,
              longitude: location.longitude,
              locationAddress: location.address,
              detailedAddress: detailedAddress,
              phoneNumber: phoneNumber,
              additionalNotes: additionalNotes,
              isCritical: isCritical,
            ).toFirestoreUpdate(),
          );
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  String _mapFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'auth_error_firestore_permission';
      case 'unavailable':
      case 'not-found':
        return 'auth_error_firestore_unavailable';
      default:
        return 'auth_error_firestore';
    }
  }
}
