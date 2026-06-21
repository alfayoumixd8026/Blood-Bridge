import 'dart:async';

import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../helper/custom/app_snackbar.dart';
import '../request/model/blood_request_model.dart';
import 'model/donation_approval_model.dart';
import 'my_request_repo.dart';

class DetailMyRequestController extends GetxController {
  DetailMyRequestController({required BloodRequestModel initialRequest})
      : request = initialRequest;

  final MyRequestRepo _myRequestRepo = MyRequestRepo();

  BloodRequestModel request;
  List<DonationApprovalModel> approvedDonors = [];
  bool isLoadingDonors = true;

  StreamSubscription<List<DonationApprovalModel>>? _donorsSub;

  String get patientLabel {
    if (request.isForSelf) return 'For myself';
    return request.patientName.isEmpty
        ? 'For family member'
        : request.patientName;
  }

  String get locationLabel {
    if (request.detailedAddress.isNotEmpty) return request.detailedAddress;
    if (request.locationAddress.isNotEmpty) return request.locationAddress;
    return '';
  }

  bool get hasLocationLabel => locationLabel.isNotEmpty;

  bool get isCritical =>
      request.isCritical || request.urgency == 'CRITICAL';

  @override
  void onInit() {
    super.onInit();
    _bindApprovedDonorsStream();
    _refreshRequest();
  }

  @override
  void onClose() {
    _donorsSub?.cancel();
    super.onClose();
  }

  Future<void> _refreshRequest() async {
    try {
      final latest = await _myRequestRepo.getRequestById(request.id);
      if (latest != null) {
        request = latest.copyWith(distanceKm: request.distanceKm);
        update();
      }
    } catch (_) {}
  }

  void _bindApprovedDonorsStream() {
    _donorsSub?.cancel();

    _donorsSub = _myRequestRepo.watchApprovedDonations(request.id).listen(
      (donors) {
        approvedDonors = donors;
        isLoadingDonors = false;
        update();
      },
      onError: (_) {
        approvedDonors = [];
        isLoadingDonors = false;
        update();
      },
    );
  }

  Future<void> contactDonor(DonationApprovalModel donor) async {
    if (!donor.hasPhone) {
      AppSnackbar.errorKey(
        titleKey: 'Contact donor',
        messageKey: 'Donor phone unavailable',
      );
      return;
    }

    final uri = Uri(scheme: 'tel', path: donor.donorPhone.replaceAll(' ', ''));
    final launched = await launchUrl(uri);

    if (!launched) {
      AppSnackbar.errorKey(
        titleKey: 'Contact donor',
        messageKey: 'Could not open phone app',
      );
    }
  }

  String formatApprovedDate(DateTime? date) {
    if (date == null) return '-';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}
