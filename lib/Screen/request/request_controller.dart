import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../auth/model/user_model.dart';
import '../../helper/connectivity/connectivity_aware.dart';
import '../../helper/custom/app_snackbar.dart';
import '../../helper/location/location_service.dart';
import '../../helper/location/request_location_model.dart';
import '../../helper/validation/auth_validation.dart';
import '../home/home_controller.dart';
import '../my_request/my_request_controller.dart';
import 'model/blood_request_model.dart';
import 'request_location_picker_screen.dart';
import 'request_repo.dart';

class RequestController extends GetxController with ConnectivityAware {
  RequestController({this.editingRequestId, this.initialRequest});

  final String? editingRequestId;
  final BloodRequestModel? initialRequest;
  final RequestRepo _requestRepo = RequestRepo();
  final LocationService _locationService = LocationService();

  final TextEditingController patientNameController = TextEditingController();
  final TextEditingController hospitalController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  late final PhoneController phoneController;

  bool isLoading = true;
  bool isForSelf = true;
  String? selectedBloodType;
  String? selectedUrgency;
  bool isCritical = false;
  bool isSubmitting = false;
  bool isLoadingLocation = false;
  String? locationErrorKey;
  RequestLocationModel? location;
  UserModel? user;
  bool _isClosed = false;

  bool get isEditMode => editingRequestId != null;

  String get screenTitleKey => isEditMode ? 'Edit request' : 'Create Request';

  String get submitButtonKey => isEditMode ? 'Update Request' : 'Post Request';

  String get successMessageKey => isEditMode
      ? 'Request updated successfully'
      : 'Request created successfully';

  static String editTag(String requestId) => 'edit_request_$requestId';

  @override
  void onInit() {
    super.onInit();
    phoneController = PhoneController(
      initialValue: const PhoneNumber(isoCode: IsoCode.JO, nsn: ''),
    );
    selectedBloodType = UserModel.bloodTypes.first;
    selectedUrgency = 'NEEDED';
    _bindFormListeners();

    if (initialRequest != null) {
      _applyRequestToForm(initialRequest!);
    }

    loadData();
  }

  void _bindFormListeners() {
    for (final controller in [
      patientNameController,
      hospitalController,
      addressController,
      notesController,
    ]) {
      controller.addListener(_onFormChanged);
    }
    phoneController.addListener(_onFormChanged);
  }

  void _onFormChanged() {
    if (_isClosed) return;
    update();
  }

  @override
  void onClose() {
    _isClosed = true;
    for (final controller in [
      patientNameController,
      hospitalController,
      addressController,
      notesController,
    ]) {
      controller.removeListener(_onFormChanged);
      controller.dispose();
    }
    phoneController.removeListener(_onFormChanged);
    phoneController.dispose();
    super.onClose();
  }

  bool get hasBloodType => user?.bloodType.isNotEmpty == true;

  String get effectiveBloodType {
    if (isForSelf && hasBloodType) return user!.bloodType;
    return selectedBloodType ?? '';
  }

  String get effectiveUrgency =>
      isCritical ? 'CRITICAL' : (selectedUrgency ?? 'NEEDED');

  String get patientName {
    if (isForSelf) return user?.fullName.trim() ?? '';
    return patientNameController.text.trim();
  }

  bool get hasValidLocation => location != null;

  bool get _isPhoneValid =>
      AuthValidation.validatePhoneNumber(phoneController.value) == null;

  bool get canSubmit {
    if (!hasValidLocation) return false;
    if (hospitalController.text.trim().isEmpty) return false;
    if (effectiveBloodType.isEmpty) return false;
    if (!_isPhoneValid) return false;
    if (isForSelf) return hasBloodType;
    return patientNameController.text.trim().isNotEmpty;
  }

  String _submitBlockedMessageKey() {
    if (!hasValidLocation) return 'Location required hint';
    if (hospitalController.text.trim().isEmpty) {
      return 'Hospital name required';
    }
    if (effectiveBloodType.isEmpty || (isForSelf && !hasBloodType)) {
      return 'validation_blood_type_required';
    }
    if (!_isPhoneValid) return 'validation_phone_invalid';
    if (!isForSelf && patientNameController.text.trim().isEmpty) {
      return 'validation_name_required';
    }
    return 'request_save_failed';
  }

  Future<void> loadData() async {
    final showInitialLoader = initialRequest == null;
    if (showInitialLoader) {
      isLoading = true;
      update();
    }

    user = await _requestRepo.getCurrentUser();

    if (isEditMode) {
      await _loadRequestForEdit();
    } else {
      if (isForSelf && hasBloodType) {
        selectedBloodType = user!.bloodType;
      }
      _prefillPhoneFromUser();
    }

    isLoading = false;
    if (!_isClosed) update();
  }

  Future<void> refreshData() async {
    if (_isClosed) return;

    user = await _requestRepo.getCurrentUser();

    if (isEditMode) {
      await _loadRequestForEdit();
    } else {
      if (isForSelf && hasBloodType) {
        selectedBloodType = user!.bloodType;
      }
      _prefillPhoneFromUser();
    }

    if (!_isClosed) update();
  }

  Future<void> _loadRequestForEdit() async {
    if (_isClosed) return;

    final request = await _requestRepo.getBloodRequestById(editingRequestId!);
    if (_isClosed) return;
    if (request == null ||
        request.requesterId != user?.uid ||
        request.status != 'active') {
      AppSnackbar.errorKey(
        titleKey: 'Edit request',
        messageKey: 'request_edit_not_found',
      );
      closeEditScreen();
      return;
    }

    _applyRequestToForm(request);
  }

  void _applyRequestToForm(BloodRequestModel request) {
    if (_isClosed) return;

    isForSelf = request.isForSelf;
    hospitalController.text = request.hospitalName;
    addressController.text = request.detailedAddress;
    notesController.text = request.additionalNotes;
    selectedBloodType = request.bloodType;
    selectedUrgency = request.urgency;
    isCritical = request.isCritical;

    if (!request.isForSelf) {
      patientNameController.text = request.patientName;
    } else if (hasBloodType) {
      selectedBloodType = user?.bloodType ?? request.bloodType;
    }

    if (request.phoneNumber.isNotEmpty) {
      try {
        phoneController.value = PhoneNumber.parse(request.phoneNumber);
      } catch (_) {
        _prefillPhoneFromUser();
      }
    } else {
      _prefillPhoneFromUser();
    }

    location = RequestLocationModel(
      latitude: request.latitude,
      longitude: request.longitude,
      address: request.locationAddress,
    );
    locationErrorKey = null;
  }

  void _prefillPhoneFromUser() {
    final stored = user?.phoneNumber.trim() ?? '';
    if (stored.isEmpty) return;

    try {
      phoneController.value = PhoneNumber.parse(stored);
    } catch (_) {}
  }

  PhoneNumber _defaultPhoneValue() {
    final stored = user?.phoneNumber.trim() ?? '';
    if (stored.isNotEmpty) {
      try {
        return PhoneNumber.parse(stored);
      } catch (_) {}
    }
    return const PhoneNumber(isoCode: IsoCode.JO, nsn: '');
  }

  Future<void> _notifyMyRequestsUpdated() =>
      MyRequestController.syncAfterRequestChanged();

  void setForSelf(bool value) {
    if (isForSelf == value) return;
    isForSelf = value;
    if (value && hasBloodType) {
      selectedBloodType = user!.bloodType;
      patientNameController.clear();
    }
    update();
  }

  void setBloodType(String? value) {
    selectedBloodType = value;
    update();
  }

  void setUrgency(String? value) {
    selectedUrgency = value;
    if (value == 'CRITICAL') {
      isCritical = true;
    } else if (value == 'NEEDED') {
      isCritical = false;
    }
    update();
  }

  void setCritical(bool value) {
    isCritical = value;
    selectedUrgency = value ? 'CRITICAL' : 'NEEDED';
    update();
  }

  Future<void> fetchLocation() async {
    isLoadingLocation = true;
    locationErrorKey = null;
    update();

    try {
      location = await _locationService.getCurrentLocation();
    } catch (error) {
      location = null;
      locationErrorKey =
          error is String ? error : 'location_fetch_failed';
    } finally {
      isLoadingLocation = false;
      update();
    }
  }

  void setLocation(RequestLocationModel value) {
    location = value;
    locationErrorKey = null;
    update();
  }

  Future<void> pickLocationOnMap() async {
    final result = await Get.to<RequestLocationModel>(
      () => RequestLocationPickerScreen(initialLocation: location),
    );

    if (result == null || _isClosed) return;
    setLocation(result);
  }

  Future<bool> submitRequest() async {
    if (isSubmitting) return false;

    if (user == null || FirebaseAuth.instance.currentUser == null) {
      AppSnackbar.errorKey(
        titleKey: screenTitleKey,
        messageKey: 'request_user_not_logged_in',
      );
      return false;
    }

    if (!canSubmit) {
      AppSnackbar.errorKey(
        titleKey: screenTitleKey,
        messageKey: _submitBlockedMessageKey(),
      );
      return false;
    }

    final phoneError =
        AuthValidation.validatePhoneNumber(phoneController.value);
    if (phoneError != null) {
      AppSnackbar.errorKey(
        titleKey: screenTitleKey,
        messageKey: phoneError,
      );
      return false;
    }

    isSubmitting = true;
    if (!_isClosed) update();

    try {
      if (isEditMode) {
        await _requestRepo.updateBloodRequest(
          requestId: editingRequestId!,
          requesterId: user!.uid,
          bloodType: effectiveBloodType,
          hospitalName: hospitalController.text.trim(),
          urgency: effectiveUrgency,
          patientName: patientName,
          patientRelation: isForSelf ? 'self' : 'family',
          location: location!,
          detailedAddress: addressController.text.trim(),
          phoneNumber: phoneController.value.international,
          additionalNotes: notesController.text.trim(),
          isCritical: isCritical,
        );
        unawaited(_notifyMyRequestsUpdated());
      } else {
        await _requestRepo.createBloodRequest(
          requesterId: user!.uid,
          bloodType: effectiveBloodType,
          hospitalName: hospitalController.text.trim(),
          urgency: effectiveUrgency,
          patientName: patientName,
          patientRelation: isForSelf ? 'self' : 'family',
          location: location!,
          detailedAddress: addressController.text.trim(),
          phoneNumber: phoneController.value.international,
          additionalNotes: notesController.text.trim(),
          isCritical: isCritical,
        );

        _clearForm();
        await _notifyMyRequestsUpdated();
      }

      if (!isEditMode && Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().refreshFeed();
        Get.find<HomeController>().openMyRequestsTab();
      }

      return true;
    } catch (error) {
      final messageKey = error is String ? error : 'auth_error_firestore';
      if (isNoInternetError(error)) {
        handleConnectivityError(error, onRetry: submitRequest);
        return false;
      }
      AppSnackbar.errorKey(
        titleKey: screenTitleKey,
        messageKey: messageKey,
      );
      return false;
    } finally {
      isSubmitting = false;
      if (!_isClosed) update();
    }
  }

  void _clearForm() {
    patientNameController.clear();
    hospitalController.clear();
    addressController.clear();
    phoneController.value = _defaultPhoneValue();
    notesController.clear();
    location = null;
    locationErrorKey = null;
    isCritical = false;
    selectedUrgency = 'NEEDED';
    if (isForSelf && hasBloodType) {
      selectedBloodType = user!.bloodType;
    }
  }

  void goBack() {
    if (isEditMode) {
      closeEditScreen();
      return;
    }
    goBackToFeed();
  }

  void closeEditScreen() {
    if (_isClosed) return;
    Get.back();
  }

  void goBackToFeed() {
    if (!Get.isRegistered<HomeController>()) return;
    Get.find<HomeController>().setNavIndex(0);
  }
}
