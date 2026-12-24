import 'dart:async';

import 'package:e_penting/app/cores/configs/local_notification/local_notification.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class FirebaseNotification {
  new(
    this._localNotification, {
    FirebaseMessaging? firebaseMessaging,
    this._apnsRetryDelay = const Duration(seconds: 3),
    this._registrationTimeout = const Duration(seconds: 10),
  }) : _firebaseMessagingOverride = firebaseMessaging;

  final LocalNotification _localNotification;
  final FirebaseMessaging? _firebaseMessagingOverride;
  final Duration _apnsRetryDelay;
  final Duration _registrationTimeout;

  FirebaseMessaging get _firebaseMessaging =>
      _firebaseMessagingOverride ?? FirebaseMessaging.instance;

  String? _installationId;
  Future<bool>? _inFlightRegister;

  StreamSubscription<RemoteMessage>? _onMessageSubscription;
  StreamSubscription<RemoteMessage>? _onMessageOpenedAppSubscription;
  StreamSubscription<String>? _onRegisteredSubscription;
  StreamSubscription<String>? _onUnregisteredSubscription;

  String? get installationId => _installationId;

  Future<void> requestNotificationPermission() async {
    try {
      NotificationSettings settings = await _firebaseMessaging
          .requestPermission(
            alert: true,
            announcement: true,
            badge: true,
            carPlay: true,
            criticalAlert: true,
            provisional: true,
            sound: true,
          );

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        if (kDebugMode) print('Denied Notification Permission');
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        if (kDebugMode) print('Provosional Notification Permission');
      } else {
        if (kDebugMode) print('Authorized Notification Permission');
      }
    } catch (e) {
      if (kDebugMode) print('Gagal meminta izin notifikasi: $e');
    }
  }

  Future<void> init() async {
    try {
      await _firebaseMessaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      await _onMessageSubscription?.cancel();
      _onMessageSubscription = FirebaseMessaging.onMessage.listen((message) {
        if (kDebugMode) print('FOREGROUND FIREBASE NOTIF : $message');
        if (kDebugMode) print('DATA : ${message.data}');
        if (kDebugMode) print('DATA DATA : ${message.data['data']}');

        if (message.notification != null) {
          _localNotification.showNotifications(
            id: message.notification.hashCode,
            title: message.notification?.title,
            body: message.notification?.body,
            payload: message.data.toString(),
            imageUrl: message.notification?.android?.imageUrl,
          );
        }
      });

      await _onMessageOpenedAppSubscription?.cancel();
      _onMessageOpenedAppSubscription = FirebaseMessaging.onMessageOpenedApp
          .listen((RemoteMessage message) async {
            if (kDebugMode) print(message.notification?.title);
            if (kDebugMode) print(message.notification?.body);
            if (kDebugMode) print(message.notification?.android?.imageUrl);
            if (kDebugMode) print(message.notification?.apple?.imageUrl);
            if (kDebugMode) print(message.data);
          });

      _listenRegistrationChanges();
      unawaited(_register());

      final initialMessage = await _firebaseMessaging.getInitialMessage();

      if (initialMessage != null) {
        if (kDebugMode) {
          print('APP OPEN FROM NOTIFICATION WHEN APP TERMINATED');
          print(initialMessage.notification?.title);
          print(initialMessage.notification?.body);
          print(initialMessage.notification?.android?.imageUrl);
          print(initialMessage.data);
        }
      }
    } catch (e) {
      if (kDebugMode) print('Gagal inisialisasi Firebase Messaging: $e');
    }
  }

  void _listenRegistrationChanges() {
    _onRegisteredSubscription ??= _firebaseMessaging.onRegistered.listen(
      (fid) {
        if (fid.isEmpty) return;
        _installationId = fid;
        if (kDebugMode) print('FCM Registered FID : $fid');
      },
      onError: (Object e) {
        if (kDebugMode) print('FCM onRegistered error: $e');
      },
    );

    _onUnregisteredSubscription ??= _firebaseMessaging.onUnregistered.listen(
      (fid) {
        if (_installationId == fid) _installationId = null;
        if (kDebugMode) print('FCM Unregistered FID : $fid');
      },
      onError: (Object e) {
        if (kDebugMode) print('FCM onUnregistered error: $e');
      },
    );
  }

  Future<bool> _register() {
    _listenRegistrationChanges();
    return _inFlightRegister ??= _performRegister().whenComplete(() {
      _inFlightRegister = null;
    });
  }

  Future<bool> _performRegister() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS &&
          await _getApnsToken() == null) {
        if (kDebugMode) print('APNs token kosong');
        return false;
      }

      await _firebaseMessaging.register();
      return true;
    } catch (e) {
      if (kDebugMode) print('Gagal registrasi Firebase Messaging: $e');
      return false;
    }
  }

  Future<String?> _getApnsToken() async {
    try {
      String? apnsToken = await _firebaseMessaging.getAPNSToken();

      if (apnsToken != null) return apnsToken;

      await Future<void>.delayed(_apnsRetryDelay);

      apnsToken = await _firebaseMessaging.getAPNSToken();

      if (apnsToken == null) {
        if (kDebugMode) {
          print('APNs Token tidak ditemukan. Push Notif iOS akan gagal.');
        }
      }

      return apnsToken;
    } catch (e) {
      if (kDebugMode) print(e);
      return null;
    }
  }

  Future<String?> getInstallationId() async {
    if (_installationId case final id? when id.isNotEmpty) {
      return id;
    }

    _listenRegistrationChanges();

    final completer = Completer<String?>();
    final waiter = _firebaseMessaging.onRegistered.listen(
      (fid) {
        if (fid.isNotEmpty && !completer.isCompleted) {
          completer.complete(fid);
        }
      },
      onError: (Object _) {
        if (!completer.isCompleted) completer.complete(_installationId);
      },
      onDone: () {
        if (!completer.isCompleted) completer.complete(_installationId);
      },
    );

    try {
      final registered = await _register();
      if (!registered) return _installationId;

      if (_installationId case final id? when id.isNotEmpty) {
        return id;
      }

      final fid = await completer.future.timeout(
        _registrationTimeout,
        onTimeout: () => _installationId,
      );
      if (fid != null && fid.isNotEmpty) _installationId = fid;
      return _installationId;
    } catch (e) {
      if (kDebugMode) print('Gagal mendapatkan Firebase Installation ID: $e');
      return _installationId;
    } finally {
      await waiter.cancel();
    }
  }

  Future<void> dispose() async {
    await _onMessageSubscription?.cancel();
    _onMessageSubscription = null;

    await _onMessageOpenedAppSubscription?.cancel();
    _onMessageOpenedAppSubscription = null;

    await _onRegisteredSubscription?.cancel();
    _onRegisteredSubscription = null;

    await _onUnregisteredSubscription?.cancel();
    _onUnregisteredSubscription = null;
  }
}
