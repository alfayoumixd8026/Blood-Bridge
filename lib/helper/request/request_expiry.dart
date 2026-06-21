import '../../Screen/request/model/blood_request_model.dart';

class RequestExpiry {
  RequestExpiry._();

  static const activeDurationMonths = 7;

  static DateTime removalAtFrom(DateTime createdAt) {
    return DateTime(
      createdAt.year,
      createdAt.month + activeDurationMonths,
      createdAt.day,
      createdAt.hour,
      createdAt.minute,
      createdAt.second,
      createdAt.millisecond,
      createdAt.microsecond,
    );
  }

  static DateTime effectiveRemovalAt(BloodRequestModel request) {
    if (request.expiresAt != null) return request.expiresAt!;
    if (request.createdAt != null) {
      return removalAtFrom(request.createdAt!);
    }
    return DateTime.now();
  }

  static bool isDueForCleanup(BloodRequestModel request) {
    if (request.status != 'active') return false;
    if (request.createdAt == null) return false;
    return DateTime.now().isAfter(effectiveRemovalAt(request));
  }

  static bool isVisibleToDonors(BloodRequestModel request) {
    return request.status == 'active' && !isDueForCleanup(request);
  }

  static int? daysUntilRemoval(BloodRequestModel request) {
    if (request.status != 'active') return null;
    final removalAt = effectiveRemovalAt(request);
    final remaining = removalAt.difference(DateTime.now()).inDays;
    return remaining < 0 ? 0 : remaining;
  }
}
