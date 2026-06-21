import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constant/app_colors.dart';
import '../../../helper/custom/app_app_bar.dart';
import '../../../helper/custom/app_empty_state.dart';
import '../../../helper/lang/dictionary_map.dart';
import 'model/requester_history_item.dart';
import 'request_history_controller.dart';

class RequestHistoryScreen extends StatelessWidget {
  const RequestHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RequestHistoryController>(
      init: RequestHistoryController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppAppBar(
            title: 'Request history'.lang,
            subtitle: 'Request history subtitle'.lang,
            centerTitle: true,
            foregroundColor: Colors.black,
            onBack: () => Get.back(),
          ),
          body: controller.isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : controller.items.isEmpty
                  ? RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: controller.loadHistory,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          AppEmptyState(
                            message: 'No request history'.lang,
                            icon: Icons.receipt_long_outlined,
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: controller.loadHistory,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        itemCount: controller.items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = controller.items[index];
                          return _RequestHistoryCard(
                            item: item,
                            dateLabel:
                                controller.formatDate(item.request.createdAt),
                            onTap: () => controller.openItem(item),
                          );
                        },
                      ),
                    ),
        );
      },
    );
  }
}

class _RequestHistoryCard extends StatelessWidget {
  const _RequestHistoryCard({
    required this.item,
    required this.dateLabel,
    required this.onTap,
  });

  final RequesterHistoryItem item;
  final String dateLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final request = item.request;
    final hospital = request.hospitalName.isEmpty
        ? 'Hospital'.lang
        : request.hospitalName;
    final statusLabel = item.hasApprovedDonors
        ? 'Approved donors count'
            .lang
            .replaceAll('{count}', '${item.approvedDonorsCount}')
        : 'Waiting for donors'.lang;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF4A90E2).withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF4A90E2).withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFF4A90E2).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
                  color: Color(0xFF4A90E2),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hospital,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      request.bloodType,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4A90E2),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${'Posted on'.lang}: $dateLabel',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    statusLabel,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: item.hasApprovedDonors
                          ? const Color(0xFF43A047)
                          : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
