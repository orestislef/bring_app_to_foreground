import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Brings a Flutter app back to the foreground from the background on
/// Android, even when the screen is off or locked.
///
/// Use it when a background event needs the user to see your UI right away
/// without touching the phone: an incoming call, an alarm, a critical alert.
/// Call [bringToFront] and the app's own task moves to the front, the screen
/// wakes, and the UI shows over the lockscreen.
///
/// ## Why this needs a permission
///
/// Since Android 10, background apps are not allowed to start activities, so a
/// plain `moveTaskToFront()` from a background callback is silently ignored.
/// Apps that hold the `SYSTEM_ALERT_WINDOW` ("Display over other apps")
/// permission are exempt, which lets them bring their own task to the front
/// over any other app, locked or unlocked. The user has to grant it by hand
/// from a system settings page; there is no runtime dialog.
///
/// The usual flow:
///
/// 1. Check the permission with [hasPermission].
/// 2. If it is not granted, open the settings page with [requestPermission],
///    ideally after explaining to the user why you need it.
/// 3. Call [bringToFront] whenever you need the app on screen.
///
/// ## Platform support
///
/// Android only (API 24 and up). On iOS, web and desktop every method is a
/// no-op that returns `false`. No method ever throws.
class BringAppToForeground {
  BringAppToForeground._();

  static const MethodChannel _channel =
      MethodChannel('bring_app_to_foreground');

  /// `true` only on Android. Every public method returns early when this is
  /// `false`, so the plugin is safe to call unconditionally.
  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Brings the app's task to the foreground.
  ///
  /// Wakes the screen, shows the app over the lockscreen and moves its task to
  /// the front. Call it from wherever your background event is handled: a
  /// socket callback, an FCM data message handler, a foreground service.
  ///
  /// Returns `true` when the request was handed to Android, and `false` when
  /// it could not be made (not Android, no attached Activity, or a platform
  /// error). A `true` result does not guarantee the app is now on screen:
  /// without [hasPermission], Android may still ignore the launch.
  ///
  /// Never throws.
  static Future<bool> bringToFront() => _invoke('bringToFront');

  /// Whether the "Display over other apps" (`SYSTEM_ALERT_WINDOW`) permission
  /// is granted, which is what lets [bringToFront] work from the background.
  ///
  /// Always `false` on non-Android platforms. Never throws.
  static Future<bool> hasPermission() => _invoke('hasPermission');

  /// Opens the system "Display over other apps" settings page for this app so
  /// the user can grant the permission, then returns the permission status.
  ///
  /// The user leaves your app to flip the switch, so the returned value is the
  /// status before they come back (usually `false` the first time). Re-check
  /// [hasPermission] when the app resumes, for example from
  /// `didChangeAppLifecycleState`. The `example/` app shows this pattern.
  ///
  /// Returns `false` on non-Android platforms. Never throws.
  static Future<bool> requestPermission() => _invoke('requestPermission');

  static Future<bool> _invoke(String method) async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>(method) ?? false;
    } on PlatformException catch (e) {
      debugPrint('BringAppToForeground.$method failed: ${e.message}');
      return false;
    } on MissingPluginException {
      // No plugin registered for this engine, for example a background
      // isolate that was started without plugin registration.
      debugPrint('BringAppToForeground.$method: plugin not registered.');
      return false;
    }
  }
}
