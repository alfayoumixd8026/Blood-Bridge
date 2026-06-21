import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

class DonationApprovalEvent {
  const DonationApprovalEvent({
    required this.requestId,
    required this.donorId,
    required this.donorName,
    required this.donorBloodType,
    required this.bloodType,
    required this.hospitalName,
  });

  final String requestId;
  final String donorId;
  final String donorName;
  final String donorBloodType;
  final String bloodType;
  final String hospitalName;
}

class DonationApprovalListener {
  DonationApprovalListener({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const _requestsCollection = 'blood_requests';
  static const _donationsSubcollection = 'donations';

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _requestsSub;
  final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
      _donationSubs = {};
  final Set<String> _knownApprovals = {};
  final Set<String> _baselinedRequests = {};
  bool _baselineReady = false;
  String? _requesterId;

  void start({
    required String requesterId,
    required void Function(DonationApprovalEvent event) onNewApproval,
    void Function(Object error)? onError,
  }) {
    if (_requesterId == requesterId && _requestsSub != null) return;

    stop();
    _requesterId = requesterId;

    _requestsSub = _firestore
        .collection(_requestsCollection)
        .where('requesterId', isEqualTo: requesterId)
        .snapshots()
        .listen(
      (requestsSnapshot) {
        final activeRequestIds =
            requestsSnapshot.docs.map((doc) => doc.id).toSet();

        final staleRequestIds = _donationSubs.keys
            .where((requestId) => !activeRequestIds.contains(requestId))
            .toList();
        for (final requestId in staleRequestIds) {
          _donationSubs.remove(requestId)?.cancel();
          _baselinedRequests.remove(requestId);
        }

        if (activeRequestIds.isEmpty) {
          _baselineReady = true;
          return;
        }

        for (final requestDoc in requestsSnapshot.docs) {
          final requestId = requestDoc.id;
          if (_donationSubs.containsKey(requestId)) continue;

          final requestData = requestDoc.data();
          _donationSubs[requestId] = _firestore
              .collection(_requestsCollection)
              .doc(requestId)
              .collection(_donationsSubcollection)
              .snapshots()
              .listen(
            (donationsSnapshot) {
              _handleDonationSnapshot(
                requestId: requestId,
                requestData: requestData,
                donationsSnapshot: donationsSnapshot,
                totalRequests: activeRequestIds.length,
                onNewApproval: onNewApproval,
              );
            },
            onError: onError,
          );
        }
      },
      onError: onError,
    );
  }

  void _handleDonationSnapshot({
    required String requestId,
    required Map<String, dynamic> requestData,
    required QuerySnapshot<Map<String, dynamic>> donationsSnapshot,
    required int totalRequests,
    required void Function(DonationApprovalEvent event) onNewApproval,
  }) {
    final isFirstSnapshotForRequest = !_baselinedRequests.contains(requestId);

    for (final donationDoc in donationsSnapshot.docs) {
      final data = donationDoc.data();
      if (data['status'] != 'approved') continue;

      final approvalKey = '$requestId:${donationDoc.id}';
      if (_knownApprovals.contains(approvalKey)) continue;

      _knownApprovals.add(approvalKey);

      if (!_baselineReady || isFirstSnapshotForRequest) {
        continue;
      }

      onNewApproval(
        DonationApprovalEvent(
          requestId: requestId,
          donorId: donationDoc.id,
          donorName: data['donorName'] as String? ?? '',
          donorBloodType: data['donorBloodType'] as String? ?? '',
          bloodType: requestData['bloodType'] as String? ?? '',
          hospitalName: requestData['hospitalName'] as String? ?? '',
        ),
      );
    }

    if (isFirstSnapshotForRequest) {
      _baselinedRequests.add(requestId);
      if (_baselinedRequests.length >= totalRequests) {
        _baselineReady = true;
      }
    }
  }

  void stop() {
    _requestsSub?.cancel();
    _requestsSub = null;

    for (final sub in _donationSubs.values) {
      sub.cancel();
    }
    _donationSubs.clear();

    _knownApprovals.clear();
    _baselinedRequests.clear();
    _baselineReady = false;
    _requesterId = null;
  }
}
