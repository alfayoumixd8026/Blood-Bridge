import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constant/app_colors.dart';
import '../../helper/lang/dictionary_map.dart';
import 'auth_controller.dart';
import '../../../helper/custom/app_input.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(
      builder: (controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome Back'.lang,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 19,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
            AppLabel('Email Address'.lang),
            const SizedBox(height: 6),
            AppInput(
              controller: controller.loginEmailController,
              icon: Icons.mail_outline,
              hint: 'Enter your Email'.lang,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            AppLabel('Password'.lang),
            const SizedBox(height: 6),
            AppInput(
              controller: controller.loginPasswordController,
              icon: Icons.lock_outline,
              hint: 'Enter your password'.lang,
              obscureText: controller.obscureLoginPassword,
              trailing: controller.obscureLoginPassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              onTrailingTap: controller.toggleLoginPassword,
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => controller.toggleRememberMe(!controller.rememberMe),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: controller.rememberMe,
                          onChanged: controller.toggleRememberMe,
                          shape: const CircleBorder(),
                          activeColor: AppColors.primary,
                          side: const BorderSide(color: Color(0xFFD9D4D5)),
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Remember me'.lang,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                            fontSize: 12

                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => controller.forgotPassword(context),
                  child: Text(
                    'Forgot Password'.lang,
                    style: const TextStyle(
                      color: AppColors.primary,
                     fontWeight: FontWeight.w600,
                      fontSize: 12
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: controller.isLoginFormComplete
                      ? AppColors.primary
                      : const Color(0xFFD8A4AC),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFD8A4AC),
                  disabledForegroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: controller.isLoginFormComplete && !controller.isLoading
                    ? () => controller.login(context)
                    : null,
                child: controller.isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text('Login to Account'.lang),
              ),
            ),
          ],
        );
      },
    );
  }
}
