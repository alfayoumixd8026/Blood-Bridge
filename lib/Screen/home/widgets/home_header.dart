import 'package:flutter/material.dart';

import '../../../constant/app_colors.dart';
import '../../../helper/custom/profile_image_viewer.dart';
import '../../../helper/greeting_util.dart';
import '../../../helper/lang/dictionary_map.dart';
import '../home_controller.dart';
import 'animated_greeting_icon.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.controller,
    required this.subtitleKey,
  });

  final HomeController controller;
  final String subtitleKey;

  @override
  Widget build(BuildContext context) {
    final isMorning = GreetingUtil.isMorning;

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedGreetingIcon(isMorning: isMorning),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${GreetingUtil.greetingKey.lang}, ${controller.userFirstName}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1A1A1A),
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitleKey.lang,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: controller.hasProfileImage
                ? () => ProfileImageViewer.open(
                      context,
                      controller.profileImageUrl!,
                    )
                : null,
            child: CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFF1E4D8),
              backgroundImage: controller.hasProfileImage
                  ? NetworkImage(controller.profileImageUrl!)
                  : null,
              child: controller.hasProfileImage
                  ? null
                  : Text(
                      controller.userInitials,
                      style: const TextStyle(
                        color: Color(0xFF7A5C4A),
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
