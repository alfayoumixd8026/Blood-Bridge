import 'package:share_plus/share_plus.dart';

import '../../Screen/request/model/blood_request_model.dart';
import '../lang/dictionary_map.dart';

class RequestShareService {
  RequestShareService._();

  static Future<void> shareBloodRequest(BloodRequestModel request) async {
    final location = request.detailedAddress.isNotEmpty
        ? request.detailedAddress
        : request.locationAddress;

    final mapLinkLine = request.hasLocation
        ? '\n${'Share map link line'.lang.replaceAll('{mapLink}', _googleMapsUrl(request.latitude, request.longitude))}'
        : '';

    final message = 'Share blood request message'.lang
        .replaceAll('{bloodType}', request.bloodType)
        .replaceAll('{hospital}', request.hospitalName)
        .replaceAll('{location}', location.isEmpty ? '—' : location)
        .replaceAll('{mapLink}', mapLinkLine);

    await SharePlus.instance.share(ShareParams(text: message));
  }

  static String _googleMapsUrl(double latitude, double longitude) {
    return 'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
  }
}
