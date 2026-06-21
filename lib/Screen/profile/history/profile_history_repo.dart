import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../helper/connectivity/connectivity_guard.dart';
import '../../../helper/firestore/current_user_loader.dart';
import '../../auth/model/user_model.dart';
import '../../request/model/blood_request_model.dart';
import 'model/donor_history_item.dart';
import 'model/requester_history_item.dart';

class ProfileHistoryRepo {
  ProfileHistoryRepo({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const _requestsCollection = 'blood_requests';
  static const _donationsSubcollection = 'donations';

  Future<UserModel?> getCurrentUser() async {
    final result = await loadCurrentUserDocument(
      auth: _auth,
      firestore: _firestore,
    );
    return result.user;
  }

  Future<List<DonorHistoryItem>> getDonorHistory(String donorId) async {
    await ConnectivityGuard.ensureInternet();

    try {
      final snapshot = await _firestore
          .collectionGroup(_donationsSubcollection)
          .where('donorId', isEqualTo: donorId)
          .where('status', isEqualTo: 'approved')
          .get();

      final items = <DonorHistoryItem>[];
      final requestCache = <String, BloodRequestModel?>{};

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final requestId = doc.reference.parent.parent?.id ?? '';
        if (requestId.isEmpty) continue;

        final request = await _loadRequest(requestId, requestCache);
        final approvedAtValue = data['approvedAt'];

        items.add(
          DonorHistoryItem(
            requestId: requestId,
            hospitalName: request?.hospitalName ?? '',
            bloodType: request?.bloodType ??
                data['donorBloodType'] as String? ??
                '',
            approvedAt: approvedAtValue is Timestamp
                ? approvedAtValue.toDate()
                : null,
          ),
        );
      }

      items.sort((a, b) {
        final aTime = a.approvedAt;
        final bTime = b.approvedAt;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });

      return items;
    } on FirebaseException {
      return const [];
    }
  }

  Future<List<RequesterHistoryItem>> getRequesterHistory(
    String requesterId,
  ) async {
    await ConnectivityGuard.ensureInternet();

    try {
      final snapshot = await _firestore
          .collection(_requestsCollection)
          .where('requesterId', isEqualTo: requesterId)
          .get(const GetOptions(source: Source.server));

      final items = await Future.wait(
        snapshot.docs.map((doc) async {
          final request = BloodRequestModel.fromFirestore(
            id: doc.id,
            data: doc.data(),
          );
          final approvedDonorsCount = await _countApprovedDonors(doc.id);

          return RequesterHistoryItem(
            request: request,
            approvedDonorsCount: approvedDonorsCount,
          );
        }),
      );

      items.sort((a, b) {
        final aTime = a.request.createdAt;
        final bTime = b.request.createdAt;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });

      return items;
    } on FirebaseException {
      return const [];
    }
  }

  Future<BloodRequestModel?> _loadRequest(
    String requestId,
    Map<String, BloodRequestModel?> cache,
  ) async {
    if (cache.containsKey(requestId)) return cache[requestId];

    try {
      final doc =
          await _firestore.collection(_requestsCollection).doc(requestId).get();
      if (!doc.exists || doc.data() == null) {
        cache[requestId] = null;
        return null;
      }

      final request = BloodRequestModel.fromFirestore(
        id: doc.id,
        data: doc.data()!,
      );
      cache[requestId] = request;
      return request;
    } on FirebaseException {
      cache[requestId] = null;
      return null;
    }
  }

  Future<int> _countApprovedDonors(String requestId) async {
    try {
      final snapshot = await _firestore
          .collection(_requestsCollection)
          .doc(requestId)
          .collection(_donationsSubcollection)
          .where('status', isEqualTo: 'approved')
          .get();

      return snapshot.docs.length;
    } on FirebaseException {
      return 0;
    }
  }
}
