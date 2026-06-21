import '../../helper/connectivity/connectivity_guard.dart';
import '../../network/api_result.dart';
import '../../network/firebase_auth_service.dart';
import 'model/forgot_password_model.dart';
import 'model/login_model.dart';
import 'model/signup_model.dart';
import 'model/user_model.dart';

class AuthRepo {
  AuthRepo({FirebaseAuthService? service})
      : _service = service ?? FirebaseAuthService();

  final FirebaseAuthService _service;

  Future<ApiResult<UserModel>> login(LoginModel model) async {
    if (!await ConnectivityGuard.hasInternet()) {
      return ApiResult.failure('auth_error_no_internet');
    }

    return _service.signIn(model);
  }

  Future<ApiResult<UserModel>> signUp(SignUpModel model) async {
    if (!await ConnectivityGuard.hasInternet()) {
      return ApiResult.failure('auth_error_no_internet');
    }

    return _service.signUp(model);
  }

  Future<ApiResult<void>> forgotPassword(ForgotPasswordModel model) async {
    if (!await ConnectivityGuard.hasInternet()) {
      return ApiResult.failure('auth_error_no_internet');
    }

    return _service.sendPasswordResetEmail(model);
  }

  Future<void> logout() async {
    await _service.signOut();
  }
}
