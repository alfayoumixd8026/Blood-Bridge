import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../constant/app_colors.dart';

class DonateMapPreview extends StatefulWidget {
  const DonateMapPreview({
    super.key,
    required this.latitude,
    required this.longitude,
    this.height = 160,
    this.borderRadius = 16,
    this.interactive = true,
  });

  final double latitude;
  final double longitude;
  final double height;
  final double borderRadius;
  final bool interactive;

  @override
  State<DonateMapPreview> createState() => _DonateMapPreviewState();
}

class _DonateMapPreviewState extends State<DonateMapPreview> {
  static const LatLng _defaultCenter = LatLng(31.9539, 35.9106);

  GoogleMapController? _mapController;

  bool get _hasLocation => widget.latitude != 0 || widget.longitude != 0;

  LatLng get _target => _hasLocation
      ? LatLng(widget.latitude, widget.longitude)
      : _defaultCenter;

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _onMapCreated(GoogleMapController mapController) async {
    _mapController = mapController;
    await mapController.animateCamera(
      CameraUpdate.newLatLngZoom(_target, _hasLocation ? 15 : 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _target,
                zoom: _hasLocation ? 15 : 12,
              ),
              onMapCreated: _onMapCreated,
              mapType: MapType.hybrid,
              markers: _hasLocation
                  ? {
                      Marker(
                        markerId: const MarkerId('request_location'),
                        position: _target,
                      ),
                    }
                  : const {},
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: false,
              rotateGesturesEnabled: false,
              scrollGesturesEnabled: widget.interactive,
              zoomGesturesEnabled: widget.interactive,
              tiltGesturesEnabled: false,
            ),
            if (!_hasLocation)
              Container(
                color: AppColors.surface,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.map_outlined,
                  color: AppColors.textMuted,
                  size: 36,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
