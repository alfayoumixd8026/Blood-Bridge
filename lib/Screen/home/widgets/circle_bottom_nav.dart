import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constant/app_colors.dart';
import '../../../helper/layout/bottom_nav_layout.dart';
import '../../../helper/lang/dictionary_map.dart';
import '../../../helper/lang/locale_controller.dart';
import '../home_controller.dart';

class CircleBottomNav extends StatelessWidget {
  const CircleBottomNav({super.key, required this.controller});

  final HomeController controller;

  static const int _createTabIndex = 1;

  static const _labels = [
    'Nav feed',
    'Nav create',
    'Nav my requests',
    'Nav profile',
  ];

  static const _activeIcons = [
    Icons.water_drop,
    Icons.add_rounded,
    Icons.receipt_long_rounded,
    Icons.person_rounded,
  ];

  static const _inactiveIcons = [
    Icons.water_drop_outlined,
    Icons.add_rounded,
    Icons.receipt_long_outlined,
    Icons.person_outline,
  ];

  @override
  Widget build(BuildContext context) {
    final localeController = Get.find<LocaleController>();

    return Obx(() {
      final _ = localeController.locale.value;

      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
          child: SizedBox(
            height: BottomNavLayout.barHeight + BottomNavLayout.fabProtrusion,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: BottomNavLayout.fabProtrusion),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                        bottomLeft: Radius.circular(28),
                        bottomRight: Radius.circular(28),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          blurRadius: 20,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      height: BottomNavLayout.barHeight,
                      child: Row(
                        children: [
                          Expanded(
                            child: _SideNavItem(
                              selected: controller.navIndex == 0,
                              label: _labels[0].lang,
                              badgeCount: 0,
                              activeIcon: _activeIcons[0],
                              inactiveIcon: _inactiveIcons[0],
                              onTap: () => controller.setNavIndex(0),
                            ),
                          ),
                          const SizedBox(width: BottomNavLayout.fabSize + 8),
                          Expanded(
                            child: Row(
                              children: [
                                Expanded(
                                  child: _SideNavItem(
                                    selected: controller.navIndex == 2,
                                    label: _labels[2].lang,
                                    badgeCount: controller.requestBadgeCount,
                                    activeIcon: _activeIcons[2],
                                    inactiveIcon: _inactiveIcons[2],
                                    onTap: () => controller.setNavIndex(2),
                                  ),
                                ),
                                Expanded(
                                  child: _SideNavItem(
                                    selected: controller.navIndex == 3,
                                    label: _labels[3].lang,
                                    badgeCount: 0,
                                    activeIcon: _activeIcons[3],
                                    inactiveIcon: _inactiveIcons[3],
                                    onTap: () => controller.setNavIndex(3),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  child: _CreateRequestFab(
                    selected: controller.navIndex == _createTabIndex,
                    onTap: () => controller.setNavIndex(_createTabIndex),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _CreateRequestFab extends StatelessWidget {
  const _CreateRequestFab({
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  static const Color _fabColor = AppColors.primary;

  @override
  Widget build(BuildContext context) {
    final fillColor =
        selected ? _fabColor : AppColors.primarySoft ;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        width: BottomNavLayout.fabSize,
        height: BottomNavLayout.fabSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fillColor,
          border: Border.all(color: Colors.white, width: 5),
          boxShadow: [
            BoxShadow(
              color: _fabColor.withValues(alpha: 0.32),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(
          Icons.add_rounded,
          color: Colors.white,
          size: 30,
        ),
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  const _SideNavItem({
    required this.selected,
    required this.label,
    required this.badgeCount,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final int badgeCount;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextStyle(
      fontSize: 10,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      color: selected ? AppColors.primary : AppColors.textMuted,
      fontFamily: 'Tajawal',
      height: 1.15,
    );

    final icon = Icon(
      selected ? activeIcon : inactiveIcon,
      size: selected ? 24 : 22,
      color: selected ? AppColors.primary : AppColors.textMuted,
    );

    final iconWidget = badgeCount <= 0
        ? icon
        : Badge(
            isLabelVisible: badgeCount > 0,
            label: Text(
              badgeCount > 9 ? '9+' : '$badgeCount',
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
            ),
            backgroundColor: AppColors.primary,
            child: icon,
          );

    return Center(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 28,
                child: Center(child: iconWidget),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: labelStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
