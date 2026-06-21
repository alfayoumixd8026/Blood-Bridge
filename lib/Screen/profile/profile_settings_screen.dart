import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constant/app_colors.dart';
import '../../helper/custom/app_app_bar.dart';
import '../../helper/lang/dictionary_map.dart';
import '../../helper/lang/locale_controller.dart';
import 'profile_settings_controller.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localeController = Get.find<LocaleController>();

    return GetBuilder<ProfileSettingsController>(
      init: ProfileSettingsController(),
      builder: (settingsController) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppAppBar(
            title: 'Settings'.lang,
            subtitle: 'Settings subtitle'.lang,
            centerTitle: true,
            foregroundColor: Colors.black,
            onBack: () => Get.back(),
          ),
          body: Obx(
            () => ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                _SettingsCard(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      leading: const Icon(Icons.language_outlined),
                      title: Text(
                        'Language'.lang,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        localeController.isArabic ? 'Arabic'.lang : 'English'.lang,
                      ),
                      trailing: Switch.adaptive(
                        value: localeController.isArabic,
                        activeTrackColor: AppColors.primary,
                        onChanged: (isArabic) {
                          localeController.setLocaleAndRestart(
                            isArabic ? 'ar' : 'en',
                          );
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      leading: const Icon(Icons.logout_rounded, color: Color(0xFFC62828)),
                      title: Text(
                        'Logout'.lang,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFC62828),
                        ),
                      ),
                      subtitle: Text('Logout subtitle'.lang),
                      trailing: settingsController.isLoggingOut
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.chevron_right_rounded),
                      onTap: settingsController.isLoggingOut
                          ? null
                          : () => settingsController.confirmLogout(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}
