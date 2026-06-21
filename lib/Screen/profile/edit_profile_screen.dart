import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constant/app_colors.dart';
import '../../helper/custom/app_app_bar.dart';
import '../../helper/custom/app_blood_type_dropdown.dart';
import '../../helper/custom/app_input.dart';
import '../../helper/custom/app_phone_field.dart';
import '../../helper/lang/dictionary_map.dart';
import '../auth/model/user_model.dart';
import 'edit_profile_controller.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = Get.arguments as UserModel?;
    if (user == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppAppBar(
          title: 'Edit Profile'.lang,
          subtitle: 'Edit profile subtitle'.lang,
          centerTitle: true,
          foregroundColor: Colors.black,
          onBack: () => Get.back(),
        ),
        body: Center(child: Text('auth_error_generic'.lang)),
      );
    }

    return GetBuilder<EditProfileController>(
      init: EditProfileController(initialUser: user),
      builder: (controller) {
        return GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: Scaffold(
            backgroundColor: Colors.white,
            appBar: AppAppBar(
              title: 'Edit Profile'.lang,
              subtitle: 'Edit profile subtitle'.lang,
              centerTitle: true,
              foregroundColor: Colors.black,
              onBack: () {
                FocusManager.instance.primaryFocus?.unfocus();
                Get.back();
              },
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
              AppLabel('Full Name'.lang),
              const SizedBox(height: 6),
              AppInput(
                controller: controller.nameController,
                icon: Icons.person_outline,
                hint: 'Enter your Name'.lang,
              ),
              const SizedBox(height: 14),
              AppLabel('Email Address'.lang),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.mail_outline, color: Colors.black45, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        user.email,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppLabel('Phone Number'.lang),
              const SizedBox(height: 6),
              AppPhoneField(
                controller: controller.phoneController,
                hint: 'Enter your Phone'.lang,
              ),
              const SizedBox(height: 14),
              AppLabel('Blood Type'.lang),
              const SizedBox(height: 6),
              AppBloodTypeDropdown(
                value: controller.selectedBloodType,
                items: UserModel.bloodTypes,
                hint: 'e.g. O+',
                onChanged: controller.setBloodType,
              ),
              const SizedBox(height: 14),
              AppLabel('City'.lang),
              const SizedBox(height: 6),
              AppInput(
                controller: controller.cityController,
                icon: Icons.location_city_outlined,
                hint: 'Enter your city'.lang,
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: controller.isSaving ? null : controller.saveProfile,
                  child: controller.isSaving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Save Changes'.lang,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ],
            ),
          ),
        );
      },
    );
  }
}
