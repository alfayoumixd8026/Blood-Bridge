import 'package:cloud_firestore/cloud_firestore.dart';

class DonationApprovalModel {
  const DonationApprovalModel({
    required this.id,
    required this.requestId,
    required this.donorId,
    required this.donorName,
    required this.donorPhone,
    required this.donorBloodType,
    required this.status,
    this.approvedAt,
  });

  final String id;
  final String requestId;
  final String donorId;
  final String donorName;
  final String donorPhone;
  final String donorBloodType;
  final String status;
  final DateTime? approvedAt;

  bool get isApproved => status == 'approved';

  bool get hasPhone => donorPhone.trim().isNotEmpty;

  factory DonationApprovalModel.fromFirestore({
    required String id,
    required String requestId,
    required Map<String, dynamic> data,
  }) {
    final approvedAtValue = data['approvedAt'] ?? data['createdAt'];

    return DonationApprovalModel(
      id: id,
      requestId: requestId,
      donorId: data['donorId'] as String? ?? id,
      donorName: data['donorName'] as String? ?? '',
      donorPhone: data['donorPhone'] as String? ?? '',
      donorBloodType: data['donorBloodType'] as String? ?? '',
      status: data['status'] as String? ?? 'pending',
      approvedAt: approvedAtValue is Timestamp ? approvedAtValue.toDate() : null,
    );
  }
}
