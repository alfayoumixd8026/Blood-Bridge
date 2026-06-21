import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constant/app_colors.dart';
import '../../../helper/custom/app_empty_state.dart';
import '../../../helper/global_utilities.dart';
import '../../../helper/lang/dictionary_map.dart';
import '../../request/edit_request_screen.dart';
import '../detail_my_request_screen.dart';
import '../my_request_controller.dart';
import 'delete_request_dialog.dart';
import 'request_card.dart';

class AllRequestsSection extends StatelessWidget {
  const AllRequestsSection({super.key, required this.controller});

  final MyRequestController controller;

  Future<void> _confirmAndDelete(BuildContext context, String requestId) async {
    await GlobalUtilities().showScaleDialog<void>(
      context: context,
      dismissible: false,
      widget: DeleteRequestDialog(requestId: requestId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (controller.myRequests.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 120),
              child: AppEmptyState(
                message: controller.emptyMessageKey.lang,
                icon: Icons.bloodtype_outlined,
              ),
            ),
          )
        else ...[
          ...controller.myRequests.map(
            (request) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: RequestCard(
                request: request,
                isRequesterView: true,
                onTap: () => Get.to(
                  () => DetailMyRequestScreen(request: request),
                ),
                onEdit: () => Get.to(
                  () => EditRequestScreen(
                    requestId: request.id,
                    initialRequest: request,
                  ),
                ),
                onDelete: () => _confirmAndDelete(context, request.id),
              ),
            ),
          ),
          if (controller.hasMore || controller.isLoadingMore)
            _LoadMoreFooter(controller: controller),
        ],
      ],
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({required this.controller});

  final MyRequestController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Loading more'.lang,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: OutlinedButton(
        onPressed: controller.loadMore,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: BorderSide(color: AppColors.primary.withValues(alpha: 0.35)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: Text(
          'Load more'.lang,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
