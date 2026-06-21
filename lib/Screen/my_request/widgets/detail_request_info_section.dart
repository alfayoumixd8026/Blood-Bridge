import 'package:flutter/material.dart';

import '../../../constant/app_colors.dart';
import '../../../helper/blood_compatibility.dart';
import '../../../helper/lang/dictionary_map.dart';
import '../../request/model/blood_request_model.dart';
import '../detail_my_request_controller.dart';

class DetailRequestInfoSection extends StatelessWidget {
  const DetailRequestInfoSection({super.key, required this.controller});

  final DetailMyRequestController controller;

  BloodRequestModel get request => controller.request;

  String get _compatibleDonorsLabel {
    if (BloodCompatibility.isUniversalRecipient(request.bloodType)) {
      return 'All blood types'.lang;
    }
    return BloodCompatibility.compatibleDonorTypes(request.bloodType).join(', ');
  }

  List<Widget> get _infoTiles {
    final tiles = <Widget>[
      ListTile(
        contentPadding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: controller.isCritical
              ? AppColors.primary.withValues(alpha: 0.12)
              : AppColors.primaryLight,
          child: Text(
            request.bloodType,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
        title: Text(
          request.hospitalName,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A1A),
          ),
        ),
        subtitle: Text(
          controller.patientLabel.lang,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: _UrgencyBadge(
          urgency: request.urgency,
          isCritical: controller.isCritical,
        ),
      ),
      _RequestInfoListTile(
        icon: Icons.location_on_outlined,
        title: 'Hospital Location'.lang,
        subtitle: controller.hasLocationLabel
            ? controller.locationLabel
            : 'Location unavailable'.lang,
      ),
    ];

    if (request.distanceKm > 0) {
      tiles.add(
        _RequestInfoListTile(
          icon: Icons.near_me_outlined,
          title: 'Current Location'.lang,
          subtitle: '${request.distanceKm} ${'km away'.lang}',
        ),
      );
    }

    tiles.add(
      _RequestInfoListTile(
        icon: Icons.bloodtype_outlined,
        title: 'Can receive from'.lang,
        subtitle: _compatibleDonorsLabel,
      ),
    );

    if (request.phoneNumber.isNotEmpty) {
      tiles.add(
        _RequestInfoListTile(
          icon: Icons.phone_outlined,
          title: 'Contact Details'.lang,
          subtitle: request.phoneNumber,
        ),
      );
    }

    if (request.additionalNotes.isNotEmpty) {
      tiles.add(
        _RequestInfoListTile(
          icon: Icons.notes_outlined,
          title: 'Additional Notes'.lang,
          subtitle: request.additionalNotes,
        ),
      );
    }

    return tiles;
  }

  @override
  Widget build(BuildContext context) {
    final tiles = _infoTiles;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Request information'.lang,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        ...List.generate(tiles.length * 2 - 1, (index) {
          if (index.isOdd) {
            return const Divider(height: 1, color: AppColors.border);
          }
          return tiles[index ~/ 2];
        }),
      ],
    );
  }
}

class _RequestInfoListTile extends StatelessWidget {
  const _RequestInfoListTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      leading: Icon(icon, size: 20, color: AppColors.textMuted),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: Color(0xFF1A1A1A),
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.35,
        ),
      ),
    );
  }
}

class _UrgencyBadge extends StatelessWidget {
  const _UrgencyBadge({
    required this.urgency,
    required this.isCritical,
  });

  final String urgency;
  final bool isCritical;

  @override
  Widget build(BuildContext context) {
    return Text(
      _label(urgency),
      style: TextStyle(
        color: isCritical ? AppColors.primary : AppColors.tagText,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.4,
      ),
    );
  }

  String _label(String value) {
    return switch (value) {
      'CRITICAL' => 'CRITICAL'.lang,
      'NEEDED' => 'NEEDED'.lang,
      _ => value,
    };
  }
}
