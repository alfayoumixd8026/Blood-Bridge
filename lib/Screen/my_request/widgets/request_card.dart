import 'package:flutter/material.dart';

import '../../../constant/app_colors.dart';
import '../../../helper/lang/dictionary_map.dart';
import '../../request/model/blood_request_model.dart';

class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.request,
    this.isRequesterView = false,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final BloodRequestModel request;
  final bool isRequesterView;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  String get _patientLabel {
    if (request.isForSelf) return 'For myself'.lang;
    return request.patientName.isEmpty
        ? 'For family member'.lang
        : request.patientName;
  }

  String get _locationLabel {
    if (request.detailedAddress.isNotEmpty) {
      return request.detailedAddress;
    }
    if (request.locationAddress.isNotEmpty) {
      return request.locationAddress;
    }
    return 'Location unavailable'.lang;
  }

  bool get _isCritical =>
      request.isCritical || request.urgency == 'CRITICAL';

  @override
  Widget build(BuildContext context) {
    if (isRequesterView) {
      return _RequesterCard(
        request: request,
        isCritical: _isCritical,
        patientLabel: _patientLabel,
        locationLabel: _locationLabel,
        onTap: onTap,
        onEdit: onEdit,
        onDelete: onDelete,
      );
    }

    return _FeedStyleCard(
      request: request,
      isCritical: _isCritical,
      patientLabel: _patientLabel,
      locationLabel: _locationLabel,
      onTap: onTap,
    );
  }
}

class _RequesterCard extends StatelessWidget {
  const _RequesterCard({
    required this.request,
    required this.isCritical,
    required this.patientLabel,
    required this.locationLabel,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final BloodRequestModel request;
  final bool isCritical;
  final String patientLabel;
  final String locationLabel;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isCritical
                  ? AppColors.primary.withValues(alpha: 0.28)
                  : AppColors.border,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BloodTypeAvatar(
                bloodType: request.bloodType,
                isCritical: isCritical,
                size: 48,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            request.hospitalName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                        ),
                        if (isCritical) ...[
                          const SizedBox(width: 8),
                          _UrgencyBadge(isCritical: true),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      patientLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 15,
                          color: AppColors.textMuted.withValues(alpha: 0.9),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            locationLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Request valid for 7 months'.lang,
                      style: TextStyle(
                        color: AppColors.textMuted.withValues(alpha: 0.85),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Column(
                children: [
                  if (onEdit != null)
                    _CardIconButton(
                      icon: Icons.edit_outlined,
                      color: AppColors.primary,
                      tooltip: 'Edit request'.lang,
                      onPressed: onEdit!,
                    ),
                  if (onEdit != null && onDelete != null)
                    const SizedBox(height: 2),
                  if (onDelete != null)
                    _CardIconButton(
                      icon: Icons.delete_outline_rounded,
                      color: const Color(0xFFC62828),
                      tooltip: 'Delete request'.lang,
                      onPressed: onDelete!,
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

class _FeedStyleCard extends StatelessWidget {
  const _FeedStyleCard({
    required this.request,
    required this.isCritical,
    required this.patientLabel,
    required this.locationLabel,
    this.onTap,
  });

  final BloodRequestModel request;
  final bool isCritical;
  final String patientLabel;
  final String locationLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BloodTypeAvatar(
                bloodType: request.bloodType,
                isCritical: isCritical,
                size: 48,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.hospitalName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      patientLabel,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      locationLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardIconButton extends StatelessWidget {
  const _CardIconButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 20, color: color),
        ),
      ),
    );
  }
}

class _BloodTypeAvatar extends StatelessWidget {
  const _BloodTypeAvatar({
    required this.bloodType,
    required this.isCritical,
    this.size = 54,
  });

  final String bloodType;
  final bool isCritical;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isCritical
            ? AppColors.primary.withValues(alpha: 0.1)
            : AppColors.primaryLight,
        shape: BoxShape.circle,
      ),
      child: Text(
        bloodType,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.3,
        ),
      ),
    );
  }
}

class _UrgencyBadge extends StatelessWidget {
  const _UrgencyBadge({required this.isCritical});

  final bool isCritical;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'CRITICAL'.lang,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
