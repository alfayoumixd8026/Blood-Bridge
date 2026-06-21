import '../../../request/model/blood_request_model.dart';

class RequesterHistoryItem {
  const RequesterHistoryItem({
    required this.request,
    required this.approvedDonorsCount,
  });

  final BloodRequestModel request;
  final int approvedDonorsCount;

  bool get hasApprovedDonors => approvedDonorsCount > 0;
}
