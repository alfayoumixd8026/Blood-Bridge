import 'package:flutter/material.dart';

import '../../../constant/app_colors.dart';
import '../../../helper/custom/app_empty_state.dart';
import '../../../helper/lang/dictionary_map.dart';
import '../detail_my_request_controller.dart';
import '../model/donation_approval_model.dart';

class ApprovedDonorsSection extends StatelessWidget {
  const ApprovedDonorsSection({super.key, required this.controller});

  final DetailMyRequestController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Approved donors'.lang,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A),
              ),
            ),
            if (!controller.isLoadingDonors) ...[
              const SizedBox(width: 6),
              Text(
                '(${controller.approvedDonors.length})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        if (controller.isLoadingDonors)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 2.5,
              ),
            ),
          )
        else if (controller.approvedDonors.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: AppEmptyState(
                message: 'No approved donors yet'.lang,
                icon: Icons.volunteer_activism_outlined,
              ),
            ),
          )
        else
          ...controller.approvedDonors.asMap().entries.map((entry) {
            final index = entry.key;
            final donor = entry.value;
            final isLast = index == controller.approvedDonors.length - 1;

            return Column(
              children: [
                _DonorContactRow(
                  donor: donor,
                  approvedDate:
                      controller.formatApprovedDate(donor.approvedAt),
                  onContact: () => controller.contactDonor(donor),
                ),
                if (!isLast)
                  const Divider(height: 20, color: AppColors.border),
              ],
            );
          }),
      ],
    );
  }
}

class _DonorContactRow extends StatelessWidget {
  const _DonorContactRow({
    required this.donor,
    required this.approvedDate,
    required this.onContact,
  });

  final DonationApprovalModel donor;
  final String approvedDate;
  final VoidCallback onContact;

  String get _initials {
    final parts = donor.donorName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'D';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.primaryLight,
          child: Text(
            _initials,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                donor.donorName.isEmpty ? 'Donor'.lang : donor.donorName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${'Needed blood type'.lang}: ${donor.donorBloodType}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                '${'Approved on'.lang}: $approvedDate',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: donor.hasPhone ? onContact : null,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          icon: const Icon(Icons.phone_outlined, size: 18),
          label: Text(
            'Call donor'.lang,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
