import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../../helper/custom/app_snackbar.dart';
import '../../helper/validation/auth_validation.dart';
import '../auth/model/user_model.dart';
import '../home/home_controller.dart';
import 'profile_controller.dart';
import 'profile_repo.dart';

class EditProfileController extends GetxController {
  EditProfileController({required this.initialUser});

  final UserModel initialUser;
  final ProfileRepo _profileRepo = ProfileRepo();

  late final TextEditingController nameController;
  late final TextEditingController cityController;
  late final PhoneController phoneController;

  String? selectedBloodType;
  bool isSaving = false;

  @override
  void onInit() {
    super.onInit();
    nameController = TextEditingController(text: initialUser.fullName);
    cityController = TextEditingController(text: initialUser.city);
    phoneController = PhoneController(initialValue: _initialPhoneValue());
    selectedBloodType =
        initialUser.bloodType.isEmpty ? null : initialUser.bloodType;
  }

  PhoneNumber _initialPhoneValue() {
    final stored = initialUser.phoneNumber.trim();
    if (stored.isNotEmpty) {
      try {
        return PhoneNumber.parse(stored);
      } catch (_) {}
    }
    return const PhoneNumber(isoCode: IsoCode.JO, nsn: '');
  }

  void setBloodType(String? value) {
    selectedBloodType = value;
    update();
  }

  Future<void> saveProfile() async {
    if (isSaving) return;

    final validationError = AuthValidation.validateFullName(nameController.text) ??
        AuthValidation.validatePhoneNumber(phoneController.value) ??
        AuthValidation.validateBloodType(selectedBloodType) ??
        _validateCity(cityController.text);

    if (validationError != null) {
      AppSnackbar.errorKey(
        titleKey: 'Edit Profile',
        messageKey: validationError,
      );
      return;
    }

    isSaving = true;
    update();

    try {
      final fullName = nameController.text.trim();
      final phoneNumber = phoneController.value.international;
      final bloodType = selectedBloodType!;
      final city = cityController.text.trim();

      await _profileRepo.updateProfile(
        userId: initialUser.uid,
        fullName: fullName,
        phoneNumber: phoneNumber,
        bloodType: bloodType,
        city: city,
      );

      final updatedUser = initialUser.copyWith(
        fullName: fullName,
        phoneNumber: phoneNumber,
        bloodType: bloodType,
        city: city,
      );

      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().syncUser(updatedUser);
      }
      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().applyUserUpdate(updatedUser);
      }

      AppSnackbar.successKey(
        titleKey: 'Success',
        messageKey: 'Profile updated successfully',
      );
      Get.back(result: updatedUser);
    } catch (_) {
      AppSnackbar.errorKey(
        titleKey: 'Edit Profile',
        messageKey: 'profile_save_failed',
      );
    } finally {
      isSaving = false;
      update();
    }
  }

  String? _validateCity(String value) {
    final city = value.trim();
    if (city.isEmpty) return null;
    if (city.length < 2) return 'validation_city_min';
    return null;
  }

  @override
  void onClose() {
    nameController.dispose();
    cityController.dispose();
    phoneController.dispose();
    super.onClose();
  }
}
