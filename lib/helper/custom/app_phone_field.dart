import 'package:flutter/material.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../../constant/app_colors.dart';

class AppPhoneField extends StatelessWidget {
  const AppPhoneField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  final PhoneController controller;
  final String hint;
  final ValueChanged<PhoneNumber>? onChanged;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final phoneField = PhoneFormField(
      controller: controller,
      onChanged: onChanged,
      autovalidateMode: AutovalidateMode.disabled,
      isCountryButtonPersistent: true,
      countrySelectorNavigator:
          const CountrySelectorNavigator.modalBottomSheet(),
      countryButtonStyle: CountryButtonStyle(
        showFlag: true,
        showDialCode: true,
        showDropdownIcon: true,
        padding: isRtl
            ? const EdgeInsets.fromLTRB(4, 0, 0, 0)
            : const EdgeInsets.fromLTRB(0, 0, 4, 0),
      ),
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        border: InputBorder.none,
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black38),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        errorStyle: const TextStyle(height: 0, fontSize: 0),
      ),
    );

    const phoneIcon = Icon(
      Icons.phone_outlined,
      color: Colors.black45,
      size: 20,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: isRtl
              ? [
                  Expanded(child: phoneField),
                  const SizedBox(width: 8),
                  phoneIcon,
                ]
              : [
                  phoneIcon,
                  const SizedBox(width: 8),
                  Expanded(child: phoneField),
                ],
        ),
      ),
    );
  }
}
