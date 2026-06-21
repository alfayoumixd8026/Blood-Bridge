import 'package:phone_form_field/phone_form_field.dart';

class AuthValidation {
  // Email regex (only allowed domains: com, net, org, edu, io)
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.(com|net|org|edu|io)$',
  );

  static const int minPasswordLength = 6;
  static const int minNameLength = 2;

  // ================= LOGIN =================
  static String? validateLogin({
    required String email,
    required String password,
  }) {
    return validateEmail(email) ?? validatePassword(password);
  }

  // ================= SIGN UP =================
  static String? validateSignUp({
    required String fullName,
    required String email,
    required PhoneNumber phoneNumber,
    required String password,
    required String? bloodType,
  }) {
    return validateFullName(fullName) ??
        validateEmail(email) ??
        validatePhoneNumber(phoneNumber) ??
        validateBloodType(bloodType) ??
        validatePassword(password);
  }

  // ================= EMAIL =================
  static String? validateEmail(String value) {
    final email = value.trim().toLowerCase();

    if (email.isEmpty) {
      return 'validation_email_required';
    }

    if (!_emailRegex.hasMatch(email)) {
      return 'validation_email_invalid';
    }

    return null;
  }

  //  PASSWORD
  static String? validatePassword(String value) {
    final password = value.trim();

    if (password.isEmpty) {
      return 'validation_password_required';
    }

    if (password.length < minPasswordLength) {
      return 'validation_password_min';
    }


    final bool hasUpperCase = RegExp(r'[A-Z]').hasMatch(password);
    final bool hasLowerCase = RegExp(r'[a-z]').hasMatch(password);
    final bool hasNumber = RegExp(r'[0-9]').hasMatch(password);
    final bool hasSpecialChar = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password);

    if (!hasUpperCase || !hasLowerCase || !hasNumber || !hasSpecialChar) {
      return 'validation_password_weak';
    }

    return null;
  }

  // ================= FULL NAME =================
  static String? validateFullName(String value) {
    final name = value.trim();

    if (name.isEmpty) {
      return 'validation_name_required';
    }

    if (name.length < minNameLength) {
      return 'validation_name_min';
    }

    if (RegExp(r'[0-9]').hasMatch(name)) {
      return 'validation_name_invalid';
    }

    return null;
  }

  // ================= PHONE =================
  static String? validatePhoneNumber(PhoneNumber phone) {
    if (phone.nsn.trim().isEmpty) {
      return 'validation_phone_required';
    }

    if (!phone.isValid(type: PhoneNumberType.mobile)) {
      return 'validation_phone_invalid';
    }

    return null;
  }

  // ================= BLOOD TYPE =================
  static const List<String> bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  static String? validateBloodType(String? value) {
    if (value == null || value.isEmpty) {
      return 'validation_blood_type_required';
    }

    if (!bloodTypes.contains(value)) {
      return 'validation_blood_type_invalid';
    }

    return null;
  }
}