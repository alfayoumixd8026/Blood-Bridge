import 'dart:math';

class DistanceUtil {
  DistanceUtil._();

  static double kmBetween({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(toLat - fromLat);
    final dLng = _degToRad(toLng - fromLng);
    final lat1 = _degToRad(fromLat);
    final lat2 = _degToRad(toLat);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return double.parse((earthRadiusKm * c).toStringAsFixed(1));
  }

  static double _degToRad(double value) => value * pi / 180;
}
