class DonorHistoryItem {
  const DonorHistoryItem({
    required this.requestId,
    required this.hospitalName,
    required this.bloodType,
    required this.approvedAt,
  });

  final String requestId;
  final String hospitalName;
  final String bloodType;
  final DateTime? approvedAt;
}
