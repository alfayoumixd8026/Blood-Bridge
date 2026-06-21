class SignUpModel {
  const SignUpModel({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.password,
    required this.bloodType,
  });

  final String fullName;
  final String email;
  final String phoneNumber;
  final String password;
  final String bloodType;

  SignUpModel copyWithTrimmed() {
    return SignUpModel(
      fullName: fullName.trim(),
      email: email.trim(),
      phoneNumber: phoneNumber.trim(),
      password: password,
      bloodType: bloodType,
    );
  }
}
