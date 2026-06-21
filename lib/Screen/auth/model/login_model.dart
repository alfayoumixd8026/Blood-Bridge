class LoginModel {
  const LoginModel({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  LoginModel copyWithTrimmed() {
    return LoginModel(
      email: email.trim(),
      password: password,
    );
  }
}
