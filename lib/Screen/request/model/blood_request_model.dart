import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../helper/request/request_expiry.dart';

class BloodRequestModel {
  const BloodRequestModel({
    required this.id,
    required this.bloodType,
    required this.hospitalName,
    required this.distanceKm,
    required this.urgency,
    required this.requesterId,
    required this.patientName,
    required this.patientRelation,
    required this.latitude,
    required this.longitude,
    required this.locationAddress,
    this.detailedAddress = '',
    this.phoneNumber = '',
    this.additionalNotes = '',
    this.isCritical = false,
    this.status = 'active',
    this.createdAt,
    this.expiresAt,
  });

  final String id;
  final String bloodType;
  final String hospitalName;
  final double distanceKm;
  final String urgency;
  final String requesterId;
  final String patientName;
  final String patientRelation;
  final double latitude;
  final double longitude;
  final String locationAddress;
  final String detailedAddress;
  final String phoneNumber;
  final String additionalNotes;
  final bool isCritical;
  final String status;
  final DateTime? createdAt;
  final DateTime? expiresAt;

  bool get isForSelf => patientRelation == 'self';

  bool get hasLocation => latitude != 0 || longitude != 0;

  int? get daysUntilRemoval => RequestExpiry.daysUntilRemoval(this);

  DateTime? get removalAt {
    if (expiresAt != null) return expiresAt;
    if (createdAt != null) return RequestExpiry.removalAtFrom(createdAt!);
    return null;
  }

  BloodRequestModel copyWith({
    String? id,
    String? bloodType,
    String? hospitalName,
    double? distanceKm,
    String? urgency,
    String? requesterId,
    String? patientName,
    String? patientRelation,
    double? latitude,
    double? longitude,
    String? locationAddress,
    String? detailedAddress,
    String? phoneNumber,
    String? additionalNotes,
    bool? isCritical,
    String? status,
    DateTime? createdAt,
    DateTime? expiresAt,
  }) {
    return BloodRequestModel(
      id: id ?? this.id,
      bloodType: bloodType ?? this.bloodType,
      hospitalName: hospitalName ?? this.hospitalName,
      distanceKm: distanceKm ?? this.distanceKm,
      urgency: urgency ?? this.urgency,
      requesterId: requesterId ?? this.requesterId,
      patientName: patientName ?? this.patientName,
      patientRelation: patientRelation ?? this.patientRelation,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationAddress: locationAddress ?? this.locationAddress,
      detailedAddress: detailedAddress ?? this.detailedAddress,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      additionalNotes: additionalNotes ?? this.additionalNotes,
      isCritical: isCritical ?? this.isCritical,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  factory BloodRequestModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    final createdAtValue = data['createdAt'];
    final expiresAtValue = data['expiresAt'];

    return BloodRequestModel(
      id: id,
      bloodType: data['bloodType'] as String? ?? '',
      hospitalName: data['hospitalName'] as String? ?? '',
      distanceKm: (data['distanceKm'] as num?)?.toDouble() ?? 0,
      urgency: data['urgency'] as String? ?? 'NEEDED',
      requesterId: data['requesterId'] as String? ?? '',
      patientName: data['patientName'] as String? ?? '',
      patientRelation: data['patientRelation'] as String? ?? 'self',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      locationAddress: data['locationAddress'] as String? ?? '',
      detailedAddress: data['detailedAddress'] as String? ?? '',
      phoneNumber: data['phoneNumber'] as String? ?? '',
      additionalNotes: data['additionalNotes'] as String? ?? '',
      isCritical: data['isCritical'] as bool? ?? false,
      status: data['status'] as String? ?? 'active',
      createdAt: createdAtValue is Timestamp ? createdAtValue.toDate() : null,
      expiresAt: expiresAtValue is Timestamp ? expiresAtValue.toDate() : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    final now = DateTime.now();
    final removalAt = RequestExpiry.removalAtFrom(now);

    return {
      'bloodType': bloodType,
      'hospitalName': hospitalName,
      'distanceKm': distanceKm,
      'urgency': urgency,
      'requesterId': requesterId,
      'patientName': patientName,
      'patientRelation': patientRelation,
      'latitude': latitude,
      'longitude': longitude,
      'locationAddress': locationAddress,
      'detailedAddress': detailedAddress,
      'phoneNumber': phoneNumber,
      'additionalNotes': additionalNotes,
      'isCritical': isCritical,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(removalAt),
    };
  }

  Map<String, dynamic> toFirestoreUpdate() {
    return {
      'bloodType': bloodType,
      'hospitalName': hospitalName,
      'urgency': urgency,
      'patientName': patientName,
      'patientRelation': patientRelation,
      'latitude': latitude,
      'longitude': longitude,
      'locationAddress': locationAddress,
      'detailedAddress': detailedAddress,
      'phoneNumber': phoneNumber,
      'additionalNotes': additionalNotes,
      'isCritical': isCritical,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
