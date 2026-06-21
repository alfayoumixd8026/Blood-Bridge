import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constant/app_colors.dart';
import '../../helper/lang/dictionary_map.dart';
import 'auth_controller.dart';
import '../../../helper/custom/app_blood_type_dropdown.dart';
import '../../../helper/custom/app_input.dart';
import '../../../helper/custom/app_phone_field.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(
      builder: (controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppLabel('Full Name'.lang),
            const SizedBox(height: 6),
            AppInput(
              controller: controller.signUpNameController,
              icon: Icons.person_outline,
              hint: 'Enter your Name'.lang,
            ),
            const SizedBox(height: 12),
            AppLabel('Email Address'.lang),
            const SizedBox(height: 6),
            AppInput(
              controller: controller.signUpEmailController,
              icon: Icons.mail_outline,
              hint: 'Enter your Email'.lang,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            AppLabel('Phone Number'.lang),
            const SizedBox(height: 6),
            AppPhoneField(
              controller: controller.signUpPhoneController,
              hint: 'Enter your Phone'.lang,
            ),
            const SizedBox(height: 12),
            AppLabel('Blood Type'.lang),
            const SizedBox(height: 6),
            AppBloodTypeDropdown(
              value: controller.selectedBloodType,
              items: AuthController.bloodTypes,
              hint: 'e.g. O+',
              onChanged: controller.setBloodType,
            ),
            const SizedBox(height: 12),
            AppLabel('Password'.lang),
            const SizedBox(height: 6),
            AppInput(
              controller: controller.signUpPasswordController,
              icon: Icons.lock_outline,
              hint: 'Create a password'.lang,
              obscureText: controller.obscureSignUpPassword,
              trailing: controller.obscureSignUpPassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              onTrailingTap: controller.toggleSignUpPassword,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: controller.isSignUpFormComplete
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
                onPressed:
                    controller.isSignUpFormComplete && !controller.isLoading
                        ? controller.signUp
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
                    : Text('Create Account'.lang),
              ),
            ),
            const SizedBox(height: 18),
          ],
        );
      },
    );
  }
}
