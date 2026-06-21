import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../constant/app_colors.dart';
import '../../../helper/custom/app_input.dart';
import '../../../helper/lang/dictionary_map.dart';
import '../../../helper/location/request_location_model.dart';
import '../request_controller.dart';

class RequestMapPreview extends StatelessWidget {
  const RequestMapPreview({super.key, required this.controller});

  final RequestController controller;

  LatLng _target(RequestLocationModel location) {
    return LatLng(location.latitude, location.longitude);
  }

  @override
  Widget build(BuildContext context) {
    final location = controller.location;
    final hasLocation = location != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppLabel('Request location'.lang),
        const SizedBox(height: 6),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: controller.pickLocationOnMap,
            borderRadius: BorderRadius.circular(16),
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: hasLocation ? AppColors.primary : AppColors.border,
                  width: hasLocation ? 1.5 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (hasLocation)
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(15),
                      ),
                      child: SizedBox(
                        height: 150,
                        child: GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: _target(location),
                            zoom: 16,
                          ),
                          markers: {
                            Marker(
                              markerId: const MarkerId('request_location'),
                              position: _target(location),
                            ),
                          },
                          mapType: MapType.hybrid,
                          zoomControlsEnabled: false,
                          myLocationButtonEnabled: false,
                          mapToolbarEnabled: false,
                          scrollGesturesEnabled: false,
                          zoomGesturesEnabled: false,
                          rotateGesturesEnabled: false,
                          tiltGesturesEnabled: false,
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 120,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFAF7F8),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(15),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.add_location_alt_outlined,
                              color: AppColors.primary,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Pick location on map'.lang,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(
                          hasLocation
                              ? Icons.location_on_rounded
                              : Icons.add_location_alt_outlined,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            hasLocation
                                ? location.address
                                : 'Tap to pick your location'.lang,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: hasLocation
                                  ? const Color(0xFF1A1A1A)
                                  : AppColors.textMuted,
                              fontWeight: hasLocation
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (controller.locationErrorKey != null) ...[
          const SizedBox(height: 8),
          Text(
            controller.locationErrorKey!.lang,
            style: const TextStyle(
              color: Color(0xFFD64545),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
