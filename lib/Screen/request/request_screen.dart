import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../helper/layout/bottom_nav_layout.dart';
import '../../helper/custom/app_app_bar.dart';
import '../../helper/custom/app_refreshable.dart';
import '../../helper/custom/app_shimmer.dart';
import '../../helper/lang/dictionary_map.dart';
import 'request_controller.dart';
import 'widgets/create_request_form.dart';

class RequestScreen extends StatelessWidget {
  const RequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RequestController>(
      init: RequestController(),
      builder: (controller) {
        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Scaffold(
            backgroundColor: Colors.white,
            appBar: AppAppBar(
              title: 'Create Request'.lang,
              subtitle: 'Post request subtitle'.lang,
              onBack: controller.goBackToFeed,
              centerTitle: true,
              foregroundColor: Colors.black,
            ),
            body: controller.isLoading
                ? AppShimmer.requestPage()
                : AppRefreshable(
              onRefresh: controller.refreshData,
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  BottomNavLayout.scrollBottomPadding(context),
                ),
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                children: [
                  CreateRequestForm(controller: controller),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}