import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constant/app_colors.dart';
import '../../helper/custom/app_app_bar.dart';
import '../../helper/custom/app_shimmer.dart';
import '../../helper/custom/profile_image_viewer.dart';
import '../../helper/layout/bottom_nav_layout.dart';
import '../../helper/lang/dictionary_map.dart';
import 'edit_profile_screen.dart';
import 'history/donation_history_screen.dart';
import 'history/request_history_screen.dart';
import 'profile_controller.dart';
import 'profile_settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      init: ProfileController(),
      builder: (controller) {
        final contentPadding = EdgeInsets.fromLTRB(
          20,
          8,
          20,
          BottomNavLayout.scrollBottomPadding(context),
        );

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppAppBar(
            title: 'Donor Profile'.lang,
            subtitle: 'Profile subtitle'.lang,
            centerTitle: true,
            foregroundColor: Colors.black,
            actions: [
              IconButton(
                onPressed: () => Get.to(() => const ProfileSettingsScreen()),
                icon: const Icon(Icons.settings_outlined, color: Colors.black),
              ),
            ],
          ),
          body: Stack(
            children: [
              if (!controller.isLoading)
                RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => controller.loadProfile(refresh: true),
                  child: GestureDetector(
                    onTap: () =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    child: AnimatedOpacity(
                      opacity: controller.isRefreshing ? 0.72 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: ListView(
                        padding: contentPadding,
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        children: [
                          _ProfileHeaderCard(controller: controller),
                          const SizedBox(height: 14),
                          _QuickInfoRow(controller: controller),
                          const SizedBox(height: 18),
                          _AvailabilityCard(controller: controller),
                          const SizedBox(height: 24),
                          _HistoryCardsRow(controller: controller),
                          const SizedBox(height: 14),
                          _EditProfileButton(
                            onPressed: controller.user == null
                                ? null
                                : () async {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                    await Get.to(
                                      () => const EditProfileScreen(),
                                      arguments: controller.user,
                                    );
                                    if (Get.isRegistered<ProfileController>()) {
                                      await Get.find<ProfileController>()
                                          .loadProfile(refresh: true);
                                    }
                                  },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (controller.isLoading)
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.white,
                    child: AppShimmer.profilePage(padding: contentPadding),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryLight,
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              GestureDetector(
                onTap: controller.isUploadingProfileImage
                    ? null
                    : () {
                        if (controller.hasProfileImage) {
                          ProfileImageViewer.open(
                            context,
                            controller.profileImageUrl!,
                          );
                        } else {
                          controller.pickAndUploadProfileImage();
                        }
                      },
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.white,
                        backgroundImage: controller.hasProfileImage
                            ? NetworkImage(controller.profileImageUrl!)
                            : null,
                        child: controller.hasProfileImage
                            ? null
                            : Text(
                                controller.userInitials,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 26,
                                ),
                              ),
                      ),
                      if (controller.isUploadingProfileImage)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.35),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: controller.isUploadingProfileImage
                      ? null
                      : controller.pickAndUploadProfileImage,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    controller.bloodTypeLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            controller.displayName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 8),
          _AvailabilityChip(isActive: controller.availableToDonate),
        ],
      ),
    );
  }
}

class _AvailabilityChip extends StatelessWidget {
  const _AvailabilityChip({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? const Color(0xFF43A047) : AppColors.textMuted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive ? Icons.check_circle_outline : Icons.pause_circle_outline,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            isActive ? 'Available to Donate'.lang : 'Hidden from hospitals'.lang,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickInfoRow extends StatelessWidget {
  const _QuickInfoRow({required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickInfoTile(
            icon: Icons.bloodtype_outlined,
            label: 'Blood Type'.lang,
            value: controller.bloodTypeLabel,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickInfoTile(
            icon: Icons.phone_outlined,
            label: 'Phone Number'.lang,
            value: controller.phoneLabel,
            color: const Color(0xFF7A5C4A),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickInfoTile(
            icon: Icons.location_city_outlined,
            label: 'City'.lang,
            value: controller.locationLabel.isEmpty
                ? '--'
                : controller.locationLabel,
            color: const Color(0xFF4A90E2),
          ),
        ),
      ],
    );
  }
}

class _QuickInfoTile extends StatelessWidget {
  const _QuickInfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _AvailabilityCard extends StatelessWidget {
  const _AvailabilityCard({required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    final isActive = controller.availableToDonate;
    final accentColor =
        isActive ? const Color(0xFF43A047) : AppColors.textMuted;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive
              ? accentColor.withValues(alpha: 0.35)
              : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isActive
                  ? Icons.volunteer_activism_outlined
                  : Icons.visibility_off_outlined,
              color: accentColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available to Donate'.lang,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.donorEligibility?.isInCooldown == true
                      ? 'Donation cooldown profile hint'.lang.replaceAll(
                          '{days}',
                          controller.availabilitySubtitleArgs,
                        )
                      : controller.availabilitySubtitleKey.lang,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (controller.isUpdatingAvailability)
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            )
          else
            Switch.adaptive(
              value: controller.availableToDonate,
              activeTrackColor: AppColors.primary,
              onChanged: controller.toggleAvailability,
            ),
        ],
      ),
    );
  }
}

class _HistoryCardsRow extends StatelessWidget {
  const _HistoryCardsRow({required this.controller});

  final ProfileController controller;

  void _openRequestHistory() {
    FocusManager.instance.primaryFocus?.unfocus();
    Get.to(() => const RequestHistoryScreen());
  }

  void _openDonationHistory() {
    FocusManager.instance.primaryFocus?.unfocus();
    Get.to(() => const DonationHistoryScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _HistoryCard(
            color: const Color(0xFF4A90E2),
            icon: Icons.receipt_long_outlined,
            label: 'Request history'.lang,
            count: controller.requestHistoryCount,
            onTap: _openRequestHistory,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _HistoryCard(
            color: const Color(0xFF43A047),
            icon: Icons.volunteer_activism_outlined,
            label: 'Donation history'.lang,
            count: controller.donationHistoryCount,
            onTap: _openDonationHistory,
          ),
        ),
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.color,
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
  });

  final Color color;
  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isEmpty = count == 0;
    final cardOpacity = isEmpty ? 0.55 : 1.0;
    final countLabel = isEmpty
        ? 'No history items'.lang
        : 'History items count'.lang.replaceAll('{count}', '$count');

    return Opacity(
      opacity: cardOpacity,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            height: 132,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withValues(alpha: 0.28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: color, size: 20),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: color.withValues(alpha: 0.8),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: color.withValues(alpha: 0.95),
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  countLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EditProfileButton extends StatelessWidget {
  const _EditProfileButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primarySoft,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        icon: const Icon(Icons.edit_outlined, size: 18),
        label: Text(
          'Edit Profile'.lang,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
    );
  }
}
