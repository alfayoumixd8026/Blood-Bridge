import 'notification_types.dart';

class NotificationPayload {
  const NotificationPayload({
    required this.type,
    required this.requestId,
    this.donorId,
    this.donorName,
    this.donorBloodType,
    this.bloodType,
    this.hospitalName,
  });

  final String type;
  final String requestId;
  final String? donorId;
  final String? donorName;
  final String? donorBloodType;
  final String? bloodType;
  final String? hospitalName;

  factory NotificationPayload.fromMap(Map<String, dynamic> data) {
    final payload = data['payload'];
    final payloadMap = payload is Map<String, dynamic> ? payload : <String, dynamic>{};

    return NotificationPayload(
      type: data['type'] as String? ?? payloadMap['type'] as String? ?? '',
      requestId: payloadMap['requestId'] as String? ?? '',
      donorId: payloadMap['donorId'] as String?,
      donorName: payloadMap['donorName'] as String?,
      donorBloodType: payloadMap['donorBloodType'] as String?,
      bloodType: payloadMap['bloodType'] as String?,
      hospitalName: payloadMap['hospitalName'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'requestId': requestId,
      if (donorId != null) 'donorId': donorId,
      if (donorName != null) 'donorName': donorName,
      if (donorBloodType != null) 'donorBloodType': donorBloodType,
      if (bloodType != null) 'bloodType': bloodType,
      if (hospitalName != null) 'hospitalName': hospitalName,
    };
  }

  bool get isDonationApproved => type == NotificationTypes.donationApproved;

  bool get isNewCompatibleRequest =>
      type == NotificationTypes.newCompatibleRequest;
}
