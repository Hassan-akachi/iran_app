import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/iran_api.dart';
import '../firebase_options.dart';

/// Push notifications with Firebase Cloud Messaging.
///
///  1. initialise Firebase (skipped quietly if `flutterfire configure` hasn't been run)
///  2. ask permission (iOS, Android 13+, web)
///  3. get this device's token and register it with our API
///  4. re-register when Firebase rotates the token
///  5. show a banner when a reminder arrives while the app is open
///
/// The server decides WHEN to remind (hourly job, user's time zone); the phone only displays.
class PushService {
  PushService._();

  static final PushService instance = PushService._();

  /// Lets the push service show banners without a BuildContext.
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  bool _ready = false;
  bool _listening = false;
  String? _token;
  VoidCallback? _onMessage;

  /// Web push needs a VAPID key: flutter run --dart-define=FCM_VAPID_KEY=...
  static const _vapidKey = String.fromEnvironment('FCM_VAPID_KEY');

  String get _platform {
    if (kIsWeb) return 'WEB';
    return defaultTargetPlatform == TargetPlatform.iOS ? 'IOS' : 'ANDROID';
  }

  /// Call after login. Never throws: push is a bonus, the app works without it.
  Future<void> start(IranApi api, {VoidCallback? onMessage}) async {
    try {
      if (!_ready) {
        await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
        _ready = true;
      }
      if (kIsWeb && _vapidKey.isEmpty) return; // web push not configured

      final messaging = FirebaseMessaging.instance;
      final perm = await messaging.requestPermission();
      if (perm.authorizationStatus == AuthorizationStatus.denied) return;

      _token = await messaging.getToken(vapidKey: kIsWeb ? _vapidKey : null);
      if (_token != null) await api.registerDevice(_token!, _platform);

      _onMessage = onMessage;
      if (_listening) return; // listeners survive logout/login: register them once
      _listening = true;

      messaging.onTokenRefresh.listen((t) {
        _token = t;
        api.registerDevice(t, _platform).catchError((_) {});
      });

      // Foreground: the OS doesn't show a notification while the app is open, so we do.
      FirebaseMessaging.onMessage.listen((message) {
        final n = message.notification;
        if (n == null) return;
        _onMessage?.call();
        messengerKey.currentState?.showSnackBar(SnackBar(
          content: Text([n.title, n.body].whereType<String>().join('\n')),
          duration: const Duration(seconds: 6),
        ));
      });
    } catch (e) {
      debugPrint('Push notifications disabled: $e');
    }
  }

  /// Call on logout so this device stops getting the account's reminders.
  Future<void> stop(IranApi api) async {
    final t = _token;
    if (t == null) return;
    try {
      await api.removeDevice(t, _platform);
    } catch (_) {}
    _token = null;
  }

  /// The account is gone (and its devices with it on the server): just forget the token here.
  void forget() => _token = null;
}

/// Best guess at the phone's IANA time zone without an extra package.
/// Common abbreviations map to a city zone; otherwise a fixed-offset zone (no daylight saving).
/// Users can correct it in Reminder settings.
String guessTimeZone() {
  final now = DateTime.now();
  const byName = {
    'WAT': 'Africa/Lagos',
    'GMT': 'Europe/London',
    'BST': 'Europe/London',
    'CET': 'Europe/Berlin',
    'CEST': 'Europe/Berlin',
    'EAT': 'Africa/Nairobi',
    'SAST': 'Africa/Johannesburg',
    'EST': 'America/New_York',
    'EDT': 'America/New_York',
    'CST': 'America/Chicago',
    'CDT': 'America/Chicago',
    'MST': 'America/Denver',
    'MDT': 'America/Denver',
    'PST': 'America/Los_Angeles',
    'PDT': 'America/Los_Angeles',
    'IST': 'Asia/Kolkata',
    'GST': 'Asia/Dubai',
  };
  final named = byName[now.timeZoneName];
  if (named != null) return named;
  final hours = now.timeZoneOffset.inHours;
  if (hours == 0) return 'UTC';
  // POSIX quirk: Etc/GMT-1 means UTC+1.
  return 'Etc/GMT${hours > 0 ? '-' : '+'}${hours.abs()}';
}
