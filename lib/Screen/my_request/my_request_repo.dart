import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../helper/connectivity/connectivity_guard.dart';
import '../../helper/firestore/current_user_loader.dart';
import '../../helper/request/request_expiry.dart';
import '../auth/model/user_model.dart';
import '../request/model/blood_request_model.dart';
import 'model/donation_approval_model.dart';

class MyRequestsPage {
  const MyRequestsPage({
    required this.requests,
    required this.hasMore,
    this.lastDocument,
  });

  final List<BloodRequestModel> requests;
  final bool hasMore;
  final DocumentSnapshot<Map<String, dynamic>>? lastDocument;
}

class MyRequestRepo {
  MyRequestRepo({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const _requestsCollection = 'blood_requests';
  static const _donationsSubcollection = 'donations';
  static const pageSize = 10;

  Future<UserModel?> getCurrentUser() async {
    final result = await loadCurrentUserDocument(
      auth: _auth,
      firestore: _firestore,
    );
    return result.user;
  }

  Query<Map<String, dynamic>> _activeRequestsQuery(String requesterId) {
    return _firestore
        .collection(_requestsCollection)
        .where('requesterId', isEqualTo: requesterId)
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true);
  }

  Future<List<BloodRequestModel>> getMyRequests(String requesterId) async {
    await ConnectivityGuard.ensureInternet();

    try {
      final snapshot = await _activeRequestsQuery(requesterId).get(
        const GetOptions(source: Source.server),
      );

      return _mapRequestDocs(snapshot.docs);
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Future<MyRequestsPage> getMyRequestsPage(
    String requesterId, {
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
  }) async {
    await ConnectivityGuard.ensureInternet();

    try {
      var query = _activeRequestsQuery(requesterId).limit(pageSize + 1);
      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.get(const GetOptions(source: Source.server));
      final docs = snapshot.docs;
      final hasMore = docs.length > pageSize;
      final pageDocs = hasMore ? docs.sublist(0, pageSize) : docs;

      return MyRequestsPage(
        requests: _mapRequestDocs(pageDocs),
        hasMore: hasMore,
        lastDocument: pageDocs.isEmpty ? null : pageDocs.last,
      );
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Future<void> cleanupOutdatedRequestsForUser(String requesterId) async {
    await ConnectivityGuard.ensureInternet();

    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid != requesterId) {
      throw 'request_save_permission_denied';
    }

    try {
      final activeSnapshot = await _firestore
          .collection(_requestsCollection)
          .where('requesterId', isEqualTo: requesterId)
          .where('status', isEqualTo: 'active')
          .get(const GetOptions(source: Source.server));

      for (final doc in activeSnapshot.docs) {
        final request = BloodRequestModel.fromFirestore(
          id: doc.id,
          data: doc.data(),
        );
        if (!RequestExpiry.isDueForCleanup(request)) continue;
        try {
          await deleteRequestTree(doc.id);
        } catch (_) {
          // Best-effort cleanup; loading the user's requests must continue.
        }
      }

      final expiredSnapshot = await _firestore
          .collection(_requestsCollection)
          .where('requesterId', isEqualTo: requesterId)
          .where('status', isEqualTo: 'expired')
          .get(const GetOptions(source: Source.server));

      for (final doc in expiredSnapshot.docs) {
        try {
          await deleteRequestTree(doc.id);
        } catch (_) {
          // Best-effort cleanup; loading the user's requests must continue.
        }
      }
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Future<void> deleteRequestTree(String requestId) async {
    await ConnectivityGuard.ensureInternet();

    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw 'request_user_not_logged_in';
    }

    try {
      final requestRef =
          _firestore.collection(_requestsCollection).doc(requestId);
      final requestDoc = await requestRef.get(
        const GetOptions(source: Source.server),
      );

      if (!requestDoc.exists) return;

      final requesterId = requestDoc.data()?['requesterId'] as String?;
      if (requesterId != currentUser.uid) {
        throw 'request_save_permission_denied';
      }

      await _deleteDonationsIfAllowed(requestRef);
      await requestRef.delete();
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Future<void> _deleteDonationsIfAllowed(
    DocumentReference<Map<String, dynamic>> requestRef,
  ) async {
    try {
      final donationsSnapshot = await requestRef
          .collection(_donationsSubcollection)
          .get(const GetOptions(source: Source.server));

      if (donationsSnapshot.docs.isEmpty) return;

      final batch = _firestore.batch();
      for (final doc in donationsSnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return;
      rethrow;
    }
  }

  Stream<List<BloodRequestModel>> watchMyRequests(String requesterId) {
    return _activeRequestsQuery(requesterId)
        .limit(pageSize)
        .snapshots()
        .map((snapshot) => _mapRequestDocs(snapshot.docs));
  }

  Future<void> deleteBloodRequest(String requestId) async {
    await ConnectivityGuard.ensureInternet();

    try {
      await deleteRequestTree(requestId);
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Future<void> updateBloodRequest(BloodRequestModel request) async {
    await ConnectivityGuard.ensureInternet();

    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw 'request_user_not_logged_in';
    }
    if (request.requesterId != currentUser.uid) {
      throw 'request_save_permission_denied';
    }

    try {
      await _firestore
          .collection(_requestsCollection)
          .doc(request.id)
          .update(request.toFirestoreUpdate());
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Future<BloodRequestModel?> getRequestById(String requestId) async {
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

  Stream<List<DonationApprovalModel>> watchApprovedDonations(String requestId) {
    return _firestore
        .collection(_requestsCollection)
        .doc(requestId)
        .collection(_donationsSubcollection)
        .where('status', isEqualTo: 'approved')
        .snapshots()
        .map((snapshot) {
          final donations = snapshot.docs
              .map(
                (doc) => DonationApprovalModel.fromFirestore(
                  id: doc.id,
                  requestId: requestId,
                  data: doc.data(),
                ),
              )
              .toList();

          donations.sort(
            (a, b) => (b.approvedAt ?? DateTime.fromMillisecondsSinceEpoch(0))
                .compareTo(a.approvedAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
          );

          return donations;
        });
  }

  List<BloodRequestModel> _mapRequestDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    return docs
        .map(
          (doc) => BloodRequestModel.fromFirestore(
            id: doc.id,
            data: doc.data(),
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
