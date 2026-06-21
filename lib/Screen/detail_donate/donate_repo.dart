import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../helper/connectivity/connectivity_guard.dart';
import '../../helper/donation/donation_cooldown.dart';
import '../auth/model/user_model.dart';

class DonateRepo {
  DonateRepo({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const _requestsCollection = 'blood_requests';
  static const _donationsSubcollection = 'donations';
  static const _usersCollection = 'users';

  Future<DonorEligibility> getDonorEligibility(String userId) async {
    await ConnectivityGuard.ensureInternet();

    try {
      final doc = await _firestore.collection(_usersCollection).doc(userId).get();
      final data = doc.data() ?? {};
      final available = data['availableToDonate'] as bool? ?? true;
      final lastValue = data['lastDonationAt'];
      final lastAt = lastValue is Timestamp ? lastValue.toDate() : null;

      return DonationCooldown.evaluate(
        availableToDonate: available,
        lastDonationAt: lastAt,
      );
    } on FirebaseException {
      return DonationCooldown.evaluate(availableToDonate: true);
    }
  }

  Future<bool> hasApprovedDonation({
    required String requestId,
    required String donorId,
  }) async {
    await ConnectivityGuard.ensureInternet();

    try {
      final doc = await _firestore
          .collection(_requestsCollection)
          .doc(requestId)
          .collection(_donationsSubcollection)
          .doc(donorId)
          .get();

      return doc.exists && doc.data()?['status'] == 'approved';
    } on FirebaseException {
      return false;
    }
  }

  Future<void> approveDonation({
    required String requestId,
    required UserModel donor,
    String? requesterId,
  }) async {
    await ConnectivityGuard.ensureInternet();

    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw 'request_user_not_logged_in';
    }
    if (currentUser.uid != donor.uid) {
      throw 'request_save_permission_denied';
    }

    final eligibility = await getDonorEligibility(donor.uid);
    if (!eligibility.canApproveDonation) {
      throw eligibility.isInCooldown
          ? 'donation_cooldown_active'
          : 'donation_unavailable';
    }

    final resolvedRequesterId =
        await _resolveRequesterId(requestId, requesterId);

    try {
      final batch = _firestore.batch();
      final donationRef = _firestore
          .collection(_requestsCollection)
          .doc(requestId)
          .collection(_donationsSubcollection)
          .doc(donor.uid);

      batch.set(donationRef, {
        'donorId': donor.uid,
        'donorName': donor.fullName,
        'donorPhone': donor.phoneNumber,
        'donorBloodType': donor.bloodType,
        'status': 'approved',
        'requestId': requestId,
        if (resolvedRequesterId.isNotEmpty)
          'requesterId': resolvedRequesterId,
        'approvedAt': FieldValue.serverTimestamp(),
      });

      batch.set(
        _firestore.collection(_usersCollection).doc(donor.uid),
        {
          'lastDonationAt': FieldValue.serverTimestamp(),
          'availableToDonate': false,
        },
        SetOptions(merge: true),
      );

      await batch.commit();
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Future<String> resolveRequesterId(String requestId) {
    return _resolveRequesterId(requestId, null);
  }

  Future<String> _resolveRequesterId(
    String requestId,
    String? requesterId,
  ) async {
    if (requesterId != null && requesterId.isNotEmpty) {
      return requesterId;
    }

    await ConnectivityGuard.ensureInternet();

    try {
      final doc = await _firestore
          .collection(_requestsCollection)
          .doc(requestId)
          .get();
      return doc.data()?['requesterId'] as String? ?? '';
    } on FirebaseException {
      return '';
    }
  }

  String _mapFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'donation_save_permission_denied';
      case 'unavailable':
      case 'not-found':
        return 'auth_error_firestore_unavailable';
      default:
        return 'auth_error_firestore';
    }
  }
}
