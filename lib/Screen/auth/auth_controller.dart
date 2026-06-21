import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../../helper/lang/app_lang.dart';
import '../../helper/connectivity/connectivity_aware.dart';
import '../../helper/custom/app_snackbar.dart';
import 'widgets/forgot_password_dialog.dart';
import 'widgets/save_credentials_dialog.dart';
import '../../helper/storge/auth_storage.dart';
import '../../helper/validation/auth_validation.dart';
import '../home/home_screen.dart';
import 'auth_repo.dart';
import 'model/login_model.dart';
import 'model/signup_model.dart';
import 'model/user_model.dart';

class AuthController extends GetxController with ConnectivityAware {
  final AuthRepo _authRepo = AuthRepo();
  final AuthStorage _authStorage = AuthStorage();

  bool isLogin = true;
  int tabDirection = 1;
  bool obscureLoginPassword = true;
  bool obscureSignUpPassword = true;
  bool rememberMe = false;
  bool isLoginFormComplete = false;
  bool isSignUpFormComplete = false;
  bool isLoading = false;

  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();
  final signUpNameController = TextEditingController();
  final signUpEmailController = TextEditingController();
  late final PhoneController signUpPhoneController;
  final signUpPasswordController = TextEditingController();

  static const bloodTypes = UserModel.bloodTypes;

  String? selectedBloodType;

  bool get isArabic => langCode == 'ar';

  @override
  void onInit() {
    super.onInit();
    signUpPhoneController = PhoneController(
      initialValue: const PhoneNumber(isoCode: IsoCode.JO, nsn: ''),
    );
    loginEmailController.addListener(_updateLoginFormState);
    loginPasswordController.addListener(_updateLoginFormState);
    signUpNameController.addListener(_updateSignUpFormState);
    signUpEmailController.addListener(_updateSignUpFormState);
    signUpPhoneController.addListener(_updateSignUpFormState);
    signUpPasswordController.addListener(_updateSignUpFormState);
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final saved = await _authStorage.loadCredentials();
    if (!saved.rememberMe) return;

    rememberMe = true;
    loginEmailController.text = saved.email ?? '';
    loginPasswordController.text = saved.password ?? '';
    _updateLoginFormState();
    update();
  }

  void _updateSignUpFormState() {
    final complete = signUpNameController.text.trim().isNotEmpty &&
        signUpEmailController.text.trim().isNotEmpty &&
        signUpPhoneController.value.nsn.trim().isNotEmpty &&
        selectedBloodType != null &&
        signUpPasswordController.text.trim().isNotEmpty;
    if (complete != isSignUpFormComplete) {
      isSignUpFormComplete = complete;
      update();
    }
  }

  void _updateLoginFormState() {
    final complete = loginEmailController.text.trim().isNotEmpty &&
        loginPasswordController.text.trim().isNotEmpty;
    if (complete != isLoginFormComplete) {
      isLoginFormComplete = complete;
      update();
    }
  }

  Future<void> login(BuildContext context) async {
    if (!isLoginFormComplete || isLoading) return;

    final validationError = AuthValidation.validateLogin(
      email: loginEmailController.text,
      password: loginPasswordController.text,
    );
    if (validationError != null) {
      AppSnackbar.errorKey(
        titleKey: 'Login failed',
        messageKey: validationError,
      );
      return;
    }

    if (!await ensureInternetConnection(onRetry: () => login(context))) return;

    isLoading = true;
    update();

    final result = await _authRepo.login(
      LoginModel(
        email: loginEmailController.text,
        password: loginPasswordController.text,
      ),
    );

    if (!result.isSuccess) {
      isLoading = false;
      update();

      if (result.message == 'auth_error_no_internet') {
        showNoInternetDialog(onRetry: () => login(context));
        return;
      }

      AppSnackbar.errorKey(
        titleKey: 'Login failed',
        messageKey: result.message ?? 'auth_error_generic',
      );
      return;
    }

    isLoading = false;
    update();

    if (!context.mounted) return;

    var shouldSaveCredentials = rememberMe;
    if (!rememberMe) {
      final saveChoice = await showDialog<bool>(
        context: context,
        barrierDismissible: true,
        builder: (_) => const SaveCredentialsDialog(),
      );
      shouldSaveCredentials = saveChoice == true;
      if (shouldSaveCredentials) {
        rememberMe = true;
        update();
      }
    }

    await _persistCredentials(shouldSaveCredentials);
    Get.offAll(() => const HomeScreen());
  }

  Future<void> signUp() async {
    if (!isSignUpFormComplete || isLoading) return;

    final validationError = AuthValidation.validateSignUp(
      fullName: signUpNameController.text,
      email: signUpEmailController.text,
      phoneNumber: signUpPhoneController.value,
      password: signUpPasswordController.text,
      bloodType: selectedBloodType,
    );
    if (validationError != null) {
      AppSnackbar.errorKey(
        titleKey: 'Sign up failed',
        messageKey: validationError,
      );
      return;
    }

    if (!await ensureInternetConnection(onRetry: signUp)) return;

    isLoading = true;
    update();

    final email = signUpEmailController.text.trim();
    final password = signUpPasswordController.text;

    final result = await _authRepo.signUp(
      SignUpModel(
        fullName: signUpNameController.text,
        email: email,
        phoneNumber: signUpPhoneController.value.international,
        password: password,
        bloodType: selectedBloodType!,
      ),
    );

    if (result.isSuccess) {
      await _authRepo.logout();
      _resetSignUpForm();
      loginEmailController.text = email;
      loginPasswordController.text = password;
      rememberMe = false;
      tabDirection = -1;
      isLogin = true;
      isLoading = false;
      _updateLoginFormState();
      update();
      AppSnackbar.successKey(
        titleKey: 'Success',
        messageKey: 'Account created login now',
      );
      return;
    }

    isLoading = false;
    update();

    if (result.message == 'auth_error_no_internet') {
      showNoInternetDialog(onRetry: signUp);
      return;
    }

    AppSnackbar.errorKey(
      titleKey: 'Sign up failed',
      messageKey: result.message ?? 'auth_error_generic',
    );
  }

  Future<void> _persistCredentials(bool shouldSave) async {
    if (shouldSave) {
      await _authStorage.saveCredentials(
        email: loginEmailController.text,
        password: loginPasswordController.text,
      );
      return;
    }
    await _authStorage.clearCredentials();
  }

  void _resetSignUpForm() {
    signUpNameController.clear();
    signUpEmailController.clear();
    signUpPhoneController.value =
        const PhoneNumber(isoCode: IsoCode.JO, nsn: '');
    signUpPasswordController.clear();
    selectedBloodType = null;
    obscureSignUpPassword = true;
    isSignUpFormComplete = false;
  }

  Future<void> forgotPassword(BuildContext context) async {
    if (isLoading) return;

    final success = await showForgotPasswordDialog(
      context: context,
      authRepo: _authRepo,
    );

    if (success == true) {
      AppSnackbar.successKey(
        titleKey: 'Success',
        messageKey: 'Password reset email sent',
      );
    }
  }

  void setLoginTab() {
    if (!isLogin) tabDirection = -1;
    isLogin = true;
    update();
  }

  void setSignUpTab() {
    if (isLogin) tabDirection = 1;
    isLogin = false;
    update();
  }

  void toggleLoginPassword() {
    obscureLoginPassword = !obscureLoginPassword;
    update();
  }

  void toggleRememberMe(bool? value) {
    rememberMe = value ?? false;
    update();
  }

  void toggleSignUpPassword() {
    obscureSignUpPassword = !obscureSignUpPassword;
    update();
  }

  void setBloodType(String? value) {
    selectedBloodType = value;
    _updateSignUpFormState();
    update();
  }

  @override
  void onClose() {
    loginEmailController.removeListener(_updateLoginFormState);
    loginPasswordController.removeListener(_updateLoginFormState);
    signUpNameController.removeListener(_updateSignUpFormState);
    signUpEmailController.removeListener(_updateSignUpFormState);
    signUpPhoneController.removeListener(_updateSignUpFormState);
    signUpPasswordController.removeListener(_updateSignUpFormState);
    loginEmailController.dispose();
    loginPasswordController.dispose();
    signUpNameController.dispose();
    signUpEmailController.dispose();
    signUpPhoneController.dispose();
    signUpPasswordController.dispose();
    super.onClose();
  }
}
