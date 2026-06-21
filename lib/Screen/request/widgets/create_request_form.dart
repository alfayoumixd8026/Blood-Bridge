import 'package:flutter/material.dart';

import '../../../constant/app_colors.dart';
import '../../../helper/custom/app_snackbar.dart';
import '../../../helper/lang/dictionary_map.dart';
import '../../auth/model/user_model.dart';
import '../../../helper/custom/app_phone_field.dart';
import '../../../helper/custom/app_blood_type_dropdown.dart';
import '../../../helper/custom/app_input.dart';
import '../request_controller.dart';
import 'request_map_preview.dart';

class CreateRequestForm extends StatelessWidget {
  const CreateRequestForm({super.key, required this.controller});

  final RequestController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PatientTypeChips(controller: controller),
        const SizedBox(height: 20),
        if (!controller.isForSelf) ...[
          AppLabel('Patient name'.lang),
          const SizedBox(height: 6),
          AppInput(
            controller: controller.patientNameController,
            icon: Icons.person_outline,
            hint: 'Enter full name'.lang,
          ),
          const SizedBox(height: 14),
        ],
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppLabel('Blood Type'.lang),
                  const SizedBox(height: 6),
                  controller.isForSelf && controller.hasBloodType
                      ? _ReadOnlyField(value: controller.user!.bloodType)
                      : AppBloodTypeDropdown(
                          value: controller.selectedBloodType,
                          items: UserModel.bloodTypes,
                          hint: 'Select'.lang,
                          onChanged: controller.setBloodType,
                        ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppLabel('Urgency Level'.lang),
                  const SizedBox(height: 6),
                  _UrgencyDropdown(controller: controller),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        AppLabel('Hospital Name'.lang),
        const SizedBox(height: 6),
        AppInput(
          controller: controller.hospitalController,
          icon: Icons.local_hospital_outlined,
          hint: 'Hospital name example'.lang,
        ),
        const SizedBox(height: 14),
        AppLabel('Detailed Address'.lang),
        const SizedBox(height: 6),
        AppInput(
          controller: controller.addressController,
          icon: Icons.map_outlined,
          hint: 'Street floor room'.lang,
        ),
        const SizedBox(height: 14),
        RequestMapPreview(controller: controller),
        const SizedBox(height: 24),
        AppLabel('Phone Number'.lang),
        const SizedBox(height: 6),
        AppPhoneField(
          controller: controller.phoneController,
          hint: 'Enter your Phone'.lang,
        ),
        const SizedBox(height: 14),
        AppLabel('Additional Notes'.lang),
        const SizedBox(height: 6),
        _NotesField(controller: controller.notesController),
        const SizedBox(height: 20),
        _CriticalToggle(controller: controller),
        const SizedBox(height: 16),
        Text(
          'Post request disclaimer'.lang,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            height: 1.45,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        _PostRequestButton(controller: controller),
      ],
    );
  }
}

class _PatientTypeChips extends StatelessWidget {
  const _PatientTypeChips({required this.controller});

  final RequestController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Chip(
          label: 'For myself'.lang,
          selected: controller.isForSelf,
          onTap: () => controller.setForSelf(true),
        ),
        const SizedBox(width: 10),
        _Chip(
          label: 'For family member'.lang,
          selected: !controller.isForSelf,
          onTap: () => controller.setForSelf(false),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.primary : AppColors.textMuted,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0DCDD)),
        color: const Color(0xFFFAF7F8),
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _UrgencyDropdown extends StatelessWidget {
  const _UrgencyDropdown({required this.controller});

  final RequestController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0DCDD)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: controller.selectedUrgency,
          isExpanded: true,
          hint: Text('Select'.lang),
          items: [
            DropdownMenuItem(value: 'NEEDED', child: Text('NEEDED'.lang)),
            DropdownMenuItem(value: 'CRITICAL', child: Text('CRITICAL'.lang)),
          ],
          onChanged: controller.setUrgency,
        ),
      ),
    );
  }
}

class _NotesField extends StatelessWidget {
  const _NotesField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0DCDD)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Icon(Icons.notes_outlined, color: Colors.black45, size: 20),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: 3,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Donor instructions'.lang,
                hintStyle: const TextStyle(color: Colors.black38),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CriticalToggle extends StatelessWidget {
  const _CriticalToggle({required this.controller});

  final RequestController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.primary,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Mark as Critical Case'.lang,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
          Switch(
            value: controller.isCritical,
            activeThumbColor: AppColors.primary,
            onChanged: controller.setCritical,
          ),
        ],
      ),
    );
  }
}

class _PostRequestButton extends StatelessWidget {
  const _PostRequestButton({required this.controller});

  final RequestController controller;

  @override
  Widget build(BuildContext context) {
    final enabled = controller.canSubmit && !controller.isSubmitting;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        onPressed: enabled ? () => _submit(context) : null,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        icon: controller.isSubmitting
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.campaign_outlined, color: Colors.white),
        label: Text(
          controller.submitButtonKey.lang,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    final success = await controller.submitRequest();
    if (!context.mounted || !success) return;

    if (controller.isEditMode) {
      controller.closeEditScreen();
      AppSnackbar.successKey(
        titleKey: 'Success',
        messageKey: controller.successMessageKey,
      );
      return;
    }

    AppSnackbar.successKey(
      titleKey: 'Success',
      messageKey: controller.successMessageKey,
    );
  }
}
