import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constant/app_colors.dart';
import '../../helper/custom/app_empty_state.dart';
import '../../helper/layout/bottom_nav_layout.dart';
import '../../helper/lang/dictionary_map.dart';
import '../my_request/my_request_screen.dart';
import '../profile/profile_screen.dart';
import '../request/request_screen.dart';
import 'home_controller.dart';
import 'widgets/animated_tab_stack.dart';
import 'widgets/circle_bottom_nav.dart';
import 'widgets/donor_compatibility_card.dart';
import 'widgets/home_header.dart';
import 'widgets/home_hero_banner.dart';
import '../../helper/custom/app_shimmer.dart';
import 'widgets/home_stats_row.dart';
import 'home_map_screen.dart';
import 'widgets/urgent_request_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      init: HomeController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: Colors.white,
          extendBody: true,
          body: AnimatedTabStack(
            index: controller.navIndex,
            children: [
              SafeArea(
                bottom: false,
                child: _HomeFeedBody(controller: controller),
              ),
              const RequestScreen(),
              const MyRequestScreen(),
              const ProfileScreen(),
            ],
          ),
          bottomNavigationBar: CircleBottomNav(controller: controller),
        );
      },
    );
  }
}

class _HomeFeedBody extends StatelessWidget {
  const _HomeFeedBody({required this.controller});

  final HomeController controller;

  EdgeInsets _contentPadding(BuildContext context) {
    return EdgeInsets.fromLTRB(
      20,
      0,
      20,
      BottomNavLayout.scrollBottomPadding(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contentPadding = _contentPadding(context);
    final showShimmer = controller.isLoading || controller.isRefreshing;

    return Stack(
      children: [
        if (!controller.isLoading)
          RefreshIndicator(
            color: AppColors.primary,
            onRefresh: controller.refreshData,
            child: ListView(
              padding: contentPadding,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              children: [
                HomeHeader(
                  controller: controller,
                  subtitleKey: 'Ready to save a life today',
                ),
                const SizedBox(height: 16),
                HomeHeroBanner(controller: controller),
                const SizedBox(height: 14),
                HomeStatsRow(controller: controller),
                const SizedBox(height: 16),
                DonorCompatibilityCard(controller: controller),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Text(
                      'Requests'.lang,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: controller.feedRequests.isEmpty
                          ? null
                          : () {
                              Get.to(
                                () => HomeMapScreen(
                                  requests: controller.feedRequests,
                                  canDonate: controller.canDonateNow,
                                ),
                              );
                            },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(
                        Icons.map_outlined,
                        size: 17,
                        color: AppColors.primary,
                      ),
                      label: Text(
                        'View Map'.lang,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (controller.feedRequests.isEmpty)
                  Center(
                    child: AppEmptyState(
                      message: controller.feedEmptyMessageKey.lang,
                      icon: controller.hasBloodType
                          ? Icons.bloodtype_outlined
                          : Icons.person_outline,
                    ),
                  )
                else
                  ...controller.feedRequests.map(
                    (request) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: UrgentRequestCard(
                        request: request,
                        canDonate: controller.canDonateNow,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (showShimmer)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.white,
              child: AppShimmer.homePage(padding: contentPadding),
            ),
          ),
      ],
    );
  }
}
