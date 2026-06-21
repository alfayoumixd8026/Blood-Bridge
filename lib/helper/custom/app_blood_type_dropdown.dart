import 'package:flutter/material.dart';

import '../../constant/app_colors.dart';

class AppBloodTypeDropdown extends StatelessWidget {
  const AppBloodTypeDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
  });

  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.water_drop_outlined, color: Colors.black45, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                hint: hint != null
                    ? Text(
                        hint!,
                        style: const TextStyle(color: Colors.black38),
                      )
                    : null,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.black45,
                ),
                style: const TextStyle(color: Colors.black87, fontSize: 16),
                items: items
                    .map(
                      (type) => DropdownMenuItem<String>(
                        value: type,
                        child: Text(type),
                      ),
                    )
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
