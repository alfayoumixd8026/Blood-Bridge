import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../helper/connectivity/connectivity_aware.dart';
import '../../helper/custom/app_snackbar.dart';
import '../auth/model/user_model.dart';
import '../home/home_controller.dart';
import '../request/model/blood_request_model.dart';
import 'my_request_repo.dart';

class MyRequestController extends GetxController with ConnectivityAware {
  static const contentId = 'my_requests_content';
  static const deleteDialogId = 'delete_request_dialog';

  final MyRequestRepo _myRequestRepo = MyRequestRepo();

  bool isLoading = true;
  bool isRefreshing = false;
  bool isLoadingMore = false;
  bool isDeleting = false;
  bool hasMore = false;
  UserModel? user;
  List<BloodRequestModel> myRequests = [];
  DocumentSnapshot<Map<String, dynamic>>? _lastDocument;

  String get emptyMessageKey => 'No requests found';

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  static Future<void> syncAfterRequestChanged() async {
    if (Get.isRegistered<MyRequestController>()) {
      await Get.find<MyRequestController>().refreshData();
      return;
    }

    if (!Get.isRegistered<HomeController>()) return;

    final homeController = Get.find<HomeController>();
    final user = homeController.user;
    if (user == null) {
      homeController.updateRequestBadge(0);
      return;
    }

    try {
      final requests = await MyRequestRepo().getMyRequests(user.uid);
      homeController.updateRequestBadge(requests.length);
    } catch (_) {
      homeController.updateRequestBadge(0);
    }
  }

  Future<void> loadData() async {
    isLoading = true;
    update([contentId]);

    user = await _myRequestRepo.getCurrentUser();
    await _reloadFirstPage();

    isLoading = false;
    update([contentId]);
  }

  Future<void> refreshData() async {
    if (isRefreshing) return;

    isRefreshing = true;
    update([contentId]);

    try {
      user = await _myRequestRepo.getCurrentUser();
      await _reloadFirstPage();
    } finally {
      isRefreshing = false;
      update([contentId]);
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore || user == null || _lastDocument == null) {
      return;
    }

    isLoadingMore = true;
    update([contentId]);

    try {
      final page = await _myRequestRepo.getMyRequestsPage(
        user!.uid,
        startAfter: _lastDocument,
      );
      final moreRequests = await _attachDistances(page.requests);
      myRequests = [...myRequests, ...moreRequests];
      hasMore = page.hasMore;
      _lastDocument = page.lastDocument;
    } catch (error) {
      final messageKey = error is String ? error : 'auth_error_firestore';
      AppSnackbar.errorKey(
        titleKey: 'My Requests',
        messageKey: messageKey,
      );
    } finally {
      isLoadingMore = false;
      update([contentId]);
    }
  }

  Future<void> _reloadFirstPage() async {
    if (user == null) {
      myRequests = [];
      hasMore = false;
      _lastDocument = null;
      _syncHomeBadge();
      return;
    }

    try {
      try {
        await _myRequestRepo.cleanupOutdatedRequestsForUser(user!.uid);
      } catch (_) {
        // Best-effort cleanup; still load the user's active requests.
      }
      final page = await _myRequestRepo.getMyRequestsPage(user!.uid);
      myRequests = await _attachDistances(page.requests);
      hasMore = page.hasMore;
      _lastDocument = page.lastDocument;
      _syncHomeBadge();
    } catch (error) {
      myRequests = [];
      hasMore = false;
      _lastDocument = null;
      _syncHomeBadge();

      if (isNoInternetError(error)) {
        handleConnectivityError(error, onRetry: _reloadFirstPage);
        return;
      }

      final messageKey = error is String ? error : 'auth_error_firestore';
      AppSnackbar.errorKey(
        titleKey: 'My Requests',
        messageKey: messageKey,
      );
    }
  }

  Future<void> confirmDeleteRequest(
    String requestId, {
    required VoidCallback closeDialog,
  }) async {
    if (isDeleting) return;

    isDeleting = true;
    update([deleteDialogId]);

    final success = await deleteRequest(requestId);

    isDeleting = false;
    update([deleteDialogId]);

    if (success) {
      closeDialog();
    }
  }

  void cancelDeleteDialog(VoidCallback closeDialog) {
    if (isDeleting) return;
    closeDialog();
  }

  Future<bool> deleteRequest(String requestId) async {
    final previousRequests = List<BloodRequestModel>.from(myRequests);
    final previousHasMore = hasMore;
    final previousLastDocument = _lastDocument;

    myRequests =
        myRequests.where((request) => request.id != requestId).toList();
    _syncHomeBadge();
    update([contentId]);

    try {
      await _myRequestRepo.deleteBloodRequest(requestId);

      AppSnackbar.successKey(
        titleKey: 'My Requests',
        messageKey: 'Request deleted successfully',
      );
      return true;
    } catch (error) {
      myRequests = previousRequests;
      hasMore = previousHasMore;
      _lastDocument = previousLastDocument;
      _syncHomeBadge();
      update([contentId]);

      if (isNoInternetError(error)) {
        handleConnectivityError(error, onRetry: () => deleteRequest(requestId));
        return false;
      }

      final messageKey = error is String
          ? (error == 'auth_error_firestore_permission'
              ? 'Request delete failed'
              : error)
          : 'auth_error_firestore';
      AppSnackbar.errorKey(
        titleKey: 'My Requests',
        messageKey: messageKey,
      );
      return false;
    }
  }

  Future<List<BloodRequestModel>> _attachDistances(
    List<BloodRequestModel> requests,
  ) async {
    return requests;
  }

  void _syncHomeBadge() {
    if (!Get.isRegistered<HomeController>()) return;
    Get.find<HomeController>().updateRequestBadge(myRequests.length);
  }

  void goBackToFeed() {
    if (!Get.isRegistered<HomeController>()) return;
    Get.find<HomeController>().setNavIndex(0);
  }
}
