import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../Screen/auth/model/user_model.dart';
import '../connectivity/connectivity_guard.dart';

class CurrentUserLoad {
  const CurrentUserLoad({this.user, this.errorKey});

  final UserModel? user;
  final String? errorKey;
}

Future<CurrentUserLoad> loadCurrentUserDocument({
  FirebaseAuth? auth,
  FirebaseFirestore? firestore,
}) async {
  final firebaseAuth = auth ?? FirebaseAuth.instance;
  final db = firestore ?? FirebaseFirestore.instance;
  final uid = firebaseAuth.currentUser?.uid;
  if (uid == null) return const CurrentUserLoad();

  await ConnectivityGuard.ensureInternet();

  UserModel fallbackUser() {
    final authUser = firebaseAuth.currentUser;
    return UserModel(
      uid: uid,
      fullName: authUser?.displayName ?? '',
      email: authUser?.email ?? '',
      phoneNumber: '',
      bloodType: '',
      city: '',
    );
  }

  try {
    final doc = await db.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) {
      return CurrentUserLoad(user: fallbackUser());
    }

    return CurrentUserLoad(
      user: UserModel.fromFirestore(uid: uid, data: doc.data()!),
    );
  } on FirebaseException catch (e) {
    return CurrentUserLoad(
      user: fallbackUser(),
      errorKey: _mapFirestoreError(e),
    );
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
