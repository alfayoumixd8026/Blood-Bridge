import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

import '../../Screen/detail_donate/detail_donate_screen.dart';
import '../../Screen/home/home_controller.dart';
import '../../Screen/home/home_screen.dart';
import '../../Screen/my_request/detail_my_request_screen.dart';
import '../../Screen/my_request/my_request_repo.dart';
import '../../Screen/request/model/blood_request_model.dart';
import '../lang/dictionary_map.dart';
import 'notification_payload.dart';
import 'notification_repo.dart';
import 'notification_types.dart';
import 'donation_approval_listener.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final NotificationRepo _repo = NotificationRepo();
  final MyRequestRepo _myRequestRepo = MyRequestRepo();
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const _androidChannelId = 'blood_bridge_alerts';
  static const _androidChannelName = 'Blood Bridge Alerts';
  static const _appIconAsset = 'assets/icon_app.png';

  Uint8List? _notificationIconBytes;
  String? _iosNotificationIconPath;

  StreamSubscription<List<QueryDocumentSnapshot<Map<String, dynamic>>>>?
      _inboxSub;
  final DonationApprovalListener _donationApprovalListener =
      DonationApprovalListener();
  String? _activeUserId;
  final Set<String> _shownNotificationIds = {};
  final Set<String> _knownFeedRequestIds = {};
  bool _feedBaselineReady = false;

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@drawable/ic_notification');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      defaultPresentAlert: true,
      defaultPresentBadge: true,
      defaultPresentSound: true,
    );

    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: _onLocalNotificationTap,
    );

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _androidChannelId,
        _androidChannelName,
        description: 'Blood donation alerts',
        importance: Importance.high,
        playSound: true,
      ),
    );

    await _preloadNotificationBranding();

    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen(_onForegroundRemoteMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_onRemoteMessageOpened);
  }

  Future<void> startForUser(String userId) async {
    if (userId.isEmpty) return;
    if (_activeUserId == userId && _inboxSub != null) return;

    await stop();
    _activeUserId = userId;
    _shownNotificationIds.clear();
    _knownFeedRequestIds.clear();
    _feedBaselineReady = false;

    await _requestPermissions();
    await _syncFcmToken(userId);
    _bindInbox(userId);
    _bindDonationApprovals(userId);

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _onRemoteMessageOpened(initialMessage);
    }
  }

  Future<void> stop() async {
    await _inboxSub?.cancel();
    _inboxSub = null;
    _donationApprovalListener.stop();
    _activeUserId = null;
    _shownNotificationIds.clear();
    _knownFeedRequestIds.clear();
    _feedBaselineReady = false;
  }

  Future<void> clearOnLogout({String? userId}) async {
    if (userId != null && userId.isNotEmpty) {
      await _repo.removeFcmToken(userId);
    }

    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}

    await _localNotifications.cancelAll();
    await stop();
  }

  Future<void> handleFeedUpdates({
    required List<BloodRequestModel> requests,
    required String currentUserId,
  }) async {
    final incomingIds = requests
        .where((request) => request.requesterId != currentUserId)
        .map((request) => request.id)
        .toSet();

    if (!_feedBaselineReady) {
      _knownFeedRequestIds
        ..clear()
        ..addAll(incomingIds);
      _feedBaselineReady = true;
      return;
    }

    final newRequests = requests.where(
      (request) =>
          request.requesterId != currentUserId &&
          !_knownFeedRequestIds.contains(request.id),
    );

    for (final request in newRequests) {
      final payload = NotificationPayload(
        type: NotificationTypes.newCompatibleRequest,
        requestId: request.id,
        bloodType: request.bloodType,
        hospitalName: request.hospitalName,
      );
      await showLocalNotification(
        notificationId: 'feed_${request.id}',
        payload: payload,
      );
    }

    _knownFeedRequestIds
      ..clear()
      ..addAll(incomingIds);
  }

  Future<void> showLocalNotification({
    required String notificationId,
    required NotificationPayload payload,
  }) async {
    if (_shownNotificationIds.contains(notificationId)) return;

    final canShow = await _ensureNotificationPermissions();
    if (!canShow) return;

    final copy = _notificationCopy(payload);
    try {
      await _localNotifications.show(
        id: notificationId.hashCode,
        title: copy.title,
        body: copy.body,
        notificationDetails: NotificationDetails(
          android: _androidNotificationDetails(copy),
          iOS: _iosNotificationDetails(),
        ),
        payload: jsonEncode(payload.toMap()),
      );
      _shownNotificationIds.add(notificationId);
    } catch (error) {
      if (kDebugMode) {
        debugPrint('showLocalNotification failed: $error');
      }
    }
  }

  Future<void> _preloadNotificationBranding() async {
    try {
      final byteData = await rootBundle.load(_appIconAsset);
      _notificationIconBytes = byteData.buffer.asUint8List();

      if (defaultTargetPlatform == TargetPlatform.iOS &&
          _notificationIconBytes != null) {
        final file = File(
          '${Directory.systemTemp.path}/blood_bridge_notification_icon.png',
        );
        await file.writeAsBytes(_notificationIconBytes!, flush: true);
        _iosNotificationIconPath = file.path;
      }
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Notification branding preload failed: $error');
      }
    }
  }

  AndroidNotificationDetails _androidNotificationDetails(
    _NotificationCopy copy,
  ) {
    final largeIcon = _notificationIconBytes == null
        ? null
        : ByteArrayAndroidBitmap(_notificationIconBytes!);

    return AndroidNotificationDetails(
      _androidChannelId,
      _androidChannelName,
      channelDescription: 'Blood donation alerts',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      icon: 'ic_notification',
      largeIcon: largeIcon,
      styleInformation: largeIcon == null
          ? null
          : BigPictureStyleInformation(
              largeIcon,
              contentTitle: copy.title,
              summaryText: copy.body,
              hideExpandedLargeIcon: true,
            ),
    );
  }

  DarwinNotificationDetails _iosNotificationDetails() {
    final iconPath = _iosNotificationIconPath;

    return DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
      interruptionLevel: InterruptionLevel.timeSensitive,
      attachments: iconPath == null
          ? null
          : [DarwinNotificationAttachment(iconPath)],
    );
  }

  Future<bool> _ensureNotificationPermissions() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final iosPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      final granted = await iosPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidPlugin?.requestNotificationsPermission();
      return granted ?? true;
    }

    return true;
  }

  Future<void> _requestPermissions() async {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (kDebugMode) {
      debugPrint('Notification permission: ${settings.authorizationStatus}');
    }

    await _ensureNotificationPermissions();
  }

  Future<void> _syncFcmToken(String userId) async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _repo.saveFcmToken(userId, token);
      }

      FirebaseMessaging.instance.onTokenRefresh.listen(
        (token) => _repo.saveFcmToken(userId, token),
      );
    } catch (error) {
      if (kDebugMode) {
        debugPrint('FCM token sync failed: $error');
      }
    }
  }

  void _bindDonationApprovals(String userId) {
    _donationApprovalListener.start(
      requesterId: userId,
      onNewApproval: (event) {
        final payload = NotificationPayload(
          type: NotificationTypes.donationApproved,
          requestId: event.requestId,
          donorId: event.donorId,
          donorName: event.donorName,
          donorBloodType: event.donorBloodType,
          bloodType: event.bloodType,
          hospitalName: event.hospitalName,
        );

        unawaited(
          showLocalNotification(
            notificationId: 'donation_${event.requestId}_${event.donorId}',
            payload: payload,
          ),
        );
      },
      onError: (error) {
        if (kDebugMode) {
          debugPrint('Donation approval listener error: $error');
        }
      },
    );
  }

  void _bindInbox(String userId) {
    _inboxSub = _repo.watchInbox(userId).listen(
      (docs) async {
        for (final doc in docs) {
          if (_shownNotificationIds.contains(doc.id)) continue;

          final data = doc.data();
          if (data['read'] == true) {
            _shownNotificationIds.add(doc.id);
            continue;
          }

          final payload = NotificationPayload.fromMap(data);
          if (payload.requestId.isEmpty) continue;

          await showLocalNotification(
            notificationId: doc.id,
            payload: payload,
          );
          await _repo.markAsRead(doc.id);
        }
      },
      onError: (error) {
        if (kDebugMode) {
          debugPrint('Notification inbox error: $error');
        }
      },
    );
  }

  void _onLocalNotificationTap(NotificationResponse response) {
    final rawPayload = response.payload;
    if (rawPayload == null || rawPayload.isEmpty) return;

    final decoded = jsonDecode(rawPayload);
    if (decoded is! Map<String, dynamic>) return;

    _handlePayload(NotificationPayload.fromMap({
      'type': decoded['type'],
      'payload': decoded,
    }));
  }

  void _onForegroundRemoteMessage(RemoteMessage message) {
    final payload = _payloadFromRemoteMessage(message);
    if (payload == null) return;

    unawaited(
      showLocalNotification(
        notificationId: message.messageId ?? payload.requestId,
        payload: payload,
      ),
    );
  }

  void _onRemoteMessageOpened(RemoteMessage message) {
    final payload = _payloadFromRemoteMessage(message);
    if (payload == null) return;
    _handlePayload(payload);
  }

  NotificationPayload? _payloadFromRemoteMessage(RemoteMessage message) {
    final data = message.data;
    if (data.isEmpty) return null;

    return NotificationPayload.fromMap({
      'type': data['type'],
      'payload': data,
    });
  }

  void _handlePayload(NotificationPayload payload) {
    if (payload.requestId.isEmpty) return;

    if (payload.isDonationApproved) {
      unawaited(_openDonationApprovedRequest(payload));
      return;
    }

    if (payload.isNewCompatibleRequest) {
      final request = BloodRequestModel(
        id: payload.requestId,
        bloodType: payload.bloodType ?? '',
        hospitalName: payload.hospitalName ?? '',
        distanceKm: 0,
        urgency: 'NEEDED',
        requesterId: '',
        patientName: '',
        patientRelation: 'self',
        latitude: 0,
        longitude: 0,
        locationAddress: '',
      );

      Get.to(() => DetailDonateScreen(request: request));
    }
  }

  Future<void> _openDonationApprovedRequest(NotificationPayload payload) async {
    if (!Get.isRegistered<HomeController>()) {
      Get.offAll(() => const HomeScreen());
      await _waitForHomeController();
    }

    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().openMyRequestsTab();
    }

    final request = await _resolveMyRequestDetail(payload);
    Get.to(() => DetailMyRequestScreen(request: request));
  }

  Future<void> _waitForHomeController() async {
    for (var attempt = 0; attempt < 30; attempt++) {
      if (Get.isRegistered<HomeController>()) return;
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<BloodRequestModel> _resolveMyRequestDetail(
    NotificationPayload payload,
  ) async {
    try {
      final request = await _myRequestRepo.getRequestById(payload.requestId);
      if (request != null) return request;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Could not load request for notification: $error');
      }
    }

    return BloodRequestModel(
      id: payload.requestId,
      bloodType: payload.bloodType ?? '',
      hospitalName: payload.hospitalName ?? '',
      distanceKm: 0,
      urgency: 'NEEDED',
      requesterId: _activeUserId ?? '',
      patientName: '',
      patientRelation: 'self',
      latitude: 0,
      longitude: 0,
      locationAddress: '',
    );
  }

  _NotificationCopy _notificationCopy(NotificationPayload payload) {
    if (payload.isDonationApproved) {
      final donorName = (payload.donorName ?? '').trim();
      final donorLabel = donorName.isEmpty ? 'Donor'.lang : donorName;
      return _NotificationCopy(
        title: 'Notification donation approved title'.lang,
        body: 'Notification donation approved body'
            .lang
            .replaceAll('{donorName}', donorLabel),
      );
    }

    final bloodType = payload.bloodType ?? '';
    final hospital = payload.hospitalName ?? '';
    return _NotificationCopy(
      title: 'Notification new request title'.lang,
      body: 'Notification new request body'
          .lang
          .replaceAll('{bloodType}', bloodType)
          .replaceAll('{hospital}', hospital),
    );
  }
}

class _NotificationCopy {
  const _NotificationCopy({required this.title, required this.body});

  final String title;
  final String body;
}
