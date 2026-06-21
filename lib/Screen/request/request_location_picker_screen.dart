import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../constant/app_colors.dart';
import '../../helper/lang/dictionary_map.dart';
import '../../helper/location/location_service.dart';
import '../../helper/location/request_location_model.dart';

class RequestLocationPickerScreen extends StatefulWidget {
  const RequestLocationPickerScreen({super.key, this.initialLocation});

  final RequestLocationModel? initialLocation;

  @override
  State<RequestLocationPickerScreen> createState() =>
      _RequestLocationPickerScreenState();
}

class _RequestLocationPickerScreenState extends State<RequestLocationPickerScreen> {
  static const LatLng _defaultCenter = LatLng(31.9539, 35.9106);

  final LocationService _locationService = LocationService();

  GoogleMapController? _mapController;
  late LatLng _pickedPosition;
  String _address = '';
  bool _isResolvingAddress = false;
  bool _isLoadingGps = false;
  Timer? _addressDebounce;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialLocation;
    _pickedPosition = initial == null
        ? _defaultCenter
        : LatLng(initial.latitude, initial.longitude);
    _address = initial?.address ?? '';
    unawaited(_bootstrapLocation());
  }

  @override
  void dispose() {
    _addressDebounce?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _bootstrapLocation() async {
    if (widget.initialLocation != null) {
      unawaited(_resolveAddress(_pickedPosition));
      return;
    }

    setState(() => _isLoadingGps = true);
    try {
      final current = await _locationService.getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _pickedPosition = LatLng(current.latitude, current.longitude);
        _address = current.address;
      });
      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_pickedPosition, 17),
      );
    } catch (_) {
      if (!mounted) return;
      unawaited(_resolveAddress(_pickedPosition));
    } finally {
      if (mounted) setState(() => _isLoadingGps = false);
    }
  }

  Future<void> _resolveAddress(LatLng position) async {
    setState(() => _isResolvingAddress = true);

    try {
      final location = await _locationService.locationAt(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      if (!mounted) return;
      setState(() => _address = location.address);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _address =
            '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}',
      );
    } finally {
      if (mounted) setState(() => _isResolvingAddress = false);
    }
  }

  void _scheduleAddressResolve(LatLng position) {
    _addressDebounce?.cancel();
    _addressDebounce = Timer(const Duration(milliseconds: 450), () {
      unawaited(_resolveAddress(position));
    });
  }

  Future<void> _onMapCreated(GoogleMapController controller) async {
    _mapController = controller;
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(_pickedPosition, 17),
    );
  }

  void _onCameraMove(CameraPosition position) {
    _pickedPosition = position.target;
  }

  void _onCameraIdle() {
    _scheduleAddressResolve(_pickedPosition);
  }

  Future<void> _centerOnCurrentLocation() async {
    setState(() => _isLoadingGps = true);
    try {
      final current = await _locationService.getCurrentLocation();
      if (!mounted) return;

      _pickedPosition = LatLng(current.latitude, current.longitude);
      setState(() => _address = current.address);

      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_pickedPosition, 17),
      );
    } catch (error) {
      if (!mounted) return;
      final messageKey = error is String ? error : 'location_fetch_failed';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(messageKey.lang)),
      );
    } finally {
      if (mounted) setState(() => _isLoadingGps = false);
    }
  }

  void _confirmLocation() {
    Get.back(
      result: RequestLocationModel(
        latitude: _pickedPosition.latitude,
        longitude: _pickedPosition.longitude,
        address: _address.isEmpty
            ? _pickedPosition.latitude.toStringAsFixed(4)
            : _address,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _pickedPosition,
              zoom: 17,
            ),
            onMapCreated: _onMapCreated,
            onCameraMove: _onCameraMove,
            onCameraIdle: _onCameraIdle,
            mapType: MapType.hybrid,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
          ),
          IgnorePointer(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: 46,
                    color: AppColors.primary,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: topPadding + 8,
            left: 16,
            right: 16,
            child: Row(
              children: [
                _CircleButton(
                  icon: Icons.close_rounded,
                  onPressed: Get.back,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A000000),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      'Move map to pick location'.lang,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isLoadingGps || _isResolvingAddress)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                minHeight: 2,
                color: AppColors.primary,
                backgroundColor: Colors.transparent,
              ),
            ),
          Positioned(
            left: 16,
            bottom: 170 + bottomPadding,
            child: _CircleButton(
              icon: Icons.my_location_rounded,
              onPressed: _isLoadingGps ? null : _centerOnCurrentLocation,
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16 + bottomPadding,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.primary,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Request location'.lang,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _address.isEmpty
                                  ? 'Location unavailable'.lang
                                  : _address,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: _confirmLocation,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Confirm location'.lang,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      shadowColor: const Color(0x33000000),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            color: onPressed == null ? AppColors.textMuted : AppColors.primary,
            size: 22,
          ),
        ),
      ),
    );
  }
}
