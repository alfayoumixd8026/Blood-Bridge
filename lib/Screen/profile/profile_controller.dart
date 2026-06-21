import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../auth/model/user_model.dart';
import '../detail_donate/donate_repo.dart';
import '../home/home_controller.dart';
import '../../helper/connectivity/connectivity_aware.dart';
import '../../helper/custom/app_snackbar.dart';
import '../../helper/donation/donation_cooldown.dart';
import '../../helper/image/profile_image_service.dart';
import '../../helper/text/initials_util.dart';
import '../../helper/storge/profile_image_storage.dart';
import 'history/profile_history_repo.dart';
import 'profile_repo.dart';

class ProfileController extends GetxController with ConnectivityAware {
  final ProfileRepo _profileRepo = ProfileRepo();
  final ProfileHistoryRepo _historyRepo = ProfileHistoryRepo();
  final ProfileImageStorage _profileImageStorage = ProfileImageStorage();
  final ProfileImageService _profileImageService = ProfileImageService();
  final DonateRepo _donateRepo = DonateRepo();

  UserModel? user;
  String? profileImageUrl;
  bool availableToDonate = true;
  DonorEligibility? donorEligibility;
  bool isLoading = true;
  bool isRefreshing = false;
  bool isUpdatingAvailability = false;
  bool isUploadingProfileImage = false;
  int requestHistoryCount = 0;
  int donationHistoryCount = 0;

  String get userInitials => InitialsUtil.fromName(user?.fullName);

  String get displayName {
    final name = user?.fullName.trim() ?? '';
    return name.isEmpty ? 'User' : name;
  }

  String get bloodTypeLabel {
    final type = user?.bloodType.trim() ?? '';
    return type.isEmpty ? '--' : type;
  }

  String get locationLabel => user?.city.trim() ?? '';

  String get phoneLabel {
    final phone = user?.phoneNumber.trim() ?? '';
    return phone.isEmpty ? '--' : phone;
  }

  String get availabilitySubtitleKey {
    if (donorEligibility?.isInCooldown == true &&
        donorEligibility?.daysUntilEligible != null) {
      return 'Donation cooldown profile hint';
    }
    return availableToDonate
        ? 'Visible to nearby hospitals'
        : 'Hidden from hospitals';
  }

  String get availabilitySubtitleArgs =>
      '${donorEligibility?.daysUntilEligible ?? 0}';

  bool get canEnableAvailability =>
      donorEligibility?.canEnableAvailability ?? true;

  bool get hasProfileImage =>
      profileImageUrl != null && profileImageUrl!.trim().isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile({bool refresh = false}) async {
    if (refresh) {
      isRefreshing = true;
    } else {
      isLoading = true;
    }
    update();

    try {
      user = await _profileRepo.getCurrentUser();

      if (user != null) {
        await _profileRepo.ensureProfileImageField(user!.uid);
        await _syncProfileImage(user!);

        if (Get.isRegistered<HomeController>()) {
          Get.find<HomeController>().syncUser(user!);
        }

        final results = await Future.wait([
          _donateRepo.getDonorEligibility(user!.uid),
          _historyRepo.getRequesterHistory(user!.uid),
          _historyRepo.getDonorHistory(user!.uid),
        ]);

        donorEligibility = results[0] as DonorEligibility;
        availableToDonate = donorEligibility!.availableToDonate;
        requestHistoryCount = (results[1] as List).length;
        donationHistoryCount = (results[2] as List).length;
      } else {
        profileImageUrl = null;
        donorEligibility = null;
        requestHistoryCount = 0;
        donationHistoryCount = 0;
      }
    } catch (error) {
      handleConnectivityError(
        error,
        onRetry: () => loadProfile(refresh: refresh),
      );
    } finally {
      isLoading = false;
      isRefreshing = false;
      update();
    }
  }

  void applyUserUpdate(UserModel updated) {
    user = updated;
    update();
    loadProfile(refresh: true);
  }

  Future<void> toggleAvailability(bool value) async {
    if (user == null || isUpdatingAvailability) return;

    if (value && !canEnableAvailability) {
      AppSnackbar.errorKey(
        titleKey: 'Available to Donate',
        messageKey: 'donation_cooldown_enable_blocked',
      );
      return;
    }

    isUpdatingAvailability = true;
    update();

    try {
      await _profileRepo.setAvailability(user!.uid, value);
      availableToDonate = value;
      donorEligibility = DonationCooldown.evaluate(
        availableToDonate: value,
        lastDonationAt: donorEligibility?.lastDonationAt,
      );

      if (Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().refreshDonorEligibility();
      }
    } catch (error) {
      availableToDonate = !value;
      handleConnectivityError(error, onRetry: () => toggleAvailability(value));
    } finally {
      isUpdatingAvailability = false;
      update();
    }
  }

  Future<void> pickAndUploadProfileImage() async {
    if (user == null || isUploadingProfileImage) return;

    isUploadingProfileImage = true;
    update();

    try {
      final imageUrl = await _profileImageService.pickAndUploadProfileImage(
        user!.uid,
      );
      if (imageUrl == null) return;

      await _profileRepo.updateProfileImageUrl(
        userId: user!.uid,
        imageUrl: imageUrl,
      );
      await _profileImageStorage.saveImageUrl(
        userId: user!.uid,
        imageUrl: imageUrl,
      );

      profileImageUrl = imageUrl;
      user = user!.copyWith(profileImageUrl: imageUrl);

      final refreshedUser = await _profileRepo.getCurrentUser();
      if (refreshedUser != null) {
        user = refreshedUser.copyWith(profileImageUrl: imageUrl);
      }

      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().syncUser(user!);
      }

      AppSnackbar.successKey(
        titleKey: 'Success',
        messageKey: 'Profile photo updated',
      );
    } on ProfileImageException catch (error) {
      AppSnackbar.errorKey(
        titleKey: 'Edit Profile',
        messageKey: error.messageKey,
      );
    } on FirebaseException catch (e) {
      AppSnackbar.errorKey(
        titleKey: 'Edit Profile',
        messageKey: e.code == 'permission-denied'
            ? 'auth_error_firestore_permission'
            : 'profile_image_upload_failed',
      );
    } catch (_) {
      AppSnackbar.errorKey(
        titleKey: 'Edit Profile',
        messageKey: 'profile_image_upload_failed',
      );
    } finally {
      isUploadingProfileImage = false;
      update();
    }
  }

  Future<void> _syncProfileImage(UserModel currentUser) async {
    profileImageUrl =
        await _profileImageStorage.readImageUrl(currentUser.uid);

    final remoteUrl = currentUser.profileImageUrl.trim();
    if (remoteUrl.isNotEmpty) {
      profileImageUrl = remoteUrl;
      await _profileImageStorage.saveImageUrl(
        userId: currentUser.uid,
        imageUrl: remoteUrl,
      );
      return;
    }

    if (profileImageUrl == null || profileImageUrl!.isEmpty) {
      profileImageUrl = null;
    }
  }
}
