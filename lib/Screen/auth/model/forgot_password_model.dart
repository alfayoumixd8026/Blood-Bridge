class ForgotPasswordModel {
  const ForgotPasswordModel({required this.email});

  final String email;

  ForgotPasswordModel copyWithTrimmed() {
    return ForgotPasswordModel(email: email.trim());
  }
}
