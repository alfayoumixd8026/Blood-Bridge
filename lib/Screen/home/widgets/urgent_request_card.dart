import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constant/app_colors.dart';
import '../../../helper/blood_compatibility.dart';
import '../../../helper/lang/dictionary_map.dart';
import '../../../helper/share/request_share_service.dart';
import '../../detail_donate/detail_donate_screen.dart';
import '../../request/model/blood_request_model.dart';

class UrgentRequestCard extends StatelessWidget {
  const UrgentRequestCard({
    super.key,
    required this.request,
    this.isRequesterView = false,
    this.canDonate = true,
  });

  final BloodRequestModel request;
  final bool isRequesterView;
  final bool canDonate;

  String get _compatibleDonorsLabel {
    if (BloodCompatibility.isUniversalRecipient(request.bloodType)) {
      return 'All blood types'.lang;
    }
    return BloodCompatibility.compatibleDonorTypes(request.bloodType).join(', ');
  }

  String get _patientLabel {
    if (request.isForSelf) return 'For myself'.lang;
    return request.patientName.isEmpty
        ? 'For family member'.lang
        : request.patientName;
  }

  String get _distanceLabel {
    if (request.distanceKm > 0) {
      return '${request.distanceKm} ${'km away'.lang}';
    }
    if (request.locationAddress.isNotEmpty) {
      return request.locationAddress;
    }
    return 'Location unavailable'.lang;
  }

  bool get _isCritical =>
      request.isCritical || request.urgency == 'CRITICAL';

  void _openDetails() {
    Get.to(() => DetailDonateScreen(request: request));
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openDetails,
        borderRadius: BorderRadius.circular(20),
        child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _isCritical
              ? AppColors.primarySoft.withValues(alpha: 0.55)
              : AppColors.border,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _isCritical
                ? AppColors.primary.withValues(alpha: 0.08)
                : const Color(0x0A000000),
            blurRadius: _isCritical ? 12 : 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isCritical) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primarySoft.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.emergency_rounded,
                    size: 14,
                    color: AppColors.primary.withValues(alpha: 0.85),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Critical case'.lang,
                    style: TextStyle(
                      color: AppColors.primary.withValues(alpha: 0.9),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  request.bloodType,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.hospitalName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    if (isRequesterView) ...[
                      const SizedBox(height: 4),
                      Text(
                        _patientLabel,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 15,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _distanceLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isRequesterView) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF7F8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                '${'Can receive from'.lang}: $_compatibleDonorsLabel',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ),
          ],
          if (!isRequesterView) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _DonateNowButton(
                    onPressed: _openDetails,
                    isEnabled: canDonate,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F2F3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: IconButton(
                    onPressed: () =>
                        RequestShareService.shareBloodRequest(request),
                    icon: const Icon(
                      Icons.ios_share_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
        ),
      ),
    );
  }
}

class _DonateNowButton extends StatelessWidget {
  const _DonateNowButton({
    required this.onPressed,
    this.isEnabled = true,
  });

  final VoidCallback onPressed;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: isEnabled
                  ? const [
                      AppColors.gradientStart,
                      AppColors.primary,
                    ]
                  : const [
                      Color(0xFFE8B4BC),
                      Color(0xFFD8A4AC),
                    ],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.water_drop_outlined,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Donate Now'.lang,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
