import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../helper/blood_compatibility.dart';
import '../../helper/connectivity/connectivity_guard.dart';
import '../../helper/firestore/current_user_loader.dart';
import '../../helper/request/request_expiry.dart';
import '../request/model/blood_request_model.dart';

class HomeRepo {
  HomeRepo({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const _requestsCollection = 'blood_requests';

  Future<CurrentUserLoad> getCurrentUser() {
    return loadCurrentUserDocument(
      auth: _auth,
      firestore: _firestore,
    );
  }

  Future<List<BloodRequestModel>> getRequestsForDonor(
    String donorBloodType, {
    String? excludeRequesterId,
  }) async {
    await ConnectivityGuard.ensureInternet();

    try {
      final snapshot = await _firestore
          .collection(_requestsCollection)
          .where('status', isEqualTo: 'active')
          .get(const GetOptions(source: Source.server));

      return _filterDonorRequests(
        snapshot.docs,
        donorBloodType: donorBloodType,
        excludeRequesterId: excludeRequesterId,
      );
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Stream<List<BloodRequestModel>> watchRequestsForDonor(
    String donorBloodType, {
    String? excludeRequesterId,
  }) {
    return _firestore
        .collection(_requestsCollection)
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map(
          (snapshot) => _filterDonorRequests(
            snapshot.docs,
            donorBloodType: donorBloodType,
            excludeRequesterId: excludeRequesterId,
          ),
        );
  }

  List<BloodRequestModel> _filterDonorRequests(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs, {
    required String donorBloodType,
    String? excludeRequesterId,
  }) {
    return docs
        .map(
          (doc) => BloodRequestModel.fromFirestore(
            id: doc.id,
            data: doc.data(),
          ),
        )
        .where(
          (request) =>
              RequestExpiry.isVisibleToDonors(request) &&
              request.requesterId != excludeRequesterId &&
              BloodCompatibility.canDonate(
                donorBloodType: donorBloodType,
                neededBloodType: request.bloodType,
              ),
        )
        .toList();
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
