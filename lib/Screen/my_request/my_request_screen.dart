import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../helper/custom/app_app_bar.dart';
import '../../helper/custom/app_refreshable.dart';
import '../../helper/custom/app_shimmer.dart';
import '../../helper/lang/dictionary_map.dart';
import '../../helper/layout/bottom_nav_layout.dart';
import 'my_request_controller.dart';
import 'widgets/all_requests_section.dart';

class MyRequestScreen extends StatefulWidget {
  const MyRequestScreen({super.key});

  @override
  State<MyRequestScreen> createState() => _MyRequestScreenState();
}

class _MyRequestScreenState extends State<MyRequestScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!Get.isRegistered<MyRequestController>()) return;

    final controller = Get.find<MyRequestController>();
    if (!controller.hasMore || controller.isLoadingMore) return;

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      controller.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MyRequestController>(
      id: MyRequestController.contentId,
      init: MyRequestController(),
      builder: (controller) {
        final contentPadding = EdgeInsets.fromLTRB(
          20,
          16,
          20,
          BottomNavLayout.scrollBottomPadding(context),
        );
        final showShimmer = controller.isLoading || controller.isRefreshing;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppAppBar(
            title: 'My Requests'.lang,
            subtitle: 'My requests subtitle'.lang,
            centerTitle: true,
            foregroundColor: Colors.black,
            onBack: controller.goBackToFeed,
            actions: showShimmer
                ? null
                : [
                    AppAppBarCountBadge(count: controller.myRequests.length),
                  ],
          ),
          body: Stack(
            children: [
              if (!controller.isLoading)
                AppRefreshable(
                  onRefresh: controller.refreshData,
                  child: ListView(
                    controller: _scrollController,
                    padding: contentPadding,
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      AllRequestsSection(controller: controller),
                    ],
                  ),
                ),
              if (showShimmer)
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.white,
                    child: AppShimmer.myRequestsPage(padding: contentPadding),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
