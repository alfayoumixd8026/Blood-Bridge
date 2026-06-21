import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../Screen/auth/model/forgot_password_model.dart';
import '../Screen/auth/model/login_model.dart';
import '../Screen/auth/model/signup_model.dart';
import '../Screen/auth/model/user_model.dart';
import 'api_result.dart';

class FirebaseAuthService {
  FirebaseAuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const _usersCollection = 'users';

  Future<ApiResult<UserModel>> signIn(LoginModel model) async {
    final request = model.copyWithTrimmed();

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: request.email,
        password: request.password,
      );
      final user = credential.user;
      if (user == null) {
        return ApiResult.failure('auth_error_generic');
      }

      final profile = await _getUserProfile(user.uid);
      return ApiResult.success(
        profile ??
            UserModel(
              uid: user.uid,
              fullName: user.displayName ?? '',
              email: user.email ?? request.email,
              phoneNumber: '',
              bloodType: '',
            ),
      );
    } on FirebaseAuthException catch (e) {
      return ApiResult.failure(_mapAuthErrorCode(e.code));
    } on FirebaseException catch (e) {
      _logError('signIn', e);
      return ApiResult.failure(_mapFirebaseErrorCode(e.code));
    } catch (e, stackTrace) {
      _logError('signIn', e, stackTrace);
      return ApiResult.failure('auth_error_generic');
    }
  }

  Future<ApiResult<UserModel>> signUp(SignUpModel model) async {
    final request = model.copyWithTrimmed();

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: request.email,
        password: request.password,
      );
      final user = credential.user;
      if (user == null) {
        return ApiResult.failure('auth_error_generic');
      }

      try {
        await user.updateDisplayName(request.fullName);
      } catch (e) {
        _logError('updateDisplayName', e);
      }

      final userModel = UserModel.fromSignUp(
        uid: user.uid,
        signUp: request,
      );

      try {
        await _saveUserProfile(userModel);
      } on FirebaseException catch (e) {
        _logError('saveUserProfile', e);
        return ApiResult.failure(_mapFirebaseErrorCode(e.code));
      }

      return ApiResult.success(userModel);
    } on FirebaseAuthException catch (e) {
      return ApiResult.failure(_mapAuthErrorCode(e.code));
    } on FirebaseException catch (e) {
      _logError('signUp', e);
      return ApiResult.failure(_mapFirebaseErrorCode(e.code));
    } catch (e, stackTrace) {
      _logError('signUp', e, stackTrace);
      return ApiResult.failure('auth_error_generic');
    }
  }

  Future<ApiResult<void>> sendPasswordResetEmail(
    ForgotPasswordModel model,
  ) async {
    final request = model.copyWithTrimmed();

    try {
      await _auth.sendPasswordResetEmail(email: request.email);
      return ApiResult.success(null);
    } on FirebaseAuthException catch (e) {
      return ApiResult.failure(_mapAuthErrorCode(e.code));
    } on FirebaseException catch (e) {
      _logError('sendPasswordResetEmail', e);
      return ApiResult.failure(_mapFirebaseErrorCode(e.code));
    } catch (e, stackTrace) {
      _logError('sendPasswordResetEmail', e, stackTrace);
      return ApiResult.failure('auth_error_generic');
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> _saveUserProfile(UserModel user) async {
    await _firestore
        .collection(_usersCollection)
        .doc(user.uid)
        .set(user.toFirestore());
  }

  Future<UserModel?> _getUserProfile(String uid) async {
    final doc = await _firestore.collection(_usersCollection).doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromFirestore(uid: uid, data: doc.data()!);
  }

  void _logError(String action, Object error, [StackTrace? stackTrace]) {
    if (!kDebugMode) return;
    debugPrint('FirebaseAuthService.$action failed: $error');
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }
  }

  String _mapAuthErrorCode(String code) {
    switch (code) {
      case 'invalid-email':
        return 'auth_error_invalid_email';
      case 'user-not-found':
        return 'auth_error_user_not_found';
      case 'wrong-password':
      case 'invalid-credential':
        return 'auth_error_wrong_password';
      case 'email-already-in-use':
        return 'auth_error_email_in_use';
      case 'weak-password':
        return 'auth_error_weak_password';
      case 'network-request-failed':
        return 'auth_error_no_internet';
      case 'too-many-requests':
        return 'auth_error_too_many_requests';
      case 'operation-not-allowed':
        return 'auth_error_operation_not_allowed';
      default:
        return 'auth_error_generic';
    }
  }

  String _mapFirebaseErrorCode(String code) {
    switch (code) {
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
