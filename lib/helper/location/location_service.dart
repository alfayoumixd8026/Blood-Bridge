import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import 'request_location_model.dart';

class LocationService {
  Future<RequestLocationModel> getCurrentLocation() async {
    final permission = await _ensurePermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw 'location_permission_denied';
    }

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw 'location_service_disabled';
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );

    final address = await _resolveAddress(
      latitude: position.latitude,
      longitude: position.longitude,
    );

    return RequestLocationModel(
      latitude: position.latitude,
      longitude: position.longitude,
      address: address,
    );
  }

  Future<RequestLocationModel> locationAt({
    required double latitude,
    required double longitude,
  }) async {
    final address = await _resolveAddress(
      latitude: latitude,
      longitude: longitude,
    );

    return RequestLocationModel(
      latitude: latitude,
      longitude: longitude,
      address: address,
    );
  }

  Future<LocationPermission> _ensurePermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission;
  }

  Future<String> _resolveAddress({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) return _coordsLabel(latitude, longitude);

      final place = placemarks.first;
      final parts = <String>[
        if (place.street?.trim().isNotEmpty == true) place.street!.trim(),
        if (place.subLocality?.trim().isNotEmpty == true)
          place.subLocality!.trim(),
        if (place.locality?.trim().isNotEmpty == true) place.locality!.trim(),
        if (place.administrativeArea?.trim().isNotEmpty == true)
          place.administrativeArea!.trim(),
      ];

      if (parts.isEmpty) return _coordsLabel(latitude, longitude);
      return parts.join(', ');
    } catch (_) {
      return _coordsLabel(latitude, longitude);
    }
  }

  String _coordsLabel(double latitude, double longitude) {
    return '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
  }
}
