import 'package:flutter/material.dart';

import '../../../helper/custom/app_dialog.dart';
import '../../../helper/lang/dictionary_map.dart';
import '../../../helper/validation/auth_validation.dart';
import '../auth_repo.dart';
import '../model/forgot_password_model.dart';
import '../../../helper/custom/app_input.dart';

Future<bool?> showForgotPasswordDialog({
  required BuildContext context,
  required AuthRepo authRepo,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (_) => ForgotPasswordDialog(authRepo: authRepo),
  );
}

class ForgotPasswordDialog extends StatefulWidget {
  const ForgotPasswordDialog({
    super.key,
    required this.authRepo,
  });

  final AuthRepo authRepo;

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  late final TextEditingController _emailController;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final validationError = AuthValidation.validateEmail(email);
    if (validationError != null) {
      setState(() => _errorMessage = validationError.lang);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await widget.authRepo.forgotPassword(
      ForgotPasswordModel(email: email),
    );

    if (!mounted) return;

    if (result.isSuccess) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() {
      _isLoading = false;
      _errorMessage = (result.message ?? 'auth_error_generic').lang;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      icon: Icons.lock_reset_rounded,
      title: 'Forgot Password'.lang,
      message: 'Forgot password subtitle'.lang,
      showCloseButton: true,
      isPrimaryLoading: _isLoading,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppLabel('Email Address'.lang),
          const SizedBox(height: 6),
          AppInput(
            controller: _emailController,
            icon: Icons.mail_outline,
            hint: 'Enter your Email'.lang,
            keyboardType: TextInputType.emailAddress,
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              style: const TextStyle(
                color: Color(0xFFAD2754),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
      secondaryText: 'Cancel'.lang,
      onSecondary: () => Navigator.of(context).pop(),
      primaryText: 'Send'.lang,
      onPrimary: _submit,
    );
  }
}
