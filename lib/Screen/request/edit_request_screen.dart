import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../helper/custom/app_app_bar.dart';
import '../../helper/custom/app_refreshable.dart';
import '../../helper/custom/app_shimmer.dart';
import '../../helper/lang/dictionary_map.dart';
import '../request/model/blood_request_model.dart';
import 'request_controller.dart';
import 'widgets/create_request_form.dart';

class EditRequestScreen extends StatelessWidget {
  const EditRequestScreen({
    super.key,
    required this.requestId,
    this.initialRequest,
  });

  final String requestId;
  final BloodRequestModel? initialRequest;

  static String tagFor(String requestId) => RequestController.editTag(requestId);

  @override
  Widget build(BuildContext context) {
    final tag = tagFor(requestId);

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (Get.isRegistered<RequestController>(tag: tag)) {
            Get.delete<RequestController>(tag: tag, force: true);
          }
        });
      },
      child: GetBuilder<RequestController>(
        tag: tag,
        init: RequestController(
          editingRequestId: requestId,
          initialRequest: initialRequest,
        ),
        builder: (controller) {
          return GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Scaffold(
              backgroundColor: Colors.white,
              appBar: AppAppBar(
                title: controller.screenTitleKey.lang,
                subtitle: 'Edit request subtitle'.lang,
                onBack: controller.goBack,
                centerTitle: true,
                foregroundColor: Colors.black,
              ),
              body: controller.isLoading
                  ? AppShimmer.requestPage()
                  : AppRefreshable(
                      onRefresh: () async {
                        await controller.refreshData();
                      },
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
      ),
    );
  }
}
