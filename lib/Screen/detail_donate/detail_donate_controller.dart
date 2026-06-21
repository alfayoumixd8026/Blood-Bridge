import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../helper/connectivity/connectivity_aware.dart';
import '../../helper/custom/app_snackbar.dart';
import '../../helper/donation/donation_cooldown.dart';
import '../../helper/firestore/current_user_loader.dart';
import '../../helper/notification/notification_repo.dart';
import '../auth/model/user_model.dart';
import '../home/home_controller.dart';
import '../profile/profile_controller.dart';
import '../request/model/blood_request_model.dart';
import 'donate_repo.dart';

class DetailDonateController extends GetxController with ConnectivityAware {
  DetailDonateController({required BloodRequestModel initialRequest})
      : request = initialRequest;

  final DonateRepo _donateRepo = DonateRepo();
  final NotificationRepo _notificationRepo = NotificationRepo();

  BloodRequestModel request;
  UserModel? donor;
  DonorEligibility? eligibility;
  bool isLoading = true;
  bool isSubmitting = false;
  bool hasApproved = false;

  bool get isCritical =>
      request.isCritical || request.urgency == 'CRITICAL';

  bool get canApproveDonation =>
      eligibility?.canApproveDonation == true && !hasApproved;

  bool get isInCooldown => eligibility?.isInCooldown == true;

  int? get daysUntilEligible => eligibility?.daysUntilEligible;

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

  String get caseDescription {
    if (request.additionalNotes.isNotEmpty) return request.additionalNotes;
    return '';
  }

  bool get hasCaseDescription => caseDescription.isNotEmpty;

  bool get hasRequesterPhone => request.phoneNumber.trim().isNotEmpty;

  String get requesterPhone => request.phoneNumber.trim();

  String get requestCode {
    final id = request.id.toUpperCase();
    final suffix = id.length > 8 ? id.substring(0, 8) : id;
    return 'REQ-$suffix';
  }

  @override
  void onInit() {
    super.onInit();
    _loadDonorState();
  }

  Future<void> _loadDonorState() async {
    isLoading = true;
    update();

    donor = _resolveDonorProfile();

    if (donor == null) {
      final result = await loadCurrentUserDocument();
      donor = result.user;
    }

    if (donor != null) {
      eligibility = await _donateRepo.getDonorEligibility(donor!.uid);
      hasApproved = await _donateRepo.hasApprovedDonation(
        requestId: request.id,
        donorId: donor!.uid,
      );
    }

    if (request.requesterId.isEmpty) {
      final requesterId = await _donateRepo.resolveRequesterId(request.id);
      if (requesterId.isNotEmpty) {
        request = request.copyWith(requesterId: requesterId);
      }
    }

    isLoading = false;
    update();
  }

  UserModel? _resolveDonorProfile() {
    if (Get.isRegistered<HomeController>()) {
      final homeUser = Get.find<HomeController>().user;
      if (homeUser != null) return homeUser;
    }
    return null;
  }

  Future<void> approveDonation() async {
    if (isSubmitting || hasApproved || !canApproveDonation) return;

    if (donor == null) {
      AppSnackbar.errorKey(
        titleKey: 'Donate details',
        messageKey: 'request_user_not_logged_in',
      );
      return;
    }

    isSubmitting = true;
    update();

    try {
      await _donateRepo.approveDonation(
        requestId: request.id,
        donor: donor!,
        requesterId: request.requesterId,
      );
      hasApproved = true;
      eligibility = DonationCooldown.evaluate(
        availableToDonate: false,
        lastDonationAt: DateTime.now(),
      );

      if (Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().refreshDonorEligibility();
      }
      if (Get.isRegistered<ProfileController>()) {
        await Get.find<ProfileController>().loadProfile(refresh: true);
      }

      try {
        final requesterId = request.requesterId.isNotEmpty
            ? request.requesterId
            : await _donateRepo.resolveRequesterId(request.id);

        if (requesterId.isNotEmpty) {
          await _notificationRepo.sendDonationApprovedNotification(
            requesterId: requesterId,
            requestId: request.id,
            donor: donor!,
            bloodType: request.bloodType,
            hospitalName: request.hospitalName,
          );
        }
      } catch (_) {}

      AppSnackbar.successKey(
        titleKey: 'Donate details',
        messageKey: 'Donation approved successfully',
      );
    } catch (error) {
      if (isNoInternetError(error)) {
        handleConnectivityError(error, onRetry: approveDonation);
        return;
      }
      final messageKey = error is String ? error : 'auth_error_firestore';
      AppSnackbar.errorKey(
        titleKey: 'Donate details',
        messageKey: messageKey,
      );
    } finally {
      isSubmitting = false;
      update();
    }
  }

  Future<void> callRequester() async {
    if (!hasRequesterPhone) {
      AppSnackbar.errorKey(
        titleKey: 'Contact requester',
        messageKey: 'Requester phone unavailable',
      );
      return;
    }

    final uri = Uri(scheme: 'tel', path: requesterPhone.replaceAll(' ', ''));
    final launched = await launchUrl(uri);

    if (!launched) {
      AppSnackbar.errorKey(
        titleKey: 'Contact requester',
        messageKey: 'Could not open phone app',
      );
    }
  }

  Future<void> openInMaps() async {
    if (!request.hasLocation) {
      AppSnackbar.errorKey(
        titleKey: 'Hospital Location',
        messageKey: 'Location unavailable',
      );
      return;
    }

    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${request.latitude},${request.longitude}',
    );

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      AppSnackbar.errorKey(
        titleKey: 'Hospital Location',
        messageKey: 'Could not open maps',
      );
    }
  }
}
