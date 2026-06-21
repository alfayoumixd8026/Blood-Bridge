import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../Screen/auth/model/user_model.dart';
import 'notification_payload.dart';
import 'notification_types.dart';

class NotificationRepo {
  NotificationRepo({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const _notificationsCollection = 'user_notifications';
  static const _usersCollection = 'users';

  Future<void> saveFcmToken(String userId, String token) async {
    if (token.isEmpty) return;

    try {
      await _firestore.collection(_usersCollection).doc(userId).set(
        {'fcmToken': token, 'fcmTokenUpdatedAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
    } on FirebaseException {
      // Token sync is best-effort.
    }
  }

  Future<void> removeFcmToken(String userId) async {
    if (userId.isEmpty) return;

    try {
      await _firestore.collection(_usersCollection).doc(userId).set(
        {
          'fcmToken': FieldValue.delete(),
          'fcmTokenUpdatedAt': FieldValue.delete(),
        },
        SetOptions(merge: true),
      );
    } on FirebaseException {
      // Token cleanup is best-effort.
    }
  }

  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> watchInbox(
    String userId,
  ) {
    return _firestore
        .collection(_notificationsCollection)
        .where('recipientId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final docs = snapshot.docs.toList();
          docs.sort((a, b) {
            final aTime = a.data()['createdAt'];
            final bTime = b.data()['createdAt'];
            if (aTime is Timestamp && bTime is Timestamp) {
              return bTime.compareTo(aTime);
            }
            return 0;
          });
          return docs.take(25).toList();
        });
  }

  Future<void> sendDonationApprovedNotification({
    required String requesterId,
    required String requestId,
    required UserModel donor,
    required String bloodType,
    required String hospitalName,
  }) async {
    final senderId = _auth.currentUser?.uid;
    if (senderId == null || senderId != donor.uid) return;

    final payload = NotificationPayload(
      type: NotificationTypes.donationApproved,
      requestId: requestId,
      donorId: donor.uid,
      donorName: donor.fullName,
      donorBloodType: donor.bloodType,
      bloodType: bloodType,
      hospitalName: hospitalName,
    );

    await _firestore.collection(_notificationsCollection).add({
      'recipientId': requesterId,
      'senderId': senderId,
      'type': NotificationTypes.donationApproved,
      'payload': payload.toMap(),
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore
          .collection(_notificationsCollection)
          .doc(notificationId)
          .update({'read': true});
    } on FirebaseException {
      // Ignore read sync failures.
    }
  }
}
