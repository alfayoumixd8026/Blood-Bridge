import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../helper/blood_compatibility.dart';
import '../../helper/connectivity/connectivity_aware.dart';
import '../../helper/custom/app_snackbar.dart';
import '../../helper/location/distance_util.dart';
import '../../helper/notification/notification_service.dart';
import '../auth/model/user_model.dart';
import '../my_request/my_request_controller.dart';
import '../my_request/my_request_repo.dart';
import '../profile/profile_controller.dart';
import '../detail_donate/donate_repo.dart';
import '../../helper/donation/donation_cooldown.dart';
import '../../helper/text/initials_util.dart';
import '../request/model/blood_request_model.dart';
import 'home_repo.dart';

class HomeController extends GetxController with ConnectivityAware {
  final HomeRepo _homeRepo = HomeRepo();
  final MyRequestRepo _myRequestRepo = MyRequestRepo();
  final DonateRepo _donateRepo = DonateRepo();

  bool isLoading = true;
  bool isRefreshing = false;
  int navIndex = 0;
  int requestBadgeCount = 0;
  UserModel? user;
  DonorEligibility? donorEligibility;
  List<BloodRequestModel> feedRequests = [];
  StreamSubscription<List<BloodRequestModel>>? _feedSub;

  String get userFirstName {
    final fullName = user?.fullName.trim() ?? '';
    if (fullName.isEmpty) return 'User';
    return fullName.split(' ').first;
  }

  String get userInitials => InitialsUtil.fromName(user?.fullName);

  String? get profileImageUrl {
    final url = user?.profileImageUrl.trim();
    if (url == null || url.isEmpty) return null;
    return url;
  }

  bool get hasProfileImage => profileImageUrl != null;

  bool get hasBloodType => user?.bloodType.isNotEmpty == true;

  List<String> get compatibleDonationTypes {
    if (!hasBloodType) return [];
    return BloodCompatibility.compatibleRequestTypes(user!.bloodType);
  }

  bool get isUniversalDonor =>
      compatibleDonationTypes.length == UserModel.bloodTypes.length;

  String get feedEmptyMessageKey {
    if (!hasBloodType) return 'Complete blood type profile';
    return 'No compatible requests';
  }

  int get nearbyRequestCount => feedRequests.length;

  int get criticalRequestCount => feedRequests
      .where((request) => request.isCritical || request.urgency == 'CRITICAL')
      .length;

  int get compatibleTypeCount => compatibleDonationTypes.length;

  bool get canDonateNow => donorEligibility?.canApproveDonation ?? false;

  int? get daysUntilDonationAllowed => donorEligibility?.daysUntilEligible;

  void openRequestTab() => setNavIndex(1);

  void openMyRequestsTab() => setNavIndex(2);

  @override
  void onInit() {
    super.onInit();
    loadHomeData();
  }

  @override
  void onClose() {
    _feedSub?.cancel();
    unawaited(NotificationService.instance.stop());
    super.onClose();
  }

  Future<void> loadHomeData() async {
    isLoading = true;
    update();

    try {
      final userLoad = await _homeRepo.getCurrentUser();
      user = userLoad.user;
      if (userLoad.errorKey != null) {
        AppSnackbar.errorKey(
          titleKey: 'Blood Bridge',
          messageKey: userLoad.errorKey!,
        );
      }

      _bindFeedStream();
      if (user != null) {
        try {
          await _myRequestRepo.cleanupOutdatedRequestsForUser(user!.uid);
        } catch (error) {
          if (isNoInternetError(error)) {
            handleConnectivityError(error, onRetry: loadHomeData);
          }
        }
      }
      await _loadRequestBadge();
      await refreshDonorEligibility();

      if (user != null) {
        await NotificationService.instance.startForUser(user!.uid);
      }
    } catch (error) {
      handleConnectivityError(error, onRetry: loadHomeData);
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> refreshData() async {
    if (isRefreshing) return;

    isRefreshing = true;
    update();

    try {
      final userLoad = await _homeRepo.getCurrentUser();
      user = userLoad.user;
      await Future.wait([
        _reloadFeedOnce(),
        _loadRequestBadge(),
        refreshDonorEligibility(),
      ]);
      _bindFeedStream();
    } catch (error) {
      handleConnectivityError(error, onRetry: refreshData);
    } finally {
      isRefreshing = false;
      update();
    }
  }

  Future<void> _reloadFeedOnce() async {
    if (user == null || !hasBloodType) {
      feedRequests = [];
      return;
    }

    double? userLat;
    double? userLng;

    try {
      final requests = await _homeRepo.getRequestsForDonor(
        user!.bloodType,
        excludeRequesterId: user!.uid,
      );
      feedRequests = _sortFeedRequests(
        _attachDistances(requests, userLat, userLng),
      );
    } catch (error) {
      feedRequests = [];
      if (isNoInternetError(error)) {
        handleConnectivityError(error, onRetry: _reloadFeedOnce);
        return;
      }
      final messageKey = error is String ? error : 'auth_error_firestore';
      AppSnackbar.errorKey(
        titleKey: 'Blood Bridge',
        messageKey: messageKey,
      );
    }
  }

  Future<void> refreshFeed() async {
    _bindFeedStream();
    update();
  }

  void updateRequestBadge(int count) {
    if (requestBadgeCount == count) return;
    requestBadgeCount = count;
    update();
  }

  Future<void> refreshDonorEligibility() async {
    if (user == null) {
      donorEligibility = null;
      update();
      return;
    }

    try {
      donorEligibility = await _donateRepo.getDonorEligibility(user!.uid);
    } catch (_) {
      donorEligibility = DonationCooldown.evaluate(availableToDonate: true);
    }
    update();
  }

  Future<void> _loadRequestBadge() async {
    if (user == null) {
      requestBadgeCount = 0;
      return;
    }

    try {
      final requests = await _myRequestRepo.getMyRequests(user!.uid);
      requestBadgeCount = requests.length;
    } catch (_) {
      requestBadgeCount = 0;
    }
  }

  void _bindFeedStream() {
    _feedSub?.cancel();

    if (user == null || !hasBloodType) {
      feedRequests = [];
      return;
    }

    _feedSub = _homeRepo
        .watchRequestsForDonor(
          user!.bloodType,
          excludeRequesterId: user!.uid,
        )
        .listen(
      (requests) async {
        double? userLat;
        double? userLng;

        feedRequests = _sortFeedRequests(
          _attachDistances(requests, userLat, userLng),
        );

        if (user != null) {
          await NotificationService.instance.handleFeedUpdates(
            requests: feedRequests,
            currentUserId: user!.uid,
          );
        }

        update();
      },
      onError: (error) {
        feedRequests = [];
        update();

        if (isNoInternetError(error)) {
          handleConnectivityError(error, onRetry: refreshFeed);
          return;
        }

        final messageKey = error is String ? error : 'auth_error_firestore';
        AppSnackbar.errorKey(
          titleKey: 'Blood Bridge',
          messageKey: messageKey,
        );
      },
    );
  }

  List<BloodRequestModel> _attachDistances(
    List<BloodRequestModel> requests,
    double? userLat,
    double? userLng,
  ) {
    if (userLat == null || userLng == null) return requests;

    return requests
        .map(
          (request) => request.hasLocation
              ? request.copyWith(
                  distanceKm: DistanceUtil.kmBetween(
                    fromLat: userLat,
                    fromLng: userLng,
                    toLat: request.latitude,
                    toLng: request.longitude,
                  ),
                )
              : request,
        )
        .toList();
  }

  List<BloodRequestModel> _sortFeedRequests(List<BloodRequestModel> requests) {
    final sorted = List<BloodRequestModel>.from(requests);
    sorted.sort((a, b) {
      final aCritical = a.isCritical || a.urgency == 'CRITICAL';
      final bCritical = b.isCritical || b.urgency == 'CRITICAL';
      if (aCritical != bCritical) return aCritical ? -1 : 1;

      final aDistance = a.distanceKm;
      final bDistance = b.distanceKm;
      if (aDistance > 0 && bDistance > 0) {
        return aDistance.compareTo(bDistance);
      }
      if (aDistance > 0) return -1;
      if (bDistance > 0) return 1;
      return 0;
    });
    return sorted;
  }

  void syncUser(UserModel updated) {
    user = updated;
    _bindFeedStream();
    update();
  }

  void setNavIndex(int index) {
    if (navIndex == index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    navIndex = index;
    update();

    if (index == 2 && Get.isRegistered<MyRequestController>()) {
      Get.find<MyRequestController>().refreshData();
    }

    if (index == 3 && Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().loadProfile();
    }
  }
}
